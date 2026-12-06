#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"

for i in $(seq 1 20); do
  END=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
  START=$(date -u -v-10M +"%Y-%m-%dT%H:%M:%SZ")

  FILTER='metric.type="istio.io/service/server/request_count" AND metric.labels.destination_service_name="echo" AND metric.labels.destination_service_namespace="mesh-demo"'

  DATA=$(
    curl -sS -G \
      -H "Authorization: Bearer $(gcloud auth print-access-token)" \
      "https://monitoring.googleapis.com/v3/projects/${PROJECT}/timeSeries" \
      --data-urlencode "filter=${FILTER}" \
      --data-urlencode "interval.startTime=${START}" \
      --data-urlencode "interval.endTime=${END}" \
      --data-urlencode "view=FULL"
  )

  COUNT=$(echo "$DATA" | jq '.timeSeries // [] | length')

  echo "[$i] Found $COUNT echo metric time series"

  if [ "$COUNT" -gt 0 ]; then
    echo
    echo "✅ Cloud Service Mesh metrics detected"
    echo "$DATA" | jq -r '
      .timeSeries[] |
      [
        .resource.type,
        (.resource.labels.location // "-"),
        (.metric.labels.response_code // "-"),
        (.metric.labels.service_authentication_policy // "-"),
        (.points | length)
      ] | @tsv
    ' | column -t
    exit 0
  fi

  sleep 20
done

echo "❌ Metrics did not appear in the expected window"
exit 1
