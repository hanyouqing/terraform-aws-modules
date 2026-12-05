locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  env     = local.env_vars.locals.environment
  project = local.env_vars.locals.project
}

terraform {
  source = "git::ssh://git@github.com/hanyouqing/terraform-aws-modules.git//organizations?ref=2d0da38b5318c8d27d15f4d27a8dfc85d6a63ab9"
  # source = "${dirname(find_in_parent_folders("root.hcl"))}/../organizations"
}

inputs = {
  project     = local.project
  environment = local.env
  accounts    = []
}
