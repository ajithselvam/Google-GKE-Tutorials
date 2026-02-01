# GKE Commands Reference

All `gcloud` and `kubectl` commands used across the GKE learning path. Replace placeholders (PROJECT_ID, CLUSTER_NAME, ZONE, REGION, etc.) with your values.

---

## gcloud: Auth and config

```bash
gcloud auth login
gcloud config set project PROJECT_ID
gcloud config get-value project
```

---

## gcloud: Clusters

### Create Standard cluster (zonal)

```bash
gcloud container clusters create CLUSTER_NAME \
  --zone=ZONE \
  --num-nodes=2 \
  --project=PROJECT_ID
```

### Create Standard cluster with autoscaling

```bash
gcloud container clusters create CLUSTER_NAME \
  --zone=ZONE \
  --enable-autoscaling \
  --min-nodes=1 \
  --max-nodes=5 \
  --num-nodes=2 \
  --project=PROJECT_ID
```

### Create Autopilot cluster (regional)

```bash
gcloud container clusters create-auto CLUSTER_NAME \
  --region=REGION \
  --project=PROJECT_ID
```

### Create private cluster

```bash
gcloud container clusters create CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID \
  --num-nodes=2 \
  --enable-ip-alias \
  --enable-private-nodes \
  --master-ipv4-cidr=172.16.0.0/28 \
  --no-enable-basic-auth \
  --no-issue-client-certificate
```

### Get credentials (zonal)

```bash
gcloud container clusters get-credentials CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID
```

### Get credentials (regional)

```bash
gcloud container clusters get-credentials CLUSTER_NAME \
  --region=REGION \
  --project=PROJECT_ID
```

### Update cluster: enable Workload Identity

```bash
gcloud container clusters update CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID \
  --workload-pool=PROJECT_ID.svc.id.goog
```

### Update cluster: enable autoscaling (existing Standard cluster)

```bash
gcloud container clusters update CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID \
  --enable-autoscaling \
  --min-nodes=1 \
  --max-nodes=5
```

### Update cluster: enable Gateway API (for canary)

```bash
gcloud container clusters update CLUSTER_NAME \
  --gateway-api=standard \
  --zone=ZONE \
  --project=PROJECT_ID
```

### Delete cluster

```bash
gcloud container clusters delete CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID \
  --quiet
```

### List clusters

```bash
gcloud container clusters list --project=PROJECT_ID
gcloud container clusters describe CLUSTER_NAME --zone=ZONE --project=PROJECT_ID
```

---

## gcloud: Node pools

### Add Spot (preemptible) node pool

```bash
gcloud container node-pools create POOL_NAME \
  --cluster=CLUSTER_NAME \
  --zone=ZONE \
  --project=PROJECT_ID \
  --node-locations=ZONE \
  --machine-type=e2-medium \
  --preemptible \
  --num-nodes=1 \
  --min-nodes=0 \
  --max-nodes=3 \
  --enable-autoscaling \
  --node-taints=cloud.google.com/gke-preemptible=true:NoSchedule
```

### List node pools

```bash
gcloud container node-pools list --cluster=CLUSTER_NAME --zone=ZONE --project=PROJECT_ID
```

---

## gcloud: Artifact Registry

### Create Docker repository

```bash
gcloud artifacts repositories create gke-learning \
  --repository-format=docker \
  --location=REGION \
  --project=PROJECT_ID
```

### Configure Docker for Artifact Registry

```bash
gcloud auth configure-docker REGION-docker.pkg.dev --project=PROJECT_ID
```

---

## gcloud: Cloud Build

### Submit build (single image)

```bash
gcloud builds submit --tag REGION-docker.pkg.dev/PROJECT_ID/gke-learning/IMAGE_NAME:latest --project=PROJECT_ID .
```

### Submit build with config and substitutions (pipeline)

```bash
gcloud builds submit --project=PROJECT_ID \
  --config=phase-3-pipeline/cloudbuild.yaml \
  --substitutions="_PROJECT_ID=PROJECT_ID,_REGION=REGION,_CLUSTER_NAME=CLUSTER_NAME,_CLUSTER_LOCATION=ZONE_OR_REGION" \
  .
```

---

## gcloud: IAM and Workload Identity

### Create GCP service account

```bash
gcloud iam service-accounts create SA_NAME \
  --project=PROJECT_ID \
  --display-name="GKE workload"
```

### Bind K8s SA to GCP SA (Workload Identity)

```bash
GCP_SA_EMAIL=SA_NAME@PROJECT_ID.iam.gserviceaccount.com
K8S_SA_ID=serviceAccount:PROJECT_ID.svc.id.goog[NAMESPACE/K8S_SA_NAME]

gcloud iam service-accounts add-iam-policy-binding "$GCP_SA_EMAIL" \
  --project=PROJECT_ID \
  --role=roles/iam.workloadIdentityUser \
  --member="$K8S_SA_ID"
```

