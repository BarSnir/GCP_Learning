output "project_id" {
  value = var.project_id
}

output "cluster_a_name" {
  value = google_container_cluster.cluster_a.name
}

output "cluster_b_name" {
  value = google_container_cluster.cluster_b.name
}

output "cluster_a_zone" {
  value = var.zone_a
}

output "cluster_b_zone" {
  value = var.zone_b
}

output "membership_a" {
  value = google_gke_hub_membership.cluster_a.membership_id
}

output "membership_b" {
  value = google_gke_hub_membership.cluster_b.membership_id
}

output "cluster_a_credentials" {
  value = "gcloud container clusters get-credentials ${var.cluster_a_name} --zone ${var.zone_a} --project ${var.project_id}"
}

output "cluster_b_credentials" {
  value = "gcloud container clusters get-credentials ${var.cluster_b_name} --zone ${var.zone_b} --project ${var.project_id}"
}
