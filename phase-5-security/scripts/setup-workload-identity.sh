#!/usr/bin/env bash
# Set up Workload Identity: enable on cluster, create GCP SA, bind K8s SA to GCP SA.
# Usage: ./setup-workload-identity.sh PROJECT_ID CLUSTER_NAME LOCATION K8S_NAMESPACE K8S_SA_NAME GCP_SA_NAME
# Example: ./setup-workload-identity.sh my-project gke-cluster us-central1-a gke-learning api-workload-identity gke-api-sa

set -e
PROJECT_ID="${1:?PROJECT_ID}"
CLUSTER_NAME="${2:?CLUSTER_NAME}"
LOCATION="${3:?LOCATION}"
K8S_NAMESPACE="${4:-gke-learning}"
K8S_SA_NAME="${5:-api-workload-identity}"
GCP_SA_NAME="${6:-gke-api-sa}"

GCP_SA_EMAIL="${GCP_SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
K8S_SA_ID="serviceAccount:${PROJECT_ID}.svc.id.goog[${K8S_NAMESPACE}/${K8S_SA_NAME}]"

echo "Enabling Workload Identity on cluster..."
gcloud container clusters update "$CLUSTER_NAME" \
  --zone="$LOCATION" \
  --project="$PROJECT_ID" \
  --workload-pool="${PROJECT_ID}.svc.id.goog"

echo "Creating GCP service account $GCP_SA_EMAIL (if not exists)..."
gcloud iam service-accounts create "$GCP_SA_NAME" \
  --project="$PROJECT_ID" \
  --display-name="GKE API workload" 2>/dev/null || true

echo "Allowing K8s SA to impersonate GCP SA..."
gcloud iam service-accounts add-iam-policy-binding "$GCP_SA_EMAIL" \
  --project="$PROJECT_ID" \
  --role="roles/iam.workloadIdentityUser" \
  --member="$K8S_SA_ID"

echo "Done. Annotate the K8s ServiceAccount with:"
echo "  iam.gke.io/gcp-service-account: $GCP_SA_EMAIL"
echo "Then set serviceAccountName: $K8S_SA_NAME on your Deployment (in namespace $K8S_NAMESPACE)."
