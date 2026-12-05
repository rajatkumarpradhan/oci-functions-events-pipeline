output "subnet_id" {
  value = oci_core_subnet.private.id
}

output "test_surface" {
  value = {
    private_subnet = oci_core_subnet.private.prohibit_public_ip_on_vnic
    has_sgw        = oci_core_service_gateway.this.display_name == "all-services"
  }
}
