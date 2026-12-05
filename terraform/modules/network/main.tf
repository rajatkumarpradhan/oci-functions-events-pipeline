resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_ocid
  display_name   = "fn-pipeline-vcn"
  cidr_blocks    = ["10.40.0.0/16"]
  dns_label      = "fnpipe"
}

data "oci_core_services" "all" {
}

resource "oci_core_service_gateway" "this" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "all-services"
  services {
    service_id = data.oci_core_services.all.services[0].id
  }
}

resource "oci_core_route_table" "private" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "private-rt"
  route_rules {
    network_entity_id = oci_core_service_gateway.this.id
    destination       = data.oci_core_services.all.services[0].cidr_block
    destination_type  = "SERVICE_CIDR_BLOCK"
  }
}

resource "oci_core_security_list" "private" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.this.id
  display_name   = "private-sl"
  egress_security_rules {
    protocol    = "all"
    destination = data.oci_core_services.all.services[0].cidr_block
  }
  ingress_security_rules {
    protocol = "6"
    source   = "10.40.0.0/16"
  }
}

resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.this.id
  display_name               = "fn-subnet"
  cidr_block                 = "10.40.1.0/24"
  route_table_id             = oci_core_route_table.private.id
  security_list_ids          = [oci_core_security_list.private.id]
  prohibit_public_ip_on_vnic = true
  dns_label                  = "fnsubnet"
}
