terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "iap.googleapis.com",
    "oslogin.googleapis.com",
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "lab" {
  name                    = "block-storage-vpc"
  auto_create_subnetworks = false

  depends_on = [google_project_service.apis]
}

resource "google_compute_subnetwork" "lab" {
  name                     = "block-storage-subnet"
  region                   = var.region
  ip_cidr_range            = "10.60.0.0/24"
  network                  = google_compute_network.lab.id
  private_ip_google_access = true
}

resource "google_compute_firewall" "iap_ssh" {
  name    = "block-storage-allow-iap-ssh"
  network = google_compute_network.lab.name

  direction     = "INGRESS"
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["block-storage-ssh"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_instance" "app" {
  name         = "block-storage-app"
  machine_type = "e2-micro"
  zone         = var.zone

  tags = ["block-storage-ssh"]

  boot_disk {
    auto_delete = true

    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab.id
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  labels = {
    purpose = "pca-lab"
    section = "block-storage"
  }

  lifecycle {
    ignore_changes = [attached_disk]
  }

  depends_on = [google_project_service.apis]
}

resource "google_compute_disk" "data" {
  name = "block-storage-data"
  type = "pd-balanced"
  zone = var.zone
  size = var.data_disk_size_gb

  labels = {
    purpose = "pca-lab"
    section = "block-storage"
  }

  depends_on = [google_project_service.apis]
}

resource "google_compute_attached_disk" "data" {
  disk        = google_compute_disk.data.self_link
  instance    = google_compute_instance.app.self_link
  device_name = "app-data"
  mode        = "READ_WRITE"
}
