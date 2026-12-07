output "location" {
  value = var.location
}

output "key_ring_name" {
  value = google_kms_key_ring.lab.name
}

output "symmetric_key_name" {
  value = google_kms_crypto_key.symmetric.name
}

output "signing_key_name" {
  value = google_kms_crypto_key.signing.name
}

output "symmetric_key_id" {
  value = google_kms_crypto_key.symmetric.id
}

output "signing_key_id" {
  value = google_kms_crypto_key.signing.id
}
