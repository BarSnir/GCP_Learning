#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"

for i in $(seq 1 40); do
  echo
  echo "===== CHECK $i ====="

  STATUS=$(gcloud container fleet mesh describe \
    --project="$PROJECT" \
    --format=json)

  echo "$STATUS" | jq -r '
    .membershipStates
    | to_entries[]
    | "\(.key | split("/")[-1]): control=\(.value.servicemesh.controlPlaneManagement.state) data=\(.value.servicemesh.dataPlaneManagement.state)"
  '

  ACTIVE_COUNT=$(
    echo "$STATUS" | jq '
      [
        .membershipStates[]
        | select(
            .servicemesh.controlPlaneManagement.state == "ACTIVE"
            and
            .servicemesh.dataPlaneManagement.state == "ACTIVE"
          )
      ] | length
    '
  )

  if [ "$ACTIVE_COUNT" -eq 2 ]; then
    echo
    echo "✅ Both clusters are fully ACTIVE"
    exit 0
  fi

  ERROR_COUNT=$(
    echo "$STATUS" | jq '
      [
        .membershipStates[]
        | select(
            .servicemesh.controlPlaneManagement.state == "STALLED"
            or
            .servicemesh.dataPlaneManagement.state == "STALLED"
            or
            .servicemesh.controlPlaneManagement.state == "ERROR"
            or
            .servicemesh.dataPlaneManagement.state == "ERROR"
          )
      ] | length
    '
  )

  if [ "$ERROR_COUNT" -gt 0 ]; then
    echo
    echo "❌ Mesh entered an error/stalled state"
    gcloud container fleet mesh describe --project="$PROJECT"
    exit 1
  fi

  sleep 15
done

echo
echo "❌ Timed out waiting for both clusters"

gcloud container fleet mesh describe --project="$PROJECT"

exit 1
