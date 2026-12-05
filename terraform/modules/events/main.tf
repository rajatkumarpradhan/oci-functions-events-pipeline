resource "oci_events_rule" "object_created" {
  compartment_id = var.compartment_ocid
  display_name   = "image-created-invoke-fn"
  is_enabled     = true
  description    = "Invoke the processor function when an image lands in the input bucket"

  condition = jsonencode({
    eventType = ["com.oraclecloud.objectstorage.createobject"]
    data = {
      additionalDetails = {
        bucketName = [var.bucket_name]
      }
    }
  })

  actions {
    action {
      action_type = "FAAS"
      is_enabled  = true
      function_id = var.function_id
      description = "invoke image-processor"
    }
  }
}
