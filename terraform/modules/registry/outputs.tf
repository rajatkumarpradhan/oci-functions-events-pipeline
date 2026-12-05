output "repository_id" {
  value = oci_artifacts_container_repository.processor.id
}

output "test_surface" {
  value = {
    is_public = oci_artifacts_container_repository.processor.is_public
  }
}
