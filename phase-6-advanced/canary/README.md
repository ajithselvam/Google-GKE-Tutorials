# Canary deployment (Gateway API or Istio)

Implement a canary (e.g. 90% stable / 10% canary) with a single Service.

## Option 1: GKE Gateway API

1. Enable Gateway API add-on on the cluster:
   `gcloud container clusters update CLUSTER_NAME --gateway-api=standard --zone=ZONE`

2. Create HTTPRoute with two backends (stable and canary) and weight-based splitting, or use two Deployments (stable + canary) and a single Service with weighted backend policy (if supported by your Gateway implementation).

## Option 2: Istio VirtualService (if Istio is installed)

1. Deploy stable and canary Deployments with different version labels (e.g. `version: stable`, `version: canary`).
2. Create a single Service selecting both (or two Services and a VirtualService with two routes).
3. VirtualService example (Istio):

```yaml
apiVersion: networking.istio.io/v1beta1
kind: VirtualService
metadata:
  name: api
spec:
  hosts:
    - api
  http:
    - match:
        - headers:
            x-canary:
              exact: "true"
      route:
        - destination:
            host: api
            subset: canary
          weight: 100
    - route:
        - destination:
            host: api
            subset: stable
          weight: 90
        - destination:
            host: api
            subset: canary
          weight: 10
```

4. Create DestinationRule with subsets `stable` and `canary` (selecting by version label).

## Option 3: Native Kubernetes (no mesh)

Use two Deployments (api-stable, api-canary) and two Services (api-stable, api-canary). Put an Ingress or Gateway in front that routes a portion of traffic (e.g. by path `/canary` or header) to the canary Service. No built-in weight split; use a single Service with multiple backend Deployments only if your ingress supports weighted backends (e.g. GCE Ingress with backend weights via BackendConfig or similar).

For GKE, the simplest canary without Istio is: deploy canary with fewer replicas (e.g. 1) and stable with more (e.g. 9); the Service sends ~10% traffic to canary by pod count. Scale canary up to promote.
