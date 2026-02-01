#!/usr/bin/env bash
# Run Cloud Build to build images and deploy to GKE.
# Usage: ./scripts/deploy.sh [PROJECT_ID] [CLUSTER_NAME] [ZONE_OR_REGION]
# Example: ./scripts/deploy.sh my-project gke-learning-cluster us-central1-a

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

PROJECT_ID="${1:-${PROJECT_ID}}"
CLUSTER_NAME="${2:-gke-learning-cluster}"
LOCATION="${3:-us-central1-a}"
REGION="${REGION:-us-central1}"

if [[ -z "$PROJECT_ID" ]]; then
  echo "Usage: $0 PROJECT_ID [CLUSTER_NAME] [ZONE_OR_REGION]"
  echo "  or set PROJECT_ID (and optionally CLUSTER_NAME, REGION) in env"
  exit 1
fi

# Trigger substitution overrides for Cloud Build
gcloud builds submit \
  --project="$PROJECT_ID" \
  --config=phase-3-pipeline/cloudbuild.yaml \
  --substitutions="_PROJECT_ID=$PROJECT_ID,_REGION=$REGION,_CLUSTER_NAME=$CLUSTER_NAME,_CLUSTER_LOCATION=$LOCATION" \
  .

echo "Build and deploy submitted. Check Cloud Build console for status."
