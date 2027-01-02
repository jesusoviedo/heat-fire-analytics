output "vm_nombre" {
  description = "Nombre de la VM de Airbyte"
  value       = google_compute_instance.airbyte.name
}

output "vm_zona" {
  description = "Zona de la VM de Airbyte"
  value       = google_compute_instance.airbyte.zone
}
