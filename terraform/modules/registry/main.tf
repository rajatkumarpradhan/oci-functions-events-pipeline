resource "oci_artifacts_container_repository" "processor" {
  compartment_id = var.compartment_ocid
  display_name   = "pipeline/image-processor"
  is_immutable   = false
  is_public      = false
}
