# Phase 5: Security and identity

Harden GKE with Workload Identity, RBAC, and optional private cluster.

## 1. Workload Identity

Pods assume a GCP identity (no node service account keys). Use for calling GCP APIs (Cloud Storage, Secret Manager, etc.).

### Enable and bind

1. Enable Workload Identity on the cluster and create GCP + K8s service accounts and binding:

```bash
./phase-5-security/scripts/setup-workload-identity.sh PROJECT_ID CLUSTER_NAME ZONE gke-learning api-workload-identity gke-api-sa
```

2. Annotate the Kubernetes ServiceAccount with the GCP SA email (edit `k8s/workload-identity/k8s-serviceaccount.yaml` or apply and patch):

```bash
kubectl annotate serviceaccount api-workload-identity -n gke-learning \
  iam.gke.io/gcp-service-account=GCP_SA_NAME@PROJECT_ID.iam.gserviceaccount.com
```

3. In your API Deployment (e.g. Phase 2), set `serviceAccountName: api-workload-identity` and run in namespace `gke-learning`. Grant the GCP SA minimal IAM (e.g. `roles/secretmanager.secretAccessor` for Secret Manager).

## 2. RBAC: restrict who can deploy

- Create namespace and Role/RoleBinding:

```bash
kubectl apply -f phase-5-security/k8s/workload-identity/namespace.yaml
kubectl apply -f phase-5-security/k8s/rbac/role-developer.yaml
```

- Edit `k8s/rbac/rolebinding-developer.yaml`: set `subjects[].name` to your user (e.g. `user:you@example.com`) or group (`group:developers@example.com`). Then:

```bash
kubectl apply -f phase-5-security/k8s/rbac/rolebinding-developer.yaml
```

- GKE uses Google identity for authentication; ensure the cluster has proper IAM (e.g. `roles/container.developer`) for those users, and RBAC limits them to the `gke-learning` namespace.

## 3. Private cluster

- Nodes have no public IPs; control plane can be public or private.

```bash
./phase-5-security/scripts/create-private-cluster.sh PROJECT_ID CLUSTER_NAME ZONE
```

- Access: run `kubectl` from a VM in the same VPC (e.g. bastion), or use IAP tunnel to a bastion. For fully private control plane, configure `--enable-private-endpoint` and use a VM or VPN that can reach the master CIDR.
