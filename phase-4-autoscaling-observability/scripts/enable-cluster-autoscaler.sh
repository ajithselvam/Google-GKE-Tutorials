#!/usr/bin/env bash
# Enable Cluster Autoscaler on an existing Standard GKE cluster (zonal).
# Usage: ./enable-cluster-autoscaler.sh PROJECT_ID CLUSTER_NAME ZONE
# For new clusters, add: --enable-autoscaling --min-nodes=1 --max-nodes=5

set -e
PROJECT_ID="${1:?PROJECT_ID}"
CLUSTER_NAME="${2:?CLUSTER_NAME}"
ZONE="${3:?ZONE}"

gcloud container clusters update "$CLUSTER_NAME" \
  --zone="$ZONE" \
  --project="$PROJECT_ID" \
  --enable-autoscaling \
  --min-nodes=1 \
  --max-nodes=5

echo "Cluster autoscaler enabled. Min 1, max 5 nodes."
