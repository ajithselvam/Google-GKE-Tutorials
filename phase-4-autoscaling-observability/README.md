# Phase 4: Autoscaling, observability, and reliability

Add HPA, PDB, Cluster Autoscaler, and Cloud Monitoring dashboard/alert to the Phase 2 app.

## Prerequisites

- Phase 2 API + frontend deployed on GKE (api and frontend Deployments exist).
- GKE Standard cluster (Autopilot already manages scaling).

## 1. Apply HPA and PDB

```bash
kubectl apply -f phase-4-autoscaling-observability/k8s/hpa.yaml
kubectl apply -f phase-4-autoscaling-observability/k8s/pdb.yaml
```

Ensure the API deployment has at least 2 replicas so the PDB can be satisfied during a drain:

```bash
kubectl scale deployment api --replicas=2
```

## 2. Enable Cluster Autoscaler (Standard GKE only)

For an existing zonal cluster:

```bash
./phase-4-autoscaling-observability/scripts/enable-cluster-autoscaler.sh PROJECT_ID CLUSTER_NAME ZONE
```

For a new cluster, create it with:

```bash
gcloud container clusters create CLUSTER_NAME --zone=ZONE \
  --enable-autoscaling --min-nodes=1 --max-nodes=5 --num-nodes=2
```

## 3. Cloud Monitoring dashboard

- Open [Cloud Console > Monitoring > Dashboards](https://console.cloud.google.com/monitoring/dashboards).
- Create dashboard, then add widgets, or import a JSON (if your project supports it).
- The `monitoring/dashboard.json` is a template; replace `${CLUSTER_NAME}` and `${LOCATION}` with your cluster name and zone/region (e.g. `gke-learning-cluster`, `us-central1-a`).
- Metrics to add manually: **Kubernetes Container** > CPU utilization, Memory utilization, Restart count; filter by `cluster_name`, `container_name=api`.

## 4. Alert policy

- Open [Cloud Console > Monitoring > Alerting](https://console.cloud.google.com/monitoring/alerting).
- Create policy; add condition: e.g. **Kubernetes Container** > `restart_count` (rate) > threshold.
- Or use `monitoring/alert-policy.json` as reference; replace `${CLUSTER_NAME}` and set notification channel (email, Slack, etc.).

## 5. Observe node drain with PDB

- Scale API to 2+ replicas and apply PDB.
- Cordon and drain a node: `kubectl drain NODE_NAME --ignore-daemonsets --delete-emptydir`.
- Watch pods: `kubectl get pods -w`; the PDB keeps at least 1 API pod available while the scheduler reschedules the other.
