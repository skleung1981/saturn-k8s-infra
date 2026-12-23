# Installation Guide for Saturn GitOps

## Installation
Argo CD is used for the DevOps workflow. Unlike the standard installation, a dedicated namespace `saturn-gitops` is used.

### Create Namespace (saturn-gitops)
```bash
kubectl create namespace saturn-gitops
```
### Install Argo CD
```bash
kubectl apply -n saturn-gitops --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

Retrieve the initial admin password:
```bash
kubectl -n saturn-gitops get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

Temporarily port-forward to access the UI:
```bash
kubectl port-forward -n saturn-gitops svc/argocd-server 9000:443
```

Access it via https://localhost:9000
Username: admin
Password: <obtained in the previous step>

**Correct the namespace**
Because the default namespace is not used, additional steps are required to ensure Argo CD can access the cluster.

```bash
for crb in argocd-application-controller argocd-applicationset-controller argocd-server; do
  kubectl patch clusterrolebinding $crb --type json \
    -p '[{"op":"replace","path":"/subjects/0/namespace","value":"saturn-gitops"}]'
done 
```

## Setup Repository

Add the Forgejo username and password to setup-repo.yaml and apply it. Make sure not to check in the file with a plain-text password.
```bash
kubectl apply -f gitops/setup-repo.yaml
```
 
## Setup Projects

Create projects for saturn-frontend and saturn-backend:
```bash
kubectl apply -f gitops/platforms/setup-projects.yaml
```

## Setup Applications

### Platform Applications

It is not necessary to apply these manually because Argo CD will do it for you when the repo changes.
```bash
kubectl apply -f gitops/root-platform.yaml
```
However, you can still apply them manually:

#### SearXNG
```bash
kubectl apply -f gitops/platforms/setup-backend-searxng.yaml
```

#### OpenWebUI

```bash
kubectl apply -f gitops/platforms/setup-frontend-openwebui.yaml
```

#### RabbitMQ

```bash
kubectl apply -f gitops/platforms/setup-backend-rabbitmq.yaml
```

#### Mongo

```bash
kubectl apply -f gitops/platforms/setup-backend-mongo.yaml
```

#### Valkey

```bash
kubectl apply -f gitops/platforms/setup-backend-valkey.yaml
```

#### Postgres

```bash
kubectl apply -f gitops/platforms/setup-backend-postgres.yaml
```

#### Ollama

```bash
kubectl apply -f gitops/platforms/setup-backend-ollama.yaml
```

#### Node Exporter

```bash
kubectl apply -f gitops/platforms/setup-backend-node-exporter.yaml
```

#### Kube State Metrics Exporter

```bash
kubectl apply -f gitops/platforms/setup-backend-kube-state-metrics.yaml
```

#### Kafka

```bash
kubectl apply -f gitops/platforms/setup-backend-kafka.yaml
```

#### Prometheus

```bash
kubectl apply -f gitops/platforms/setup-backend-prometheus.yaml
```

#### Grafana

```bash
kubectl apply -f gitops/platforms/setup-frontend-grafana.yaml 
```

#### Adminer

```bash
kubectl apply -f gitops/platforms/setup-frontend-adminer.yaml 
```

### Individual Applications

It is not necessary to apply these manually because Argo CD will do it for you when the repo changes.
```bash
kubectl apply -f gitops/root-apps.yaml
```
However, you can still apply them manually:

#### UK Weather Services
```bash
kubectl apply -f gitops/apps/setup-backend-app-uk-weather-services.yaml
```