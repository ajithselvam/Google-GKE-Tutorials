#!/usr/bin/env bash
# Create a private GKE Standard cluster (no public node IPs; control plane has private endpoint optional).
# Access: use IAP Tunnel, or a bastion in the same VPC, or enable master authorized networks and use gcloud from a machine that can reach the private endpoint.
# Usage: ./create-private-cluster.sh PROJECT_ID CLUSTER_NAME ZONE

set -e
PROJECT_ID="${1:?PROJECT_ID}"
CLUSTER_NAME="${2:?CLUSTER_NAME}"
ZONE="${3:?ZONE}"

gcloud container clusters create "$CLUSTER_NAME" \
  --zone="$ZONE" \
  --project="$PROJECT_ID" \
  --num-nodes=2 \
  --enable-ip-alias \
  --enable-private-nodes \
  --master-ipv4-cidr=172.16.0.0/28 \
  --no-enable-basic-auth \
  --no-issue-client-certificate

echo "Private cluster created. To access from Cloud Shell or a VM with private access:"
echo "  gcloud container clusters get-credentials $CLUSTER_NAME --zone=$ZONE --project=$PROJECT_ID"
echo "For IAP tunnel (from your laptop): use a bastion VM and kubectl there, or gcloud container clusters get-credentials and proxy."
