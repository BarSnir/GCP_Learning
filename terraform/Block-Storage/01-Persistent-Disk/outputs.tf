output "project_id" {
  value = var.project_id
}

output "vm_name" {
  value = google_compute_instance.app.name
}

output "zone" {
  value = google_compute_instance.app.zone
}

output "internal_ip" {
  value = google_compute_instance.app.network_interface[0].network_ip
}

output "ssh_command" {
  value = "gcloud compute ssh ${google_compute_instance.app.name} --project=${var.project_id} --zone=${var.zone} --tunnel-through-iap"
}

output "data_disk_name" {
  value = google_compute_disk.data.name
}

output "data_disk_device" {
  value = "/dev/disk/by-id/google-${google_compute_attached_disk.data.device_name}"
}
