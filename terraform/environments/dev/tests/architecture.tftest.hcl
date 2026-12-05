mock_provider "oci" {}

override_data {
  target = module.network.data.oci_core_services.all
  values = {
    services = [
      {
        id         = "ocid1.service.oc1..tftest"
        cidr_block = "all-bom-services-in-oracle-services-network"
        name       = "All BOM Services In Oracle Services Network"
      }
    ]
  }
}

variables {
  region           = "ap-mumbai-1"
  tenancy_ocid     = "ocid1.tenancy.oc1..tftest"
  compartment_ocid = "ocid1.compartment.oc1..tftest"
  alarm_email      = "tftest@example.com"
  namespace        = "tftestns"
  processor_image  = "bom.ocir.io/tftestns/pipeline/image-processor:1.0.0"
}

run "function_uses_container_image" {
  command = plan
  assert {
    condition     = module.functions.test_surface.source_type == "CONTAINER_IMAGE"
    error_message = "function must run a container image"
  }
}

run "function_sized_for_free_tier" {
  command = plan
  assert {
    condition     = tonumber(module.functions.test_surface.memory_mb) <= 1024 && tonumber(module.functions.test_surface.timeout_s) <= 120
    error_message = "memory and timeout must stay small (free tier friendly)"
  }
}

run "function_has_failure_destination" {
  command = plan
  assert {
    condition     = module.functions.test_surface.has_failure
    error_message = "function must send failures to the queue"
  }
}

run "bucket_emits_events_and_stays_private" {
  command = plan
  assert {
    condition     = module.bucket.test_surface.events_on && module.bucket.test_surface.access_type == "NoPublicAccess"
    error_message = "input bucket must emit object events and stay private"
  }
}

run "events_rule_targets_function" {
  command = plan
  assert {
    condition     = module.events.test_surface.action_type == "FAAS" && module.events.test_surface.enabled
    error_message = "rule must invoke the function (FAAS) and be enabled"
  }
  assert {
    condition     = module.events.test_surface.has_bucket && module.events.test_surface.has_event
    error_message = "rule condition must filter on the bucket name and createobject event"
  }
}

run "subnet_is_private" {
  command = plan
  assert {
    condition     = module.network.test_surface.private_subnet
    error_message = "function subnet must prohibit public IPs"
  }
}

run "queue_retention_one_week" {
  command = plan
  assert {
    condition     = tonumber(module.queue.test_surface.retention_days) == 7
    error_message = "failure queue retention must be 7 days"
  }
}

run "alarm_and_iam_wired" {
  command = apply
  assert {
    condition     = module.monitoring.test_surface.severity == "CRITICAL" && module.monitoring.test_surface.namespace == "oci_faas" && module.monitoring.test_surface.enabled
    error_message = "alarm must be CRITICAL on oci_faas and enabled"
  }
  assert {
    condition     = module.monitoring.test_surface.dest_is_topic
    error_message = "alarm destination must be the ONS topic"
  }
  assert {
    condition     = tonumber(module.iam.test_surface.statements) == 4 && module.iam.test_surface.scoped && module.iam.test_surface.match_fn
    error_message = "IAM policy must hold four dynamic-group-scoped statements matching fnfunc"
  }
  assert {
    condition     = module.events.test_surface.action_fn == module.functions.function_id
    error_message = "rule action must point at the created function"
  }
}
