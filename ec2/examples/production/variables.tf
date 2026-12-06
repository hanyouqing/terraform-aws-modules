variable "region" {
  description = "AWS region of the supplied network."
  type        = string
}

variable "account_id" {
  description = "AWS account that owns the EC2 instances."
  type        = string
}

variable "name" {
  description = "Stable deployment name used in EC2 and EBS tags."
  type        = string
}

variable "network" {
  description = "Existing VPC ID and named private subnet IDs. Accepts the VPC module outputs via an object."
  type = object({
    vpc_id                 = string
    private_subnet_ids_map = map(string)
  })
  default = null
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
}

variable "vault" {
  description = "Community Vault Raft settings. All nodes use the same KMS seal and TLS server name for Raft peer validation."
  type = object({
    kms_key_arn     = string
    tls_server_name = string
  })
  default = null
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
}
