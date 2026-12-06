mock_provider "aws" {}
mock_provider "local" {}
mock_provider "random" {}

variables {
  project            = "example"
  environment        = "dev"
  region             = "us-east-1"
  vpc_id             = "vpc-0123456789abcdef0"
  private_subnet_ids = ["subnet-0123456789abcdef0"]
  ami_id             = "ami-0123456789abcdef0"
  subnet_type        = "private"
  instance_count     = 1
  instance_overrides = {
    example-dev-1 = { enable_monitoring = true }
  }
}

run "partial_override_inherits_hardened_defaults" {
  command = plan

  assert {
    condition = (
      aws_instance.main["example-dev-1"].metadata_options[0].http_tokens == "required" &&
      aws_instance.main["example-dev-1"].root_block_device[0].encrypted &&
      !aws_instance.main["example-dev-1"].associate_public_ip_address &&
      aws_instance.main["example-dev-1"].monitoring &&
      aws_instance.main["example-dev-1"].subnet_id == "subnet-0123456789abcdef0"
    )
    error_message = "A partial override must inherit IMDSv2, EBS encryption and private placement."
  }
}

run "rhel_requires_approved_image" {
  command = plan

  variables {
    os_type    = "rhel"
    os_version = "9"
    ami_id     = null
  }

  expect_failures = [aws_instance.main]
}

run "bootstrap_uses_only_secret_reference" {
  command = plan

  variables {
    enable_jump                  = true
    iam_instance_profile_enabled = true
    iam_instance_profile_name    = "jump-bootstrap"
    bootstrap_secret_arn         = "arn:aws:secretsmanager:us-east-1:111122223333:secret:jump-example"
  }

  assert {
    condition = (
      strcontains(local.instances["example-dev-1"].userdata_content, "export BOOTSTRAP_SECRET_ARN=") &&
      !strcontains(local.instances["example-dev-1"].userdata_content, "export JUMPSERVER_DB_PASSWORD=") &&
      length(random_password.jump_db) == 0 &&
      length(random_password.jump_redis) == 0 &&
      output.jump_db_password == null
    )
    error_message = "Bootstrap should receive an ARN without embedding or generating a password."
  }
}
