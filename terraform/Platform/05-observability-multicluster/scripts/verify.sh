#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"

echo "===== FLEET MEMBERS ====="
gcloud container fleet memberships list --project="$PROJECT"

echo
echo "===== MESH STATUS ====="
gcloud container fleet mesh describe --project="$PROJECT"

echo
echo "===== CLUSTERS ====="
gcloud container clusters list --project="$PROJECT"
