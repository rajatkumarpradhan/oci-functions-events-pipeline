output "function_id" {
  value = module.functions.function_id
}

output "events_rule_id" {
  value = module.events.rule_id
}

output "failure_queue_id" {
  value = module.queue.queue_id
}
