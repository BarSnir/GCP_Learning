#!/usr/bin/env bash
set -euo pipefail

LOCATION=$(terraform output -raw location)
KEYRING=$(terraform output -raw key_ring_name)

echo "===== KEY RING ====="
gcloud kms keyrings describe "$KEYRING" \
  --location="$LOCATION"

echo
echo "===== KEYS ====="
gcloud kms keys list \
  --keyring="$KEYRING" \
  --location="$LOCATION"

echo
echo "===== SYMMETRIC KEY VERSIONS ====="
gcloud kms keys versions list \
  --key="symmetric-key" \
  --keyring="$KEYRING" \
  --location="$LOCATION"

echo
echo "===== SIGNING KEY VERSIONS ====="
gcloud kms keys versions list \
  --key="signing-key" \
  --keyring="$KEYRING" \
  --location="$LOCATION"
