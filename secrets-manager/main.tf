resource "aws_secretsmanager_secret" "this" {
  for_each = toset(nonsensitive(sensitive(keys(var.secrets))))

  name                    = coalesce(var.secrets[each.key].name, "${var.project}/${var.environment}/${each.key}")
  description             = var.secrets[each.key].description
  kms_key_id              = var.secrets[each.key].kms_key_id
  recovery_window_in_days = var.secrets[each.key].recovery_window_in_days

  tags = merge(local.common_tags, var.secrets[each.key].tags, { Name = each.key })
}

resource "aws_secretsmanager_secret_version" "this" {
  # Only secret identifiers and a presence flag are needed to decide addresses.
  for_each = toset(nonsensitive(sensitive([
    for key, secret in var.secrets : key
    if secret.secret_value_version != null || secret.secret_string != null || secret.secret_key_value != null
  ])))

  secret_id = aws_secretsmanager_secret.this[each.key].id
  secret_string = var.secrets[each.key].secret_value_version != null ? null : (
    var.secrets[each.key].secret_string != null ? var.secrets[each.key].secret_string : jsonencode(var.secrets[each.key].secret_key_value)
  )
  secret_string_wo         = var.secrets[each.key].secret_value_version != null ? var.secret_values[each.key] : null
  secret_string_wo_version = var.secrets[each.key].secret_value_version
}
