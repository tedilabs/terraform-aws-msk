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
  broker_size    = 2
  broker_subnets = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
}

run "default_configuration" {
  command = plan
}

run "null_configuration" {
  command = plan

  variables {
    cluster_configuration = null
  }
}

run "commercial_configuration" {
  command = plan

  variables {
    cluster_configuration = "arn:aws:kafka:us-east-1:123456789012:configuration/example/uuid-1"
  }
}

run "govcloud_configuration" {
  command = plan

  variables {
    cluster_configuration = "arn:aws-us-gov:kafka:us-gov-west-1:123456789012:configuration/example/uuid-1"
  }
}

run "china_configuration" {
  command = plan

  variables {
    cluster_configuration = "arn:aws-cn:kafka:cn-north-1:123456789012:configuration/example/uuid-1"
  }
}

run "malformed" {
  command = plan

  variables {
    cluster_configuration = "arn:aws:kafka:broken"
  }

  expect_failures = [var.cluster_configuration]
}

run "wrong_service" {
  command = plan

  variables {
    cluster_configuration = "arn:aws:s3:us-east-1:123456789012:configuration/example/uuid"
  }

  expect_failures = [var.cluster_configuration]
}

run "wrong_resource" {
  command = plan

  variables {
    cluster_configuration = "arn:aws:kafka:us-east-1:123456789012:cluster/example/uuid"
  }

  expect_failures = [var.cluster_configuration]
}

run "missing_revision" {
  command = plan

  variables {
    cluster_configuration = "arn:aws:kafka:us-east-1:123456789012:configuration/example"
  }

  expect_failures = [var.cluster_configuration]
}
