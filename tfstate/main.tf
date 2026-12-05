# Legacy credentials are retired separately after their consumers have migrated.
removed {
  from = aws_iam_access_key.terraform
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_iam_user_policy.terraform_state
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_iam_user.terraform
  lifecycle {
    destroy = false
  }
}

data "aws_partition" "current" {}

locals {
  bucket_id  = var.state_bucket == null ? aws_s3_bucket.terraform_state[0].id : var.state_bucket.name
  bucket_arn = var.state_bucket == null ? aws_s3_bucket.terraform_state[0].arn : var.state_bucket.arn

  backend_access_policies = {
    for name, key in var.state_keys : name => jsonencode({
      Version = "2012-10-17"
      Statement = concat([
        {
          Effect   = "Allow"
          Action   = ["s3:ListBucket"]
          Resource = local.bucket_arn
          Condition = {
            StringEquals = { "s3:prefix" = [key, "${key}.tflock", "env:/"] }
          }
        },
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject"]
          Resource = "${local.bucket_arn}/${key}"
        },
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
          Resource = "${local.bucket_arn}/${key}.tflock"
        }
        ], var.kms_key_id == null ? [] : [{
          Effect   = "Allow"
          Action   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey"]
          Resource = var.kms_key_id
          Condition = {
            StringEquals = {
              "kms:ViaService"                   = "s3.${var.region}.${data.aws_partition.current.dns_suffix}"
              "kms:EncryptionContext:aws:s3:arn" = [local.bucket_arn, "${local.bucket_arn}/${key}", "${local.bucket_arn}/${key}.tflock"]
            }
          }
          }], flatten([for table in aws_dynamodb_table.terraform_state_lock : [{
            Effect   = "Allow"
            Action   = ["dynamodb:DescribeTable"]
            Resource = table.arn
            }, {
            Effect   = "Allow"
            Action   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
            Resource = table.arn
            Condition = {
              "ForAllValues:StringEquals" = {
                "dynamodb:LeadingKeys" = ["${local.bucket_id}/${key}", "${local.bucket_id}/${key}-md5"]
              }
              Null = { "dynamodb:LeadingKeys" = "false" }
            }
      }]]))
    })
  }
}
