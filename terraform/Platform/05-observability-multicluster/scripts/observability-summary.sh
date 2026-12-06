#!/usr/bin/env bash
set -euo pipefail

PROJECT="pca-certifciation"

END=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
START=$(date -u -v-10M +"%Y-%m-%dT%H:%M:%SZ")
TOKEN=$(gcloud auth print-access-token)

get_metric() {
  local METRIC="$1"

  curl -sS -G \
    -H "Authorization: Bearer ${TOKEN}" \
    "https://monitoring.googleapis.com/v3/projects/${PROJECT}/timeSeries" \
    --data-urlencode "filter=metric.type=\"${METRIC}\" AND resource.type=\"k8s_container\" AND metric.labels.destination_service_name=\"echo\" AND metric.labels.destination_service_namespace=\"mesh-demo\"" \
    --data-urlencode "interval.startTime=${START}" \
    --data-urlencode "interval.endTime=${END}" \
    --data-urlencode "view=FULL"
}

echo "===== REQUESTS BY CLUSTER ====="

get_metric "istio.io/service/server/request_count" |
jq -r '
  [
    .timeSeries[]? as $s
    | $s.points[]?
    | {
        location: $s.resource.labels.location,
        code: ($s.metric.labels.response_code // "-"),
        count: (.value.int64Value | tonumber)
      }
  ]
  | group_by(.location)
  | .[]
  | "\(.[0].location): requests=\(map(.count)|add) codes=\(group_by(.code)|map("\(.[0].code)=\(map(.count)|add)")|join(","))"
'

echo
echo "===== LATENCY BY CLUSTER ====="

get_metric "istio.io/service/server/response_latencies" |
jq -r '
  [
    .timeSeries[]? as $s
    | $s.points[]?
    | {
        location: $s.resource.labels.location,
        count: (.value.distributionValue.count | tonumber),
        mean: (.value.distributionValue.mean // 0)
      }
  ]
  | group_by(.location)
  | .[]
  | (map(.count) | add) as $total
  | (map(.count * .mean) | add) as $weighted
  | "\(.[0].location): requests=\($total) avg_latency_ms=\(($weighted / $total) * 100 | round / 100)"
'
