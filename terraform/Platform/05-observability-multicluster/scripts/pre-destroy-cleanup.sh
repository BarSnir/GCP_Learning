#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"
NETWORK="mesh-mc-network"

RULES=$(gcloud compute firewall-rules list \
  --project="$PROJECT" \
  --filter="network:$NETWORK AND name~'^gke-csm-thc-'" \
  --format="value(name)")

for rule in $RULES; do
  echo "Deleting managed mesh firewall rule: $rule"
  gcloud compute firewall-rules delete "$rule" \
    --project="$PROJECT" \
    --quiet
done
