data "terraform_remote_state" "vpc" {
  count     = var.vpc_remote_state == null ? 0 : 1
  backend   = "s3"
  workspace = var.vpc_remote_state.workspace

  config = {
    bucket               = var.vpc_remote_state.bucket
    key                  = var.vpc_remote_state.key
    region               = var.vpc_remote_state.region
    workspace_key_prefix = var.vpc_remote_state.workspace_key_prefix
    encrypt              = true
  }
}

locals {
  network = var.network != null ? var.network : {
    vpc_id                 = data.terraform_remote_state.vpc[0].outputs.vpc_id
    private_subnet_ids_map = data.terraform_remote_state.vpc[0].outputs.private_subnet_ids_map
  }

  # Keep application data on a separate, caller-owned volume.
  stateful_roles = toset(["gitlab_gitaly", "vault"])
  role_members = {
    for name, node in var.nodes : node.role => name...
  }
  role_minimums = {
    gitlab_app      = 2
    gitlab_sidekiq  = 2
    gitlab_gitaly   = 3
    gitlab_praefect = 3
    gitlab_runner   = 2
    jumpserver      = 2
    vault           = 5
  }

  endpoint_workloads = {
    gitlab_app     = "gitlab"
    gitlab_sidekiq = "gitlab"
    jumpserver     = "jumpserver"
  }

  node_targets = merge({}, [
    for name, node in var.nodes : {
      for key, arn in node.target_groups : jsonencode([name, key]) => { node = name, arn = arn }
    }
  ]...)
}

data "aws_subnet" "node" {
  for_each = var.nodes
  id       = lookup(local.network.private_subnet_ids_map, each.value.subnet_key, null)

  lifecycle {
    precondition {
      condition     = contains(keys(local.network.private_subnet_ids_map), each.value.subnet_key)
      error_message = "Node ${each.key} must reference an existing private subnet key."
    }
  }
}

data "aws_ebs_volume" "node" {
  for_each = { for name, node in var.nodes : name => node if contains(local.stateful_roles, node.role) }

  filter {
    name   = "volume-id"
    values = [each.value.data_volume_id]
  }
}

data "aws_lb_target_group" "existing" {
  for_each = local.node_targets
  arn      = each.value.arn
}

resource "terraform_data" "topology" {
  lifecycle {
    precondition {
      condition = alltrue([
        for subnet in data.aws_subnet.node : subnet.vpc_id == local.network.vpc_id && !subnet.map_public_ip_on_launch
      ])
      error_message = "Each node subnet must be in the supplied VPC and disable automatic public IPv4 addresses."
    }

    precondition {
      condition = alltrue([
        for name, volume in data.aws_ebs_volume.node :
        volume.encrypted && !volume.multi_attach_enabled && volume.availability_zone == data.aws_subnet.node[name].availability_zone
      ])
      error_message = "Each Vault or Gitaly volume must be encrypted, single-attach and in the node's AZ."
    }

    precondition {
      condition = alltrue([
        for group in data.aws_lb_target_group.existing : group.target_type == "instance" && group.vpc_id == local.network.vpc_id
      ])
      error_message = "Existing load balancer target groups must have instance targets in the supplied VPC."
    }

    precondition {
      condition = alltrue([
        for role, members in local.role_members :
        length(members) >= local.role_minimums[role] &&
        length(toset([for name in members : data.aws_subnet.node[name].availability_zone_id])) >= (
          contains(["gitlab_gitaly", "gitlab_praefect", "vault"], role) ? 3 : 2
        )
      ])
      error_message = "Each deployed role must meet its node count and span at least two AZs, or three AZs for GitLab storage and Vault."
    }

    precondition {
      condition = alltrue([
        for role in ["gitlab_app", "gitlab_sidekiq", "gitlab_gitaly", "gitlab_praefect", "gitlab_runner"] :
        !contains(keys(local.role_members), "gitlab_app") || contains(keys(local.role_members), role)
      ])
      error_message = "A full GitLab deployment needs application, Sidekiq, Gitaly, Praefect and Runner pools."
    }

    precondition {
      condition = alltrue([
        for role, workload in local.endpoint_workloads :
        !contains(keys(local.role_members), role) || contains(keys(var.application_endpoints), workload)
      ])
      error_message = "Provide shared database and Redis endpoints for every deployed application."
    }

    precondition {
      condition     = contains(keys(local.role_members), "vault") == (var.vault != null)
      error_message = "Vault nodes require the Vault KMS and TLS configuration."
    }

    precondition {
      condition = alltrue([
        for role in ["vault", "gitlab_gitaly"] :
        alltrue([for name in lookup(local.role_members, role, []) : var.nodes[name].private_ip != null])
      ])
      error_message = "Vault and Gitaly nodes require explicit stable private addresses for cluster identity."
    }

    precondition {
      condition = !contains(keys(local.role_members), "vault") || (
        length(local.role_members["vault"]) % 2 == 1 &&
        max(values({
          for az in toset([for name in local.role_members["vault"] : data.aws_subnet.node[name].availability_zone_id]) :
          az => length([for name in local.role_members["vault"] : name if data.aws_subnet.node[name].availability_zone_id == az])
        })...) <= floor((length(local.role_members["vault"]) - 1) / 2)
      )
      error_message = "Vault needs an odd number of nodes and placement that preserves Raft quorum after loss of any one AZ."
    }
  }
}

resource "aws_instance" "node" {
  for_each = var.nodes

  ami                         = each.value.ami_id
  instance_type               = each.value.instance_type
  subnet_id                   = data.aws_subnet.node[each.key].id
  private_ip                  = each.value.private_ip
  vpc_security_group_ids      = each.value.security_group_ids
  associate_public_ip_address = false
  iam_instance_profile        = each.value.instance_profile
  disable_api_termination     = each.value.protect_from_termination

  user_data = each.value.bootstrap ? templatefile("${path.module}/templates/bootstrap.sh.tftpl", {
    role           = each.value.role
    secret_arn     = each.value.config_secret_arn
    data_volume_id = coalesce(each.value.data_volume_id, "none")
    endpoints      = jsonencode(try(var.application_endpoints[local.endpoint_workloads[each.value.role]], null))
    vault_config = each.value.role == "vault" ? jsonencode({
      node_id    = each.key
      private_ip = each.value.private_ip
      peer_ips = [
        for name in local.role_members["vault"] : var.nodes[name].private_ip
        if name != each.key
      ]
      kms_key_arn     = try(var.vault.kms_key_arn, null)
      tls_server_name = try(var.vault.tls_server_name, null)
    }) : "{}"
  }) : null
  # Change the AMI to replace a node. Update service configuration in a controlled rollout.
  user_data_replace_on_change = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    encrypted             = true
    kms_key_id            = each.value.root_volume_kms_key_arn
    volume_type           = "gp3"
    volume_size           = each.value.root_volume_size_gib
    delete_on_termination = true
  }

  tags = merge(var.tags, {
    Name               = "${var.name}-${each.key}"
    WorkloadRole       = each.value.role
    WorkloadDeployment = var.name
  })
  volume_tags = merge(var.tags, { Name = "${var.name}-${each.key}" })

  depends_on = [terraform_data.topology]
}

resource "aws_lb_target_group_attachment" "node" {
  for_each = local.node_targets

  target_group_arn = each.value.arn
  target_id        = aws_instance.node[each.value.node].id
}

resource "aws_volume_attachment" "node" {
  for_each = data.aws_ebs_volume.node

  device_name = "/dev/sdf"
  volume_id   = each.value.id
  instance_id = aws_instance.node[each.key].id
}
