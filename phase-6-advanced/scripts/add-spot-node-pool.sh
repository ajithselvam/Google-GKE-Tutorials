#!/usr/bin/env bash
# Add a Spot (preemptible) node pool to an existing Standard GKE cluster.
# Use taints/tolerations to schedule only workloads that tolerate spot evictions.
# Usage: ./add-spot-node-pool.sh PROJECT_ID CLUSTER_NAME ZONE POOL_NAME

set -e
PROJECT_ID="${1:?PROJECT_ID}"
CLUSTER_NAME="${2:?CLUSTER_NAME}"
ZONE="${3:?ZONE}"
POOL_NAME="${4:-spot-pool}"

gcloud container node-pools create "$POOL_NAME" \
  --cluster="$CLUSTER_NAME" \
  --zone="$ZONE" \
  --project="$PROJECT_ID" \
  --node-locations="$ZONE" \
  --machine-type=e2-medium \
  --preemptible \
  --num-nodes=1 \
  --min-nodes=0 \
  --max-nodes=3 \
  --enable-autoscaling \
  --node-taints=cloud.google.com/gke-preemptible=true:NoSchedule

echo "Spot node pool created. Use toleration in Deployments that should run on spot:"
echo "  tolerations:"
echo "    - key: cloud.google.com/gke-preemptible"
echo "      operator: Equal"
echo "      value: \"true\""
echo "      effect: NoSchedule"
