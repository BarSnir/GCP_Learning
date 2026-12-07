terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  region = var.region
  zone   = var.zone
}

data "google_project" "current" {}

locals {
  compute_service_agent = "service-${data.google_project.current.number}@compute-system.iam.gserviceaccount.com"
}

resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "kms" {
  service            = "cloudkms.googleapis.com"
  disable_on_destroy = false
}

resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_compute_network" "cmek" {
  name                    = var.network_name
  auto_create_subnetworks = false

  depends_on = [
    google_project_service.compute
  ]
}

resource "google_compute_subnetwork" "cmek" {
  name          = var.subnet_name
  region        = var.region
  network       = google_compute_network.cmek.id
  ip_cidr_range = "10.70.0.0/24"
}

resource "google_compute_firewall" "iap_ssh" {
  name    = "cmek-iap-ssh"
  network = google_compute_network.cmek.name

  direction = "INGRESS"

  source_ranges = [
    "35.235.240.0/20"
  ]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_kms_key_ring" "cmek" {
  name     = "pca-cmek-${random_id.suffix.hex}"
  location = var.region

  depends_on = [
    google_project_service.kms
  ]
}

resource "google_kms_crypto_key" "disk" {
  name     = "compute-disk-key"
  key_ring = google_kms_key_ring.cmek.id
  purpose  = "ENCRYPT_DECRYPT"

  rotation_period = "2592000s"

  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "SOFTWARE"
  }
}

resource "google_kms_crypto_key_iam_member" "compute_service_agent" {
  crypto_key_id = google_kms_crypto_key.disk.id

  role = "roles/cloudkms.cryptoKeyEncrypterDecrypter"

  member = "serviceAccount:${local.compute_service_agent}"

  depends_on = [
    google_project_service.compute
  ]
}

resource "google_compute_disk" "cmek_data" {
  name = "cmek-data"
  zone = var.zone

  type = "pd-standard"
  size = 10

  disk_encryption_key {
    kms_key_self_link = google_kms_crypto_key.disk.id
  }

  depends_on = [
    google_kms_crypto_key_iam_member.compute_service_agent
  ]
}

resource "google_compute_disk" "cmek_data_v2" {
  name = "cmek-data-v2"
  zone = var.zone

  type = "pd-standard"
  size = 10

  disk_encryption_key {
    kms_key_self_link = google_kms_crypto_key.disk.id
  }

  depends_on = [
    google_kms_crypto_key_iam_member.compute_service_agent
  ]
}

resource "google_compute_instance" "cmek_vm" {
  name         = "cmek-vm"
  machine_type = var.machine_type
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      type  = "pd-standard"
      size  = 10
    }
  }

  attached_disk {
    source            = google_compute_disk.cmek_data.self_link
    device_name       = "cmek-data"
    mode              = "READ_WRITE"
    kms_key_self_link = google_kms_crypto_key.disk.id
  }

  network_interface {
    subnetwork = google_compute_subnetwork.cmek.id
  }

  metadata_startup_script = file("${path.module}/scripts/startup.sh")

  depends_on = [
    google_compute_firewall.iap_ssh
  ]
}
