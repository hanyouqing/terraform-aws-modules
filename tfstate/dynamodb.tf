resource "aws_dynamodb_table" "terraform_state_lock" {
  count        = var.enable_dynamodb_lock ? 1 : 0
  name         = local.table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }

  tags = merge(
    local.common_tags,
    {
      Name        = local.table_name
      Description = "Terraform state locking table"
    }
  )
}


moved {
  from = aws_dynamodb_table.terraform_state_lock
  to   = aws_dynamodb_table.terraform_state_lock[0]
}
