variable "name" {
  description = "Stable deployment name used in EC2 and EBS tags."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,47}$", var.name))
    error_message = "Use a 2–48 character lowercase deployment name."
  }
}

variable "network" {
  description = "Existing VPC ID and named private subnet IDs. Accepts the VPC module outputs via an object."
  type = object({
    vpc_id                 = string
    private_subnet_ids_map = map(string)
  })
  default = null

  validation {
    condition     = (var.network == null) != (var.vpc_remote_state == null)
    error_message = "Set exactly one of network or vpc_remote_state."
  }
}

variable "vpc_remote_state" {
  description = "Existing S3-backed VPC state. The key is the base key, before any workspace prefix."
  type = object({
    bucket               = string
    key                  = string
    region               = string
    workspace            = optional(string, "default")
    workspace_key_prefix = optional(string, "env:")
  })
  default = null
}

variable "nodes" {
  description = "EC2 nodes keyed by stable name. Each role uses a pinned AMI and an existing role-scoped instance profile."
  type = map(object({
    role                     = string
    subnet_key               = string
    ami_id                   = string
    instance_type            = string
    instance_profile         = string
    security_group_ids       = set(string)
    config_secret_arn        = string
    root_volume_size_gib     = number
    root_volume_kms_key_arn  = optional(string)
    target_groups            = optional(map(string), {})
    private_ip               = optional(string)
    bootstrap                = optional(bool, true)
    data_volume_id           = optional(string)
    protect_from_termination = optional(bool, true)
  }))

  validation {
    condition = length(var.nodes) > 0 && alltrue([
      for name, node in var.nodes :
      can(regex("^[a-z][a-z0-9-]{0,47}$", name)) &&
      contains(["gitlab_app", "gitlab_sidekiq", "gitlab_gitaly", "gitlab_praefect", "gitlab_runner", "vault", "jumpserver"], node.role) &&
      can(regex("^ami-[0-9a-f]+$", node.ami_id)) &&
      can(regex("^arn:[a-z0-9-]+:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:[a-zA-Z0-9/_+=.@-]+$", node.config_secret_arn)) &&
      (node.private_ip == null || can(cidrnetmask("${node.private_ip}/32"))) &&
      length(node.security_group_ids) > 0 &&
      node.root_volume_size_gib >= 8 && floor(node.root_volume_size_gib) == node.root_volume_size_gib
    ])
    error_message = "Supply valid named nodes with supported roles, pinned AMIs, secret ARNs, security groups and whole-number root volume sizes of at least 8 GiB."
  }

  validation {
    condition = alltrue([
      for node in values(var.nodes) :
      !contains(["gitlab_runner", "gitlab_sidekiq", "gitlab_gitaly"], node.role) || length(node.target_groups) == 0
    ])
    error_message = "Runner, Sidekiq and Gitaly nodes do not register with load balancers in this topology."
  }

  validation {
    condition = alltrue([
      for node in values(var.nodes) :
      contains(["gitlab_gitaly", "vault"], node.role) == can(regex("^vol-[0-9a-f]+$", node.data_volume_id))
    ])
    error_message = "Provide a dedicated existing EBS volume ID for each Gitaly or Vault node only."
  }

  validation {
    condition = length([for node in values(var.nodes) : node.data_volume_id if node.data_volume_id != null]) == length(distinct([
      for node in values(var.nodes) : node.data_volume_id if node.data_volume_id != null
    ]))
    error_message = "Each EBS data volume can be used by only one node."
  }

  validation {
    condition = length([for node in values(var.nodes) : node.config_secret_arn if node.role == "gitlab_runner"]) == length(distinct([
      for node in values(var.nodes) : node.config_secret_arn if node.role == "gitlab_runner"
    ]))
    error_message = "Each Runner manager must reference a distinct configuration secret."
  }
}

variable "vault" {
  description = "Community Vault Raft settings. All nodes use the same KMS seal and TLS server name for Raft peer validation."
  type = object({
    kms_key_arn     = string
    tls_server_name = string
  })
  default = null

  validation {
    condition = var.vault == null ? true : (
      can(regex("^arn:[a-z0-9-]+:kms:[a-z0-9-]+:[0-9]{12}:key/[0-9a-f-]+$", var.vault.kms_key_arn)) &&
      can(regex("^[a-zA-Z0-9][a-zA-Z0-9.-]+$", var.vault.tls_server_name))
    )
    error_message = "Vault requires a KMS key ARN and a DNS name present in all Vault listener certificates."
  }
}

variable "tags" {
  description = "Additional tags for instances and EBS volumes."
  type        = map(string)
  default     = {}
}

variable "application_endpoints" {
  description = "Shared database and Redis endpoints for GitLab Rails/Sidekiq and JumpServer. Accepts managed or self-managed services."
  type = map(object({
    database_host = string
    database_port = optional(number, 5432)
    redis_host    = string
    redis_port    = optional(number, 6379)
  }))
  default = {}

  validation {
    condition = alltrue([
      for workload, endpoints in var.application_endpoints :
      contains(["gitlab", "jumpserver"], workload) &&
      alltrue([for host in [endpoints.database_host, endpoints.redis_host] : can(regex("^[a-zA-Z0-9][a-zA-Z0-9.-]*$", host))]) &&
      alltrue([for port in [endpoints.database_port, endpoints.redis_port] : port >= 1 && port <= 65535 && floor(port) == port])
    ])
    error_message = "Use GitLab or JumpServer endpoint keys, DNS names or IPv4 addresses, and valid TCP ports."
  }
}
