# Multi-region: two clusters + global load balancer

Run the same app in two GKE clusters in two regions and route traffic via global HTTP(S) load balancer.

## 1. Create two clusters

```bash
# Region 1
gcloud container clusters create gke-learning-us \
  --region=us-central1 --num-nodes=2 --project=PROJECT_ID

# Region 2
gcloud container clusters create gke-learning-eu \
  --region=europe-west1 --num-nodes=2 --project=PROJECT_ID
```

## 2. Deploy app to both clusters

Build and push the same image to Artifact Registry, then deploy (Phase 2 manifests) to each cluster:

```bash
kubectl config use-context gke_PROJECT_ID_us-central1_gke-learning-us
# apply Phase 2 k8s (api + frontend + ingress)

kubectl config use-context gke_PROJECT_ID_europe-west1_gke-learning-eu
# apply Phase 2 k8s (api + frontend + ingress)
```

## 3. Global HTTP(S) load balancer

- Reserve a global static IP: `gcloud compute addresses create lb-ip --global`
- Create a global external Application Load Balancer (or classic HTTP(S) LB):
  - Backend services: create one per cluster/region (NEGs pointing to each cluster’s Ingress or Service).
  - For GKE, you can use multi-cluster Ingress (see [GKE multi-cluster](https://cloud.google.com/kubernetes-engine/docs/concepts/multi-cluster)) so a single Ingress resource fronts multiple clusters, and the LB is created automatically.
- Or use **GKE Multi-Cluster Ingress**: enable multi-cluster in Fleet, register clusters, create an Ingress with `multicluster.ingress.gke.io` annotation and backend clusters; Google creates the global LB and NEGs.

## 4. Multi-cluster Ingress (summary)

1. Enable Fleet/Multi-cluster: register both clusters.
2. Create a MultiClusterService and MultiClusterIngress (or the equivalent Ingress with annotation) that references both clusters.
3. Traffic is distributed across regions by the global LB; health checks and session affinity can be configured.

See: [GKE Multi-cluster Ingress](https://cloud.google.com/kubernetes-engine/docs/how-to/multi-cluster-ingress).
