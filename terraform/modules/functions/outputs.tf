output "function_id" {
  value = oci_functions_function.processor.id
}

output "app_id" {
  value = oci_functions_application.pipeline.id
}

output "test_surface" {
  value = {
    memory_mb    = oci_functions_function.processor.memory_in_mbs
    timeout_s    = oci_functions_function.processor.timeout_in_seconds
    source_type  = one([for s in oci_functions_function.processor.source_details : s.source_type])
    has_failure  = length(oci_functions_function.processor.failure_destination) == 1
    subnet_count = length(oci_functions_application.pipeline.subnet_ids)
  }
}
