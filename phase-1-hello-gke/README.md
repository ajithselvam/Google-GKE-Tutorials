# Phase 1: Hello GKE

Create a Standard GKE cluster, build and push a container to Artifact Registry, deploy with a Deployment and LoadBalancer Service, then tear down.

## Prerequisites

- `gcloud` CLI installed and configured (`gcloud auth login`, `gcloud config set project PROJECT_ID`)
- Docker (for local build) or use Cloud Build

## 1. Create a Standard GKE cluster

```bash
export PROJECT_ID=your-gcp-project-id
export ZONE=us-central1-a
export CLUSTER_NAME=hello-gke-cluster

gcloud container clusters create $CLUSTER_NAME \
  --zone $ZONE \
  --num-nodes 2 \
  --project $PROJECT_ID

gcloud container clusters get-credentials $CLUSTER_NAME --zone $ZONE --project $PROJECT_ID
```

## 2. Build and push image to Artifact Registry

```bash
export REGION=us-central1
gcloud artifacts repositories create gke-learning --repository-format=docker --location=$REGION --project=$PROJECT_ID 2>/dev/null || true

docker build -t $REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/hello-gke:latest .
docker push $REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/hello-gke:latest
```

Or with Cloud Build (no local Docker needed):

```bash
gcloud builds submit --tag $REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/hello-gke:latest --project=$PROJECT_ID
```

## 3. Deploy to GKE

Replace image placeholder and apply:

```bash
export IMAGE=$REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/hello-gke:latest
sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" k8s/deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/service.yaml
```

## 4. Verify and use

- Get external IP: `kubectl get svc hello-gke` (wait for EXTERNAL-IP)
- Scale replicas: `kubectl scale deployment hello-gke --replicas=3`
- View logs: `kubectl logs -l app=hello-gke -f --tail=50`

## 5. Tear down (avoid cost)

```bash
gcloud container clusters delete $CLUSTER_NAME --zone $ZONE --project $PROJECT_ID --quiet
```
