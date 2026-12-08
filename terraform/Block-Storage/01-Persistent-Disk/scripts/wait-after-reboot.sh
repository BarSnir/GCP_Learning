#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p .runtime

vm="$(terraform output -raw vm_name)"
project="$(terraform output -raw project_id)"
zone="$(terraform output -raw zone)"

for attempt in {1..12}; do
  echo "[$attempt/12] Checking SSH, mount and saved file..."

  if gcloud compute ssh "$vm" \
    --project="$project" \
    --zone="$zone" \
    --tunnel-through-iap \
    --quiet \
    --command='
      echo "Boot time:"
      uptime -s
      mountpoint -q /mnt/app-data || exit 20
      findmnt /mnt/app-data
      grep -Fx "Persistent Disk - Exercise 01" /mnt/app-data/proof.txt || exit 21
    ' \
    -- -o ConnectTimeout=10 -o ConnectionAttempts=1 \
    > .runtime/reboot-check.log 2>&1; then

    cat .runtime/reboot-check.log
    echo "PASS: Disk mounted and file contents verified."
    exit 0
  fi

  cat .runtime/reboot-check.log

  if grep -Eqi 'permission denied|not authorized|forbidden|403' \
    .runtime/reboot-check.log; then
    echo "STOP: Access error requires investigation."
    exit 1
  fi

  if (( attempt < 12 )); then
    sleep 10
  fi
done

echo "FAILED: Readiness checks did not pass."
gcloud compute instances describe "$vm" \
  --project="$project" \
  --zone="$zone" \
  --format='yaml(status,lastStartTimestamp,disks)'

exit 1