---

## gcloud: Networking

### Reserve global static IP (for Ingress / LB)

```bash
gcloud compute addresses create ADDRESS_NAME --global --project=PROJECT_ID
gcloud compute addresses create ADDRESS_NAME --region=REGION --project=PROJECT_ID
```

---

## kubectl: Context and config

```bash
kubectl config current-context
kubectl config use-context CONTEXT_NAME
kubectl config get-contexts
```

---

## kubectl: Apply manifests

### Phase 1 (Hello GKE)

```bash
sed "s|IMAGE_PLACEHOLDER|IMAGE|g" phase-1-hello-gke/k8s/deployment.yaml | kubectl apply -f -
kubectl apply -f phase-1-hello-gke/k8s/service.yaml
```

### Phase 2 (API + frontend)

```bash
kubectl apply -f phase-2-api-frontend/k8s/configmap.yaml -f phase-2-api-frontend/k8s/secret.yaml
sed "s|IMAGE_API_PLACEHOLDER|API_IMAGE|g" phase-2-api-frontend/k8s/api-deployment.yaml | kubectl apply -f -
kubectl apply -f phase-2-api-frontend/k8s/api-service.yaml
sed "s|IMAGE_FRONTEND_PLACEHOLDER|FRONTEND_IMAGE|g" phase-2-api-frontend/k8s/frontend-deployment.yaml | kubectl apply -f -
kubectl apply -f phase-2-api-frontend/k8s/frontend-service.yaml
kubectl apply -f phase-2-api-frontend/k8s/ingress.yaml
```

### Phase 4 (HPA, PDB)

```bash
kubectl apply -f phase-4-autoscaling-observability/k8s/hpa.yaml
kubectl apply -f phase-4-autoscaling-observability/k8s/pdb.yaml
```

### Phase 5 (RBAC, Workload Identity namespace/SA)

```bash
kubectl apply -f phase-5-security/k8s/workload-identity/namespace.yaml
kubectl apply -f phase-5-security/k8s/workload-identity/k8s-serviceaccount.yaml
kubectl apply -f phase-5-security/k8s/rbac/role-developer.yaml
kubectl apply -f phase-5-security/k8s/rbac/rolebinding-developer.yaml
```

### Phase 6 (Spot batch, canary)

```bash
kubectl apply -f phase-6-advanced/k8s/spot-batch-deployment.yaml
# Canary: replace placeholders then apply canary/k8s-canary-simple.yaml
```

---

## kubectl: Annotate (Workload Identity)

```bash
kubectl annotate serviceaccount K8S_SA_NAME -n NAMESPACE \
  iam.gke.io/gcp-service-account=GCP_SA_NAME@PROJECT_ID.iam.gserviceaccount.com
```

---

## kubectl: Get and list

```bash
kubectl get nodes
kubectl get pods
kubectl get pods -A
kubectl get pods -l app=api
kubectl get pods -w
kubectl get svc
kubectl get svc hello-gke
kubectl get ingress
kubectl get ingress frontend-ingress
kubectl get deployment
kubectl get hpa
kubectl get pdb
kubectl get namespaces
```

---

## kubectl: Scale and rollout

```bash
kubectl scale deployment DEPLOYMENT_NAME --replicas=N
kubectl scale deployment api --replicas=2
kubectl rollout status deployment/DEPLOYMENT_NAME
kubectl rollout history deployment/DEPLOYMENT_NAME
kubectl rollout undo deployment/DEPLOYMENT_NAME
```

---

## kubectl: Logs and exec

```bash
kubectl logs POD_NAME
kubectl logs -l app=hello-gke -f --tail=50
kubectl logs -l app=api -f --tail=100
kubectl exec -it POD_NAME -- sh
```

---

## kubectl: Node drain (test PDB)

```bash
kubectl drain NODE_NAME --ignore-daemonsets --delete-emptydir
kubectl uncordon NODE_NAME
```

---

## kubectl: Delete

```bash
kubectl delete deployment DEPLOYMENT_NAME
kubectl delete svc SERVICE_NAME
kubectl delete ingress INGRESS_NAME
kubectl delete -f path/to/manifest.yaml
kubectl delete namespace NAMESPACE
```

---

## Variable reference

| Variable        | Example              |
|----------------|----------------------|
| PROJECT_ID     | my-gcp-project       |
| CLUSTER_NAME   | gke-learning-cluster |
| ZONE           | us-central1-a        |
| REGION         | us-central1           |
| IMAGE          | REGION-docker.pkg.dev/PROJECT_ID/gke-learning/hello-gke:latest |
| API_IMAGE      | REGION-docker.pkg.dev/PROJECT_ID/gke-learning/gke-api:latest   |
| FRONTEND_IMAGE | REGION-docker.pkg.dev/PROJECT_ID/gke-learning/gke-frontend:latest |
