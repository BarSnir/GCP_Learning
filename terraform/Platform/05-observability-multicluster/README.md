
---

# Exercise 5 - Observability & Multi-Cluster Service Mesh

## What We Built

- Two GKE clusters in the same Fleet
- Managed Cloud Service Mesh on both clusters
- TRAFFIC_DIRECTOR managed control plane
- Managed data plane on both clusters
- Cross-cluster service discovery
- Cross-cluster load balancing
- Cloud Service Mesh observability through Cloud Monitoring

## Multi-Cluster Architecture

Cluster A:
- caller
- echo-v1

Cluster B:
- echo-v2

The same Kubernetes Service named echo existed in both clusters.

A caller running in Cluster A successfully received responses from:

- CLUSTER-A-V1
- CLUSTER-B-V2

This demonstrated cross-cluster endpoint discovery and load balancing.

## Observability

A continuous load generator produced traffic to echo.

Cloud Monitoring detected Service Mesh metrics in both locations:

- europe-west1-b
- europe-west1-c

Metrics showed:

- HTTP response codes
- request counts
- response latency
- MUTUAL_TLS authentication

Example observed latency:

- europe-west1-b: approximately 0.99 ms
- europe-west1-c: approximately 1.16 ms

## Failure Detection

echo-v2 in Cluster B was temporarily configured to return HTTP 500.

Cloud Monitoring eventually reported HTTP 500 metrics specifically from:

europe-west1-c

This demonstrated that Service Mesh telemetry can help identify
which cluster is producing errors in a multi-cluster environment.

## Lessons Learned

1. Fleet does not merge Kubernetes clusters into one cluster.
2. Each cluster keeps its own Kubernetes API server.
3. Fleet provides a common management layer.
4. Managed Cloud Service Mesh can discover endpoints across Fleet members.
5. Workloads in one cluster can communicate with workloads in another cluster through the mesh.
6. Both clusters require working network connectivity between Pod CIDRs.
7. Envoy provides the Service Mesh data plane in each cluster.
8. Cloud Monitoring exposes request volume, latency and HTTP error metrics.
9. Mesh telemetry can be grouped by cluster location.
10. MUTUAL_TLS can be observed directly in Service Mesh metrics.
11. Monitoring data is not instantaneous and may take around a minute or more to appear.
12. Continuous readiness and metric monitoring scripts are preferable to repeated manual checks.
13. A multi-cluster failure can be isolated by location using Service Mesh telemetry.

## Final Result

Cluster A Mesh: ACTIVE
Cluster B Mesh: ACTIVE
Cross-Cluster Discovery: Working
Cross-Cluster Traffic: Working
mTLS: Working
Request Metrics: Working
Latency Metrics: Working
Cluster-Specific Error Detection: Working

Exercise 5 completed successfully.
