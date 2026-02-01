# Phase 6: Advanced patterns

Multi-region, cost control (Spot), and canary deployment options.

## Option A: Multi-region (two clusters + global LB)

- Create two GKE clusters in two regions; deploy the same app to both.
- Use global HTTP(S) load balancer or GKE Multi-Cluster Ingress to route traffic.
- See [multi-region/README.md](multi-region/README.md).

## Option B: Spot node pool (cost-optimized batch)

- Add a Spot (preemptible) node pool to a Standard cluster; schedule batch or non-critical workloads there.

```bash
./phase-6-advanced/scripts/add-spot-node-pool.sh PROJECT_ID CLUSTER_NAME ZONE spot-pool
kubectl apply -f phase-6-advanced/k8s/spot-batch-deployment.yaml
```

- Workloads need the toleration `cloud.google.com/gke-preemptible=true:NoSchedule` to run on Spot nodes.

## Option C: Canary deployment

- **Simple (no mesh):** Two Deployments (stable + canary), one Service. Traffic split by replica count (e.g. 9 stable + 1 canary). See [canary/k8s-canary-simple.yaml](canary/k8s-canary-simple.yaml).
- **With Istio:** VirtualService with weight-based routing (e.g. 90% stable, 10% canary). See [canary/README.md](canary/README.md).
- **With GKE Gateway API:** Use HTTPRoute with weighted backends when the implementation supports it.
