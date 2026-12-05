resource "oci_queue_queue" "failures" {
  compartment_id                   = var.compartment_ocid
  display_name                     = "fn-failures"
  retention_in_seconds             = 604800
  visibility_in_seconds            = 60
  timeout_in_seconds               = 30
  dead_letter_queue_delivery_count = 5
  channel_consumption_limit        = 10
  freeform_tags = {
    project = "oci-functions-events-pipeline"
  }
}
