#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"

for i in $(seq 1 20); do
  END=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
  START=$(date -u -v-5M +"%Y-%m-%dT%H:%M:%SZ")

  DATA=$(
    curl -sS -G \
      -H "Authorization: Bearer $(gcloud auth print-access-token)" \
      "https://monitoring.googleapis.com/v3/projects/${PROJECT}/timeSeries" \
      --data-urlencode 'filter=metric.type="istio.io/service/server/request_count" AND resource.type="k8s_container" AND metric.labels.destination_service_name="echo" AND metric.labels.destination_service_namespace="mesh-demo" AND metric.labels.response_code="500"' \
      --data-urlencode "interval.startTime=${START}" \
      --data-urlencode "interval.endTime=${END}" \
      --data-urlencode "view=FULL"
  )

  LOCATIONS=$(echo "$DATA" | jq -r '
    [.timeSeries[]?.resource.labels.location] |
    unique |
    join(", ")
  ')

  echo "[$i] 500 errors seen in: ${LOCATIONS:-none}"

  if echo "$LOCATIONS" | grep -q "europe-west1-c"; then
    echo "✅ Cluster B errors detected in Cloud Monitoring"
    exit 0
  fi

  sleep 20
done

echo "❌ No Cluster B errors detected"
exit 1
