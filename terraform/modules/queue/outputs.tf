output "queue_id" {
  value = oci_queue_queue.failures.id
}

output "test_surface" {
  value = {
    retention_days = floor(oci_queue_queue.failures.retention_in_seconds / 86400)
    dlq_count      = oci_queue_queue.failures.dead_letter_queue_delivery_count
  }
}
