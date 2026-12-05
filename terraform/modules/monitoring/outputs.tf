output "alarm_id" {
  value = oci_monitoring_alarm.fn_errors.id
}

output "topic_id" {
  value = oci_ons_notification_topic.alerts.id
}

output "test_surface" {
  value = {
    severity      = oci_monitoring_alarm.fn_errors.severity
    namespace     = oci_monitoring_alarm.fn_errors.namespace
    enabled       = oci_monitoring_alarm.fn_errors.is_enabled
    dest_is_topic = one([for d in oci_monitoring_alarm.fn_errors.destinations : d]) == oci_ons_notification_topic.alerts.id
    scoped_to_fn  = can(regex(var.function_id, oci_monitoring_alarm.fn_errors.query))
  }
}
