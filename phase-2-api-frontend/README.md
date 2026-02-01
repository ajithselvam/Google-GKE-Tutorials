# Phase 2: API + Frontend on GKE

Multi-service app: backend API (ClusterIP), frontend (Ingress), ConfigMaps/Secrets, liveness/readiness probes, resource limits.

## Prerequisites

- GKE cluster (e.g. from Phase 1) and `kubectl` configured
- Artifact Registry repo (e.g. `gke-learning`)

## 1. Build and push images

```bash
export PROJECT_ID=your-gcp-project-id
export REGION=us-central1
export API_IMAGE=$REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/gke-api:latest
export FRONTEND_IMAGE=$REGION-docker.pkg.dev/$PROJECT_ID/gke-learning/gke-frontend:latest

# API
docker build -t $API_IMAGE -f api/Dockerfile api/
docker push $API_IMAGE

# Frontend
docker build -t $FRONTEND_IMAGE -f frontend/Dockerfile frontend/
docker push $FRONTEND_IMAGE
```

## 2. Deploy to GKE

Apply ConfigMap and Secret first, then replace image placeholders and apply manifests:

```bash
kubectl apply -f k8s/configmap.yaml -f k8s/secret.yaml

# Replace placeholders
sed "s|IMAGE_API_PLACEHOLDER|$API_IMAGE|g" k8s/api-deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/api-service.yaml

sed "s|IMAGE_FRONTEND_PLACEHOLDER|$FRONTEND_IMAGE|g" k8s/frontend-deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/frontend-service.yaml
kubectl apply -f k8s/ingress.yaml
```

## 3. Get Ingress IP

```bash
kubectl get ingress frontend-ingress
# Wait for ADDRESS; then open http://<ADDRESS>
```

## 4. Optional: static IP and managed cert

- Reserve: `gcloud compute addresses create my-static-ip --global`
- Add annotation to Ingress: `kubernetes.io/ingress.global-static-ip-name: my-static-ip`
- For HTTPS: create a ManagedCertificate and reference it in Ingress annotations.
