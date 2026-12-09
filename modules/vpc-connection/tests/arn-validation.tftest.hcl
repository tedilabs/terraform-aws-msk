mock_provider "aws" {
  mock_data "aws_subnet" {
    defaults = { vpc_id = "vpc-0123456789abcdef0", availability_zone = "us-east-1a" }
  }
}

mock_provider "telemetry" {}

variables {
  name           = "arn-test"
  region         = "us-east-1"
  telemetry      = { enabled = false }
  resource_group = { enabled = false }
  cluster        = "arn:aws:kafka:us-east-1:123456789012:cluster/example/uuid-1"
  authentication = "SASL_IAM"
  subnets        = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
}

run "commercial_arn" {
  command = plan

  variables {
    cluster = "arn:aws:kafka:us-east-1:123456789012:cluster/example/uuid-1"
  }
}

run "govcloud_arn" {
  command = plan

  variables {
    cluster = "arn:aws-us-gov:kafka:us-gov-west-1:123456789012:cluster/example/uuid-1"
  }
}

run "china_arn" {
  command = plan

  variables {
    cluster = "arn:aws-cn:kafka:cn-north-1:123456789012:cluster/example/uuid-1"
  }
}

run "malformed" {
  command = plan

  variables {
    cluster = "arn:aws:kafka:broken"
  }

  expect_failures = [var.cluster]
}

run "plain_name" {
  command = plan

  variables {
    cluster = "example"
  }

  expect_failures = [var.cluster]
}

run "wrong_service" {
  command = plan

  variables {
    cluster = "arn:aws:s3:us-east-1:123456789012:cluster/example/uuid-1"
  }

  expect_failures = [var.cluster]
}

run "wrong_resource" {
  command = plan

  variables {
    cluster = "arn:aws:kafka:us-east-1:123456789012:other/example"
  }

  expect_failures = [var.cluster]
}
