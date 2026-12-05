output "rule_id" {
  value = oci_events_rule.object_created.id
}

output "test_surface" {
  value = {
    enabled     = oci_events_rule.object_created.is_enabled
    action_type = one([for a in oci_events_rule.object_created.actions : one([for i in a.action : i.action_type])])
    action_fn   = one([for a in oci_events_rule.object_created.actions : one([for i in a.action : i.function_id])])
    has_bucket  = can(regex("bucketName", oci_events_rule.object_created.condition))
    has_event   = can(regex("createobject", oci_events_rule.object_created.condition))
  }
}
