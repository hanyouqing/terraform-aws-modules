# Secrets Manager Module

Manages AWS Secrets Manager secrets. **Do not commit secret values.** Inject `secret_string` / `secret_key_value` via `TF_VAR_secrets` or CI secrets only.

## Features

- Map of secrets with optional versions
- KMS CMK support
- 30-day recovery window by default
- Sensitive variable marking

## Examples

| Example | Description |
|---------|-------------|
| [basic](./examples/basic/) | Minimal secure setup |
| [complete](./examples/complete/) | Production-oriented options |

## License

Apache License 2.0 — see root [LICENSE](../LICENSE) and [NOTICE](../NOTICE). Independent original module (not a verbatim copy of third-party module source).

### Write-only secret values

Set `secret_value_version = 1` on the secret metadata and pass the matching
value through the module's ephemeral `secret_values` map. In the root module,
declare the source variable sensitive and ephemeral, and inject it through
your secret store at plan and apply. Keep names and version counters in regular
configuration and increment the counter for rotation. For example:

```hcl
variable "secret_values" {
  type      = map(string)
  sensitive = true
  ephemeral = true
}

module "secrets" {
  source        = "./secrets-manager"
  project       = "example"
  environment   = "dev"
  secrets       = { app = { secret_value_version = 1 } }
  secret_values = var.secret_values
}
```

For legacy `secret_string` or `secret_key_value`, move to the write-only input
with a fresh value. Review the rotation plan and update consumers in sequence.
Old plans and state versions can still contain the old secret. Rotate it and
handle stored copies under your state retention policy. For out-of-band value
management, declare only the metadata.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.68 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.68.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_secretsmanager_secret.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment name (dev, test, stg, prod) | `string` | n/a | yes |
| <a name="input_project"></a> [project](#input\_project) | Project name used in default tags | `string` | n/a | yes |
| <a name="input_secret_values"></a> [secret\_values](#input\_secret\_values) | Write-only payloads by secret key. Set via a secure ephemeral input and increment secret\_value\_version for rotation. | `map(string)` | `{}` | no |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | Map of Secrets Manager secrets. Prefer generating values outside Terraform when possible. | <pre>map(object({<br/>    name                    = optional(string, null)<br/>    description             = optional(string, "")<br/>    kms_key_id              = optional(string, null)<br/>    recovery_window_in_days = optional(number, 30)<br/>    secret_value_version    = optional(number, null)<br/>    secret_string           = optional(string, null)<br/>    secret_key_value        = optional(map(string), null)<br/>    tags                    = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags merged into all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_secret_arns"></a> [secret\_arns](#output\_secret\_arns) | Map of secret ARNs |
| <a name="output_secret_ids"></a> [secret\_ids](#output\_secret\_ids) | Map of secret IDs/names |
<!-- END_TF_DOCS -->
