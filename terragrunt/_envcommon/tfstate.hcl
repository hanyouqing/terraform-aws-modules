locals {
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars  = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  state_lock_table = try(local.account_vars.locals.state_lock_table, "")
  env              = local.env_vars.locals.environment
  project          = local.env_vars.locals.project
  region           = local.region_vars.locals.region
}

terraform {
  source = "${dirname(find_in_parent_folders("root.hcl"))}/../tfstate"
  # source = "git::https://github.com/hanyouqing/terraform-aws-modules.git//tfstate"
}

inputs = {
  project     = local.project
  environment = local.env
  region      = local.region

  enable_dynamodb_lock       = local.state_lock_table != ""
  bucket_name                = local.account_vars.locals.state_bucket
  dynamodb_table_name        = local.state_lock_table != "" ? local.state_lock_table : null
  enable_versioning          = true
  enable_public_access_block = true
}
