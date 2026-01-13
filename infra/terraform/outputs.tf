output "public_ip" {
  value = oci_core_instance.vm.public_ip
}

output "url" {
  value = "http://${oci_core_instance.vm.public_ip}/"
}
