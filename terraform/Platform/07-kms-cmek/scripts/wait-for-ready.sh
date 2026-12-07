#!/usr/bin/env bash
set -euo pipefail

ZONE=$(terraform output -raw zone)
DISK=$(terraform output -raw disk_name)
VM=$(terraform output -raw vm_name)

for i in $(seq 1 30); do
  VM_STATUS=$(gcloud compute instances describe "$VM" \
    --zone="$ZONE" \
    --format="value(status)" 2>/dev/null || true)

  DISK_STATUS=$(gcloud compute disks describe "$DISK" \
    --zone="$ZONE" \
    --format="value(status)" 2>/dev/null || true)

  echo "[$i] VM=${VM_STATUS:-unknown} DISK=${DISK_STATUS:-unknown}"

  if [ "$VM_STATUS" = "RUNNING" ] && [ "$DISK_STATUS" = "READY" ]; then
    if gcloud compute ssh "$VM" \
      --zone="$ZONE" \
      --tunnel-through-iap \
      --quiet \
      --command='test -f /mnt/cmek/proof.txt && cat /mnt/cmek/proof.txt' 2>/dev/null; then

      echo "✅ CMEK VM and disk are ready"
      exit 0
    fi
  fi

  sleep 10
done

echo "❌ Environment did not become ready"

./scripts/verify.sh
exit 1
