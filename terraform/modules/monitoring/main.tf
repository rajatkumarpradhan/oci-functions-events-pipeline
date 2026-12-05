resource "oci_ons_notification_topic" "alerts" {
  compartment_id = var.compartment_ocid
  name           = "fn-pipeline-alerts"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.alerts.id
  protocol       = "EMAIL"
  endpoint       = var.alarm_email
}

resource "oci_monitoring_alarm" "fn_errors" {
  compartment_id        = var.compartment_ocid
  display_name          = "fn-pipeline-invocation-errors"
  metric_compartment_id = var.compartment_ocid
  namespace             = "oci_faas"
  query                 = "FunctionInvocationErrors[1m]{resourceId = \"${var.function_id}\"}.sum() > 0"
  severity              = "CRITICAL"
  is_enabled            = true
  destinations          = [oci_ons_notification_topic.alerts.id]
  pending_duration      = "PT5M"
  body                  = "Image processor function is failing; check the failure queue and function logs."
}
