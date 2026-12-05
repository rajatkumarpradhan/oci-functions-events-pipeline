resource "oci_objectstorage_bucket" "input" {
  compartment_id        = var.compartment_ocid
  name                  = "fn-image-input"
  namespace             = var.namespace
  access_type           = "NoPublicAccess"
  object_events_enabled = true
  freeform_tags = {
    project = "oci-functions-events-pipeline"
  }
}
