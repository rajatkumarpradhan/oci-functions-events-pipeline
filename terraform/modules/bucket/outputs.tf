output "bucket_name" {
  value = oci_objectstorage_bucket.input.name
}

output "test_surface" {
  value = {
    events_on   = oci_objectstorage_bucket.input.object_events_enabled
    access_type = oci_objectstorage_bucket.input.access_type
    bucket      = oci_objectstorage_bucket.input.name
  }
}
