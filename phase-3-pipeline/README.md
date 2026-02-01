# Phase 3: Pipeline to GKE

Automate build and deploy from code to GKE using Cloud Build. On push to `main`, build images, push to Artifact Registry, and run `kubectl apply` against your GKE cluster.

## Prerequisites

- GKE cluster (e.g. from Phase 2) and Artifact Registry repo `gke-learning`
- Cloud Build API enabled
- A service account for Cloud Build with:
  - `roles/container.developer` (or minimal: get-credentials + kubectl against the cluster)
  - `roles/artifactregistry.writer` (or push to the repo)
  - `roles/cloudbuild.builds.builder` (default Cloud Build SA)

## 1. One-off deploy (manual)

From repo root:

```bash
export PROJECT_ID=your-gcp-project-id
export CLUSTER_NAME=gke-learning-cluster
export ZONE=us-central1-a   # or REGION for regional cluster

./phase-3-pipeline/scripts/deploy.sh $PROJECT_ID $CLUSTER_NAME $ZONE
```

Or with `gcloud builds submit`:

```bash
gcloud builds submit --project=$PROJECT_ID \
  --config=phase-3-pipeline/cloudbuild.yaml \
  --substitutions="_PROJECT_ID=$PROJECT_ID,_CLUSTER_NAME=$CLUSTER_NAME,_CLUSTER_LOCATION=us-central1-a" \
  .
```

## 2. Trigger on push to main

1. Connect your repo (GitHub/GitLab/Cloud Source Repositories) in Cloud Build Triggers.
2. Create trigger:
   - Event: Push to a branch
   - Branch: `^main$`
   - Build configuration: Cloud Build configuration file
   - Location: `phase-3-pipeline/cloudbuild.yaml`
   - Substitution variables (optional): `_PROJECT_ID`, `_REGION`, `_CLUSTER_NAME`, `_CLUSTER_LOCATION`
3. Use a Cloud Build service account that has GKE and Artifact Registry access (see Prerequisites).

## 3. Staging cluster (optional)

- Create a second cluster (e.g. `gke-learning-staging`) and a second trigger or branch (e.g. `staging`) with substitution `_CLUSTER_NAME=gke-learning-staging`, `_CLUSTER_LOCATION=us-central1-b`.
- Promote by deploying the same image tag from staging to prod (re-run apply with prod cluster credentials and same SHORT_SHA).

## 4. Regional cluster

If your cluster is regional, set `_CLUSTER_LOCATION` to the region (e.g. `us-central1`) and change the get-credentials step in `cloudbuild.yaml` to use `--region=${_CLUSTER_LOCATION}` instead of `--zone=`. You may need a custom build step for that.
