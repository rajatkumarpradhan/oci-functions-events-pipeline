resource "oci_identity_dynamic_group" "functions" {
  compartment_id = var.tenancy_ocid
  name           = "fn-pipeline-functions"
  description    = "Functions in the image pipeline application"
  matching_rule  = "ALL {resource.type = 'fnfunc', resource.compartment.id = '${var.compartment_ocid}'}"
}

resource "oci_identity_policy" "functions" {
  compartment_id = var.tenancy_ocid
  name           = "fn-pipeline-policy"
  description    = "Least-privilege grants for the image pipeline functions"
  statements = [
    "allow dynamic-group fn-pipeline-functions to read objects in compartment id ${var.compartment_ocid} where target.bucket.name='fn-image-input'",
    "allow dynamic-group fn-pipeline-functions to manage objects in compartment id ${var.compartment_ocid} where target.bucket.name='fn-image-input'",
    "allow dynamic-group fn-pipeline-functions to use queues in compartment id ${var.compartment_ocid}",
    "allow dynamic-group fn-pipeline-functions to use metrics in compartment id ${var.compartment_ocid}",
  ]
}
