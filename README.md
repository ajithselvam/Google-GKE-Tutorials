# GKE Pro Learning Path – Implementation

This repo implements the six phases of the [GKE Pro Learning Path](.cursor/plans/gke_pro_learning_path_aefbfe26.plan.md) with runnable projects.

**Command reference:** [GKE-COMMANDS.md](GKE-COMMANDS.md) lists all `gcloud` and `kubectl` commands used across the phases.

## Structure

| Phase | Folder | Contents |
|-------|--------|----------|
| 1 | [phase-1-hello-gke](phase-1-hello-gke/) | Hello GKE app, Dockerfile, Deployment + LoadBalancer Service, cluster/deploy/teardown steps |
| 2 | [phase-2-api-frontend](phase-2-api-frontend/) | Backend API + frontend, Ingress, ConfigMaps/Secrets, liveness/readiness probes |
| 3 | [phase-3-pipeline](phase-3-pipeline/) | Cloud Build pipeline: build images, push to Artifact Registry, deploy to GKE |
| 4 | [phase-4-autoscaling-observability](phase-4-autoscaling-observability/) | HPA, PDB, Cluster Autoscaler script, Monitoring dashboard/alert templates |
| 5 | [phase-5-security](phase-5-security/) | Workload Identity, RBAC (Role/RoleBinding), private cluster script |
| 6 | [phase-6-advanced](phase-6-advanced/) | Spot node pool, canary (simple + Istio/Gateway), multi-region notes |

## Prerequisites

- **Google Cloud:** Active GCP project, `gcloud` CLI installed and configured.
- **Kubernetes:** Basic familiarity with Pods, Deployments, Services; `kubectl` installed.
- **Containers:** Docker (or use Cloud Build for builds).

## Quick start

1. **Phase 1 – First cluster and app**
   - Follow [phase-1-hello-gke/README.md](phase-1-hello-gke/README.md): create a Standard GKE cluster, build/push image, deploy, then tear down.

2. **Phase 2 – API + frontend**
   - Use the same (or a new) cluster; build API and frontend images, apply [phase-2-api-frontend/k8s](phase-2-api-frontend/k8s/) and get Ingress IP.

3. **Phase 3 – CI/CD**
   - Run [phase-3-pipeline/scripts/deploy.sh](phase-3-pipeline/scripts/deploy.sh) or set up a Cloud Build trigger; see [phase-3-pipeline/README.md](phase-3-pipeline/README.md).

4. **Phases 4–6**
   - Apply HPA/PDB and monitoring (Phase 4), set up Workload Identity and RBAC (Phase 5), then try Spot pool, canary, or multi-region (Phase 6) as needed.

Use a **dev project** and **billing alerts**; delete clusters when not practicing to avoid cost.
