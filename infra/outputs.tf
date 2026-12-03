output "public_ip" {
  value = yandex_compute_instance.demo.network_interface[0].nat_ip_address
}

output "registry_id" {
  value = yandex_container_registry.demo.id
}
