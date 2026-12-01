# Installation Guide for Saturn Backend Components

The backend contains shared services such as RabbitMQ, Valkey, Mongo and Postgres, as well as other applications.

## Prerequisites

### K8S

- Namespace
    - saturn-backend
        ```bash
        kubectl create namespace saturn-backend
        ```

- Secrets
    - For Saturn Nexus, a secret is required if images are pulled from Saturn Nexus
    ```bash
    kubectl create secret docker-registry nexus-registry-cred -n saturn-backend \
    --docker-server=saturn:30088 \
    --docker-username=<user> --docker-password=<password>
    ```
    - Each application may own one or more secrets

- User permission
    - Try to use a single user (saturn-backend-user) to own all backend components
    ```bash
    mkdir -p /opt/saturn-backend/
    cd /opt/saturn-backend/
    mkdir kafka mongo ollama postgres rabbitmq searxng valkey   
    sudo groupadd -g 5002 saturn-backend
    sudo useradd -u 965 -g saturn-backend saturn-backend-user
    sudo chown -R saturn-backend-user:saturn-backend saturn-backend
    ```
  
## Notice
Besides being deployed manually with the steps below, all components are managed by Argo CD. Please also read the README.md in the gitops folder.

## Persistent Storage

### SQL - Postgres (PGVector)
It is the main RDBMS for most applications, and it also supports vector databases.

Create a secret and apply the postgres yaml file (Do once only)
```bash
kubectl create secret generic postgres-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/postgres/postgres.yaml
```

### No-SQL - Mongo

Create a secret and apply the mongo yaml file (Do once only)
```bash
kubectl create secret generic mongo-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/mongo/mongo.yaml
```

### Memory Based - Valkey

Create a secret and apply the valkey yaml file (Do once only)
```bash
kubectl create secret generic valkey-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/valkey/valkey.yaml
```

## Message Services

### RabbitMQ

Create a secret and apply the rabbitmq yaml file (Do once only)
```bash
kubectl create secret generic rabbitmq-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/message/rabbitmq/rabbitmq.yaml
```

## Event Services

### Kafka

```bash
kubectl apply -f backend/event/kafka/kafka.yaml
```

## LLM Services

### Ollama

To install Ollama:

```bash
kubectl apply -f backend/ai/llm/ollama/ollama.yaml
```

Once the pod is running, run the following command to load a model (e.g. gpt-oss:20b):

```bash
kubectl -n saturn-backend exec -it deploy/ollama -- ollama pull gpt-oss:20b
```

## Search Services
### SearXNG

It is required when OpenWebUI needs internet access.

To install SearXNG, follow these steps:

Generate a secret key first (Do once only)
```bash
kubectl create secret generic searxng-secret \
  --from-literal=SEARXNG_SECRET="$(openssl rand -hex 32)" \
  -n saturn-backend
```

Apply the YAML file:
```bash
kubectl apply -f backend/ai/rag/searxng/searxng.yaml
```

## Monitoring Services

### Node exporter
It provides host-level information (e.g. CPU and RAM usage).
```bash
kubectl apply -f backend/monitoring/node-exporter/node-exporter.yaml
```

### kube-state-metrics
It provides K8s information such as pods and services.
**Please note that a cluster-wide service account is created.**
```bash
kubectl apply -f backend/monitoring/kube-state-metrics/kube-state-metrics.yaml
```

### Prometheus

```bash
kubectl apply -f backend/monitoring/prometheus/prometheus.yaml
```

## Individual Applications
### UK Weather Services

```bash
kubectl apply -f backend/apps/uk-weather-services/uk-weather-services.yaml
```