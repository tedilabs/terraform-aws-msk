###################################################
# Storage Autoscaling for MSK Cluster
###################################################

locals {
  storage_autoscaling_policy_name = "${var.name}-storage-autoscaling"
}

module "storage_autoscaling" {
  source  = "tedilabs/misc/aws//modules/scalable-target"
  version = "~> 0.14.0"

  count = var.broker_storage.autoscaling.enabled ? 1 : 0

  region = var.region

  name = var.name

  service_namespace  = "kafka"
  resource_id        = aws_msk_cluster.this.arn
  scalable_dimension = "kafka:broker-storage:VolumeSize"

  # Application Auto Scaling raises the storage to the minimum capacity when the
  # target is registered or updated. `1` is the minimum storage per broker, so it
  # never grows the storage. MSK grows the storage only, so the minimum capacity
  # has no other effect.
  min_capacity = 1
  max_capacity = var.broker_storage.autoscaling.max_volume_size

  suspension = {
    scale_out = var.broker_storage.autoscaling.suspension.scale_out
  }

  target_tracking_policies = [{
    name         = local.storage_autoscaling_policy_name
    target_value = var.broker_storage.autoscaling.target_utilization
    predefined_metric = {
      type = "KafkaBrokerStorageUtilization"
    }
    # MSK does not support decreasing the size of broker storage.
    scale_in = {
      enabled = false
    }
    scale_out = {
      cooldown_period = var.broker_storage.autoscaling.scale_out_cooldown
    }
  }]

  resource_group = {
    enabled = false
  }
  module_tags_enabled = false

  tags = merge(
    local.module_tags,
    var.tags,
  )

  telemetry = {
    enabled = false
  }
}
