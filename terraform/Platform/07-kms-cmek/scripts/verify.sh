#!/usr/bin/env bash
set -euo pipefail

ZONE=$(terraform output -raw zone)
KEYRING=$(terraform output -raw key_ring_name)
KEY=$(terraform output -raw crypto_key_name)
DISK=$(terraform output -raw disk_name)
VM=$(terraform output -raw vm_name)

echo "===== KMS KEY ====="
gcloud kms keys describe "$KEY" \
  --keyring="$KEYRING" \
  --location="$(terraform output -raw region)" \
  --format="yaml(name,purpose,primary,rotationPeriod)"

echo
echo "===== CMEK DISK ====="
gcloud compute disks describe "$DISK" \
  --zone="$ZONE" \
  --format="json(name,status,diskEncryptionKey)"

echo
echo "===== VM ====="
gcloud compute instances describe "$VM" \
  --zone="$ZONE" \
  --format="table(name,status,machineType.basename())"
