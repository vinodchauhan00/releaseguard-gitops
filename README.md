# ReleaseGuard GitOps

This repository contains the Helm chart and Argo CD application for the
ReleaseGuard Flask service. The application source and its deployment
configuration intentionally live in separate Git repositories.

The chart defaults to the image published at
`ghcr.io/vinodchauhan00/releaseguard-app`. See `helm/releaseguard/values.yaml`
to change the image or resources.

## Local cluster and Terraform

The project uses the separate, one-node Kind cluster named `releaseguard`.
Its context is `kind-releaseguard`; the pre-existing `lab` cluster is not used.
The Kind config is in `kind/releaseguard-cluster.yaml`.

Terraform has a real local job: it creates the `releaseguard` namespace and
limits its total pods, CPU, and memory. It does not create AWS resources.

From this directory, run Terraform in `terraform/`:

```powershell
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

The default Terraform context is deliberately fixed to `kind-releaseguard`.
The generated state file is local and ignored by Git; keep
`.terraform.lock.hcl` in version control.

## Helm and Argo CD

Check the chart before deploying it:

```powershell
helm lint helm/releaseguard
```

Install Argo CD v3.6.7 into the dedicated cluster's `argocd` namespace. The
versioned bootstrap manifest is from the official upstream repository:

`https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/install.yaml`

```powershell
kubectl create namespace argocd --context kind-releaseguard
kubectl apply --server-side --context kind-releaseguard --namespace argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/install.yaml
```

Server-side apply avoids the annotation-size problem that can happen with
Argo CD's large CRD files. After the Argo CD pods are Ready, open its local
web page with:

```powershell
kubectl --context kind-releaseguard port-forward --namespace argocd service/argocd-server 8080:443
```

Open `https://localhost:8080` in your browser. The port-forward command stays
running while you use the page; press `Ctrl+C` in that terminal when finished.

After this GitOps repository has its chart on the `main` branch and the image
is public in GHCR, apply the application definition:

```powershell
kubectl apply --context kind-releaseguard -f argocd/application.yaml
```

Argo CD then watches this repository and synchronizes the Helm chart into the
`releaseguard` namespace. The app repository's GitHub Actions workflow updates
the image tag after a successful scan and publish.

## Prometheus and Grafana

The chart's optional `ServiceMonitor` is disabled by default. Enable it only
after installing Prometheus Operator (for example, with the
`kube-prometheus-stack` chart) and set the matching `release` label. The app's
`/metrics` endpoint exports `releaseguard_http_requests_total`.

See the app repository README for official Prometheus and Grafana guides and
the dashboard query. This project is local learning infrastructure, not a
production cluster.
