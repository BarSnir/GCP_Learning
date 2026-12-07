#!/bin/bash
set -euo pipefail

DEVICE="/dev/disk/by-id/google-cmek-data"

for i in $(seq 1 30); do
  if [ -b "$DEVICE" ]; then
    break
  fi
  sleep 2
done

if ! blkid "$DEVICE" >/dev/null 2>&1; then
  mkfs.ext4 -F "$DEVICE"
fi

mkdir -p /mnt/cmek

if ! mountpoint -q /mnt/cmek; then
  mount "$DEVICE" /mnt/cmek
fi

echo "CMEK disk mounted successfully" > /mnt/cmek/proof.txt
