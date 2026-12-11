# INFO: 2026-12-12 - Use `scalable-target` module for storage autoscaling
moved {
  from = aws_appautoscaling_target.storage[0]
  to   = module.storage_autoscaling[0].aws_appautoscaling_target.this
}

# `moved` can not move the policy, because its key in `scalable-target` module is
# the policy name, which depends on `var.name`. Terraform forgets the policy
# without deleting it, and the module creates the policy with the same name.
# `PutScalingPolicy` updates the existing policy in place.
removed {
  from = aws_appautoscaling_policy.storage

  lifecycle {
    destroy = false
  }
}
