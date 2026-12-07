#!/usr/bin/env bash
set -euo pipefail

LOCATION=$(terraform output -raw location)
KEYRING=$(terraform output -raw key_ring_name)

mkdir -p .runtime

echo -n "PCA Cloud KMS symmetric encryption demo" \
  > .runtime/plaintext.txt

echo "===== PLAINTEXT ====="
cat .runtime/plaintext.txt
echo

echo
echo "===== ENCRYPT ====="

gcloud kms encrypt \
  --location="$LOCATION" \
  --keyring="$KEYRING" \
  --key="symmetric-key" \
  --plaintext-file=.runtime/plaintext.txt \
  --ciphertext-file=.runtime/ciphertext.bin

echo "Ciphertext created:"
ls -lh .runtime/ciphertext.bin

echo
echo "===== DECRYPT ====="

gcloud kms decrypt \
  --location="$LOCATION" \
  --keyring="$KEYRING" \
  --key="symmetric-key" \
  --ciphertext-file=.runtime/ciphertext.bin \
  --plaintext-file=.runtime/decrypted.txt

cat .runtime/decrypted.txt
echo

echo
echo "===== VERIFY ====="

if cmp -s .runtime/plaintext.txt .runtime/decrypted.txt; then
  echo "✅ Decrypted content matches original plaintext"
else
  echo "❌ Decrypted content does not match"
  exit 1
fi
