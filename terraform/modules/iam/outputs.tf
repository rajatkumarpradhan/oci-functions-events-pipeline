output "dynamic_group_id" {
  value = oci_identity_dynamic_group.functions.id
}

output "test_surface" {
  value = {
    statements = length(oci_identity_policy.functions.statements)
    scoped     = alltrue([for s in oci_identity_policy.functions.statements : can(regex("fn-pipeline-functions", s))])
    match_fn   = can(regex("fnfunc", oci_identity_dynamic_group.functions.matching_rule))
  }
}
