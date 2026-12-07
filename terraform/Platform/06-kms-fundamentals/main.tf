terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}

provider "google" {}

resource "google_project_service" "kms" {
  service            = "cloudkms.googleapis.com"
  disable_on_destroy = false
}

resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_kms_key_ring" "lab" {
  name     = "pca-kms-${random_id.suffix.hex}"
  location = var.location

  depends_on = [
    google_project_service.kms
  ]
}

resource "google_kms_crypto_key" "symmetric" {
  name            = "symmetric-key"
  key_ring        = google_kms_key_ring.lab.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = var.rotation_period

  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "SOFTWARE"
  }
}

resource "google_kms_crypto_key" "signing" {
  name     = "signing-key"
  key_ring = google_kms_key_ring.lab.id
  purpose  = "ASYMMETRIC_SIGN"

  version_template {
    algorithm        = "RSA_SIGN_PKCS1_2048_SHA256"
    protection_level = "SOFTWARE"
  }
}
