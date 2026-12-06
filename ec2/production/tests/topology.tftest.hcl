mock_provider "aws" {
  mock_data "aws_subnet" {
    defaults = {
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
      availability_zone       = "us-east-1a"
      availability_zone_id    = "use1-az1"
    }
  }

  mock_data "aws_ebs_volume" {
    defaults = {
      encrypted            = true
      multi_attach_enabled = false
      availability_zone    = "us-east-1a"
    }
  }

  mock_data "aws_lb_target_group" {
    defaults = {
      vpc_id      = "vpc-0123456789abcdef0"
      target_type = "instance"
    }
  }
}

variables {
  name = "workloads-prod"
  network = {
    vpc_id = "vpc-0123456789abcdef0"
    private_subnet_ids_map = {
      a = "subnet-00000000000000001"
      b = "subnet-00000000000000002"
      c = "subnet-00000000000000003"
    }
  }
  application_endpoints = {
    jumpserver = { database_host = "db.internal", redis_host = "redis.internal" }
    gitlab     = { database_host = "git-db.internal", redis_host = "git-redis.internal" }
  }
}

run "private_jumpserver" {
  command = plan

  variables {
    nodes = {
      jumpserver-1 = {
        role                 = "jumpserver"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
        target_groups        = { web = "arn:aws:elasticloadbalancing:us-east-1:111122223333:targetgroup/web/0000000000000000" }
      }
      jumpserver-2 = {
        role                 = "jumpserver"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
        target_groups        = { web = "arn:aws:elasticloadbalancing:us-east-1:111122223333:targetgroup/web/0000000000000000" }
      }
    }
  }

  override_data {
    target = data.aws_subnet.node["jumpserver-2"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  assert {
    condition = (
      length(aws_lb_target_group_attachment.node) == 2 &&
      aws_instance.node["jumpserver-1"].metadata_options[0].http_tokens == "required" &&
      !aws_instance.node["jumpserver-1"].associate_public_ip_address &&
      aws_instance.node["jumpserver-1"].root_block_device[0].encrypted
    )
    error_message = "Both private JumpServer instances must attach to the existing target group with IMDSv2 and encryption."
  }
}

run "existing_vpc_remote_state" {
  command = plan

  variables {
    network = null
    vpc_remote_state = {
      bucket = "example-terraform-state"
      key    = "prod/network/terraform.tfstate"
      region = "us-east-1"
    }
    nodes = {
      jumpserver-1 = {
        role                 = "jumpserver"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
        target_groups        = { web = "arn:aws:elasticloadbalancing:us-east-1:111122223333:targetgroup/web/0000000000000000" }
      }
      jumpserver-2 = {
        role                 = "jumpserver"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
        target_groups        = { web = "arn:aws:elasticloadbalancing:us-east-1:111122223333:targetgroup/web/0000000000000000" }
      }
    }
  }

  override_data {
    target = data.terraform_remote_state.vpc[0]
    values = {
      outputs = {
        vpc_id = "vpc-0123456789abcdef0"
        private_subnet_ids_map = {
          a = "subnet-00000000000000001"
          b = "subnet-00000000000000002"
        }
      }
    }
  }

  override_data {
    target = data.aws_subnet.node["jumpserver-2"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  assert {
    condition     = local.network.private_subnet_ids_map["b"] == "subnet-00000000000000002"
    error_message = "The topology must consume the VPC outputs from remote state."
  }
}

run "reject_single_az_jumpserver" {
  command = plan

  variables {
    nodes = {
      jumpserver-1 = {
        role                 = "jumpserver"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
      }
      jumpserver-2 = {
        role                 = "jumpserver"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-jumpserver"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-jumpserver"
        root_volume_size_gib = 20
      }
    }
  }

  expect_failures = [terraform_data.topology]
}

run "vault_quorum" {
  command = plan

  variables {
    vault = {
      kms_key_arn     = "arn:aws:kms:us-east-1:111122223333:key/11111111-1111-4111-8111-111111111111"
      tls_server_name = "vault.internal"
    }
    nodes = {
      vault-1 = {
        role                 = "vault"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-vault"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-vault"
        root_volume_size_gib = 20
        private_ip           = "10.0.1.11"
        data_volume_id       = "vol-00000000000000001"
      }
      vault-2 = {
        role                 = "vault"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-vault"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-vault"
        root_volume_size_gib = 20
        private_ip           = "10.0.1.12"
        data_volume_id       = "vol-00000000000000002"
      }
      vault-3 = {
        role                 = "vault"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-vault"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-vault"
        root_volume_size_gib = 20
        private_ip           = "10.0.2.13"
        data_volume_id       = "vol-00000000000000003"
      }
      vault-4 = {
        role                 = "vault"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-vault"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-vault"
        root_volume_size_gib = 20
        private_ip           = "10.0.2.14"
        data_volume_id       = "vol-00000000000000004"
      }
      vault-5 = {
        role                 = "vault"
        subnet_key           = "c"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-vault"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-vault"
        root_volume_size_gib = 20
        private_ip           = "10.0.3.15"
        data_volume_id       = "vol-00000000000000005"
      }
    }
  }

  override_data {
    target = data.aws_subnet.node["vault-3"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_ebs_volume.node["vault-3"]
    values = {
      availability_zone    = "us-east-1b"
      id                   = "vol-00000000000000003"
      encrypted            = true
      multi_attach_enabled = false
    }
  }

  override_data {
    target = data.aws_subnet.node["vault-4"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_ebs_volume.node["vault-4"]
    values = {
      availability_zone    = "us-east-1b"
      id                   = "vol-00000000000000004"
      encrypted            = true
      multi_attach_enabled = false
    }
  }

  override_data {
    target = data.aws_subnet.node["vault-5"]
    values = {
      availability_zone       = "us-east-1c"
      availability_zone_id    = "use1-az3"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_ebs_volume.node["vault-5"]
    values = {
      availability_zone    = "us-east-1c"
      id                   = "vol-00000000000000005"
      encrypted            = true
      multi_attach_enabled = false
    }
  }

  assert {
    condition     = length(aws_volume_attachment.node) == 5 && length(aws_instance.node) == 5
    error_message = "Vault must attach one dedicated encrypted data volume per Raft member."
  }
}

run "gitlab_roles" {
  command = plan

  variables {
    nodes = {
      gitlab-app-1 = {
        role                 = "gitlab_app"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_app"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_app"
        root_volume_size_gib = 20
      }
      gitlab-app-2 = {
        role                 = "gitlab_app"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_app"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_app"
        root_volume_size_gib = 20
      }
      gitlab-sidekiq-3 = {
        role                 = "gitlab_sidekiq"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_sidekiq"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_sidekiq"
        root_volume_size_gib = 20
      }
      gitlab-sidekiq-4 = {
        role                 = "gitlab_sidekiq"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_sidekiq"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_sidekiq"
        root_volume_size_gib = 20
      }
      gitlab-gitaly-5 = {
        role                 = "gitlab_gitaly"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_gitaly"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_gitaly"
        root_volume_size_gib = 20
        private_ip           = "10.0.1.15"
        data_volume_id       = "vol-00000000000000005"
      }
      gitlab-gitaly-6 = {
        role                 = "gitlab_gitaly"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_gitaly"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_gitaly"
        root_volume_size_gib = 20
        private_ip           = "10.0.2.16"
        data_volume_id       = "vol-00000000000000006"
      }
      gitlab-gitaly-7 = {
        role                 = "gitlab_gitaly"
        subnet_key           = "c"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_gitaly"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_gitaly"
        root_volume_size_gib = 20
        private_ip           = "10.0.3.17"
        data_volume_id       = "vol-00000000000000007"
      }
      gitlab-praefect-8 = {
        role                 = "gitlab_praefect"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_praefect"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_praefect"
        root_volume_size_gib = 20
      }
      gitlab-praefect-9 = {
        role                 = "gitlab_praefect"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_praefect"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_praefect"
        root_volume_size_gib = 20
      }
      gitlab-praefect-10 = {
        role                 = "gitlab_praefect"
        subnet_key           = "c"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_praefect"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab_praefect"
        root_volume_size_gib = 20
      }
      gitlab-runner-11 = {
        role                 = "gitlab_runner"
        subnet_key           = "a"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_runner"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab-runner-11"
        root_volume_size_gib = 20
      }
      gitlab-runner-12 = {
        role                 = "gitlab_runner"
        subnet_key           = "b"
        ami_id               = "ami-0123456789abcdef0"
        instance_type        = "m7i.large"
        instance_profile     = "prod-gitlab_runner"
        security_group_ids   = ["sg-0123456789abcdef0"]
        config_secret_arn    = "arn:aws:secretsmanager:us-east-1:111122223333:secret:config-gitlab-runner-12"
        root_volume_size_gib = 20
      }
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-app-2"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-sidekiq-4"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-gitaly-6"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_ebs_volume.node["gitlab-gitaly-6"]
    values = {
      availability_zone    = "us-east-1b"
      id                   = "vol-00000000000000006"
      encrypted            = true
      multi_attach_enabled = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-gitaly-7"]
    values = {
      availability_zone       = "us-east-1c"
      availability_zone_id    = "use1-az3"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_ebs_volume.node["gitlab-gitaly-7"]
    values = {
      availability_zone    = "us-east-1c"
      id                   = "vol-00000000000000007"
      encrypted            = true
      multi_attach_enabled = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-praefect-9"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-praefect-10"]
    values = {
      availability_zone       = "us-east-1c"
      availability_zone_id    = "use1-az3"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  override_data {
    target = data.aws_subnet.node["gitlab-runner-12"]
    values = {
      availability_zone       = "us-east-1b"
      availability_zone_id    = "use1-az2"
      vpc_id                  = "vpc-0123456789abcdef0"
      map_public_ip_on_launch = false
    }
  }

  assert {
    condition     = length(aws_instance.node) == 12 && length(aws_volume_attachment.node) == 3
    error_message = "GitLab should plan independent application, Sidekiq, Gitaly, Praefect and Runner roles."
  }
}
