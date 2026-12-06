# Platform networking stack

Set the S3 bucket, key and Region in your environment's backend file. Initialize
with that file, for example `terraform init -backend-config=envs/stg.backend.hcl`.
The example enables S3 lockfiles and also retains the DynamoDB setting for
existing deployments. Keep dual locking until every writer supports S3 locking
and the backend role can read, write and delete the lock object.

If this stack was previously initialized locally, preserve a secure backup of
its state and migrate with `terraform init -migrate-state -backend-config=envs/stg.backend.hcl`.
Confirm the VPC in the first remote plan before allowing writes. Consumers can
use the VPC and subnet outputs through their existing state access boundary.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.68 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_vpc"></a> [vpc](#module\_vpc) | ../../../../vpc | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_availability_zones"></a> [availability\_zones](#input\_availability\_zones) | Availability Zones used for subnet placement. | `list(string)` | n/a | yes |
| <a name="input_database_subnets"></a> [database\_subnets](#input\_database\_subnets) | IPv4 CIDR blocks for database subnets. | `list(string)` | `[]` | no |
| <a name="input_enable_nat_gateway"></a> [enable\_nat\_gateway](#input\_enable\_nat\_gateway) | Whether to create NAT gateways for private subnet egress. | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name used in resource names and tags. | `string` | n/a | yes |
| <a name="input_private_subnets"></a> [private\_subnets](#input\_private\_subnets) | IPv4 CIDR blocks for private subnets. | `list(string)` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name used in resource names and tags. | `string` | n/a | yes |
| <a name="input_public_subnets"></a> [public\_subnets](#input\_public\_subnets) | IPv4 CIDR blocks for public subnets. | `list(string)` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | AWS region where the networking resources are created. | `string` | n/a | yes |
| <a name="input_single_nat_gateway"></a> [single\_nat\_gateway](#input\_single\_nat\_gateway) | Whether to share one NAT gateway across Availability Zones. | `bool` | `true` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | IPv4 CIDR block for the VPC. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_private_subnet_ids"></a> [private\_subnet\_ids](#output\_private\_subnet\_ids) | Private subnet IDs for downstream workloads. |
| <a name="output_public_subnet_ids"></a> [public\_subnet\_ids](#output\_public\_subnet\_ids) | Public subnet IDs for downstream workloads. |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | VPC ID for downstream workloads. |
<!-- END_TF_DOCS -->