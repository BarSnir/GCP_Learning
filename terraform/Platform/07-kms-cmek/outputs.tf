output "region" {
  value = var.region
}

output "zone" {
  value = var.zone
}

output "key_ring_name" {
  value = google_kms_key_ring.cmek.name
}

output "crypto_key_name" {
  value = google_kms_crypto_key.disk.name
}

output "crypto_key_id" {
  value = google_kms_crypto_key.disk.id
}

output "compute_service_agent" {
  value = local.compute_service_agent
}

output "disk_name" {
  value = google_compute_disk.cmek_data.name
}

output "second_disk_name" {
  value = google_compute_disk.cmek_data_v2.name
}

output "vm_name" {
  value = google_compute_instance.cmek_vm.name
}

output "ssh_command" {
  value = "gcloud compute ssh ${google_compute_instance.cmek_vm.name} --zone ${var.zone} --tunnel-through-iap"
}
