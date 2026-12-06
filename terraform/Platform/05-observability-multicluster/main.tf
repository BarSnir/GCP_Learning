terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  required_apis = toset([
    "compute.googleapis.com",
    "container.googleapis.com",
    "gkehub.googleapis.com",
    "mesh.googleapis.com",
    "meshconfig.googleapis.com",
    "meshca.googleapis.com",
    "connectgateway.googleapis.com",
    "trafficdirector.googleapis.com",
    "networkservices.googleapis.com",
    "networksecurity.googleapis.com",
    "monitoring.googleapis.com",
    "logging.googleapis.com",
    "cloudtrace.googleapis.com"
  ])
}

resource "google_project_service" "apis" {
  for_each = local.required_apis

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "mesh" {
  name                    = var.network_name
  auto_create_subnetworks = false

  depends_on = [
    google_project_service.apis
  ]
}

resource "google_compute_subnetwork" "mesh" {
  name          = var.subnet_name
  region        = var.region
  network       = google_compute_network.mesh.id
  ip_cidr_range = "10.50.0.0/20"

  secondary_ip_range {
    range_name    = "pods-a"
    ip_cidr_range = "10.60.0.0/18"
  }

  secondary_ip_range {
    range_name    = "services-a"
    ip_cidr_range = "10.61.0.0/24"
  }

  secondary_ip_range {
    range_name    = "pods-b"
    ip_cidr_range = "10.60.64.0/18"
  }

  secondary_ip_range {
    range_name    = "services-b"
    ip_cidr_range = "10.61.1.0/24"
  }
}

resource "google_compute_firewall" "multicluster_pods" {
  name      = "mesh-multicluster-pods"
  network   = google_compute_network.mesh.name
  direction = "INGRESS"
  priority  = 900

  source_ranges = [
    "10.60.0.0/18",
    "10.60.64.0/18"
  ]

  target_tags = [
    "mesh-mc-node"
  ]

  allow {
    protocol = "all"
  }
}

resource "google_container_cluster" "cluster_a" {
  name     = var.cluster_a_name
  location = var.zone_a

  network    = google_compute_network.mesh.id
  subnetwork = google_compute_subnetwork.mesh.id

  initial_node_count  = 1
  deletion_protection = false

  release_channel {
    channel = "REGULAR"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods-a"
    services_secondary_range_name = "services-a"
  }

  node_config {
    machine_type = var.machine_type
    disk_type    = "pd-standard"
    disk_size_gb = 30
    image_type   = "COS_CONTAINERD"

    tags = [
      "mesh-mc-node"
    ]

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }

  depends_on = [
    google_project_service.apis
  ]
}

resource "google_container_cluster" "cluster_b" {
  name     = var.cluster_b_name
  location = var.zone_b

  network    = google_compute_network.mesh.id
  subnetwork = google_compute_subnetwork.mesh.id

  initial_node_count  = 1
  deletion_protection = false

  release_channel {
    channel = "REGULAR"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods-b"
    services_secondary_range_name = "services-b"
  }

  node_config {
    machine_type = var.machine_type
    disk_type    = "pd-standard"
    disk_size_gb = 30
    image_type   = "COS_CONTAINERD"

    tags = [
      "mesh-mc-node"
    ]

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }

  depends_on = [
    google_project_service.apis
  ]
}

resource "google_gke_hub_membership" "cluster_a" {
  membership_id = var.membership_a_name
  project       = var.project_id
  location      = var.region

  endpoint {
    gke_cluster {
      resource_link = "//container.googleapis.com/${google_container_cluster.cluster_a.id}"
    }
  }
}

resource "google_gke_hub_membership" "cluster_b" {
  membership_id = var.membership_b_name
  project       = var.project_id
  location      = var.region

  endpoint {
    gke_cluster {
      resource_link = "//container.googleapis.com/${google_container_cluster.cluster_b.id}"
    }
  }
}

resource "google_gke_hub_feature" "servicemesh" {
  name     = "servicemesh"
  location = "global"
  project  = var.project_id

  depends_on = [
    google_project_service.apis
  ]
}

resource "google_gke_hub_feature_membership" "mesh_a" {
  project             = var.project_id
  location            = "global"
  feature             = google_gke_hub_feature.servicemesh.name
  membership          = google_gke_hub_membership.cluster_a.membership_id
  membership_location = var.region

  mesh {
    management = "MANAGEMENT_AUTOMATIC"
  }
}

resource "google_gke_hub_feature_membership" "mesh_b" {
  project             = var.project_id
  location            = "global"
  feature             = google_gke_hub_feature.servicemesh.name
  membership          = google_gke_hub_membership.cluster_b.membership_id
  membership_location = var.region

  mesh {
    management = "MANAGEMENT_AUTOMATIC"
  }
}
