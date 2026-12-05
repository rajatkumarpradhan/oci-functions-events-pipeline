module "network" {
  source           = "../../modules/network"
  compartment_ocid = var.compartment_ocid
}

module "bucket" {
  source           = "../../modules/bucket"
  compartment_ocid = var.compartment_ocid
  namespace        = var.namespace
}

module "registry" {
  source           = "../../modules/registry"
  compartment_ocid = var.compartment_ocid
}

module "queue" {
  source           = "../../modules/queue"
  compartment_ocid = var.compartment_ocid
}

module "functions" {
  source           = "../../modules/functions"
  compartment_ocid = var.compartment_ocid
  subnet_id        = module.network.subnet_id
  image            = var.processor_image
  queue_id         = module.queue.queue_id
}

module "events" {
  source           = "../../modules/events"
  compartment_ocid = var.compartment_ocid
  bucket_name      = module.bucket.bucket_name
  function_id      = module.functions.function_id
}

module "iam" {
  source           = "../../modules/iam"
  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
  app_id           = module.functions.app_id
}

module "monitoring" {
  source           = "../../modules/monitoring"
  compartment_ocid = var.compartment_ocid
  alarm_email      = var.alarm_email
  function_id      = module.functions.function_id
}
