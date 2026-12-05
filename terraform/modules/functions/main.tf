resource "oci_functions_application" "pipeline" {
  compartment_id = var.compartment_ocid
  display_name   = "image-pipeline"
  subnet_ids     = [var.subnet_id]
  config = {
    "INPUT_BUCKET" = "fn-image-input"
  }
}

resource "oci_functions_function" "processor" {
  application_id     = oci_functions_application.pipeline.id
  display_name       = "image-processor"
  memory_in_mbs      = 256
  timeout_in_seconds = 120

  source_details {
    source_type = "CONTAINER_IMAGE"
    image       = var.image
  }

  failure_destination {
    kind     = "QUEUE"
    queue_id = var.queue_id
  }
}
