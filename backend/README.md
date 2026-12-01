# Installation Guide for Saturn Backend Components

The backend is about the shared services such as RabbitMQ, Valkey, Mongo, Postgres and other applications

## Pre-requisite

### K8S

- Namespace
    - saturn-backend
        ```
        kubectl create namespace saturn-backend
        ```

- Secrets
    - For saturn nexus, a secret is required if image is pull from saturn nexus
    ```
    kubectl create secret docker-registry nexus-registry-cred -n saturn-backend \
    --docker-server=saturn:30088 \
    --docker-username=<user> --docker-password=<password>
    ```
    - Each application may own one or more than one secret

- User permission
    - Try to use single user (saturn-backend-user) to own all backend components
    ```
    mkdir -p /opt/saturn-backend/
    cd /opt/saturn-backend/
    mkdir kafka mongo ollama postgres rabbitmq searxng valkey   
    sudo groupadd -g 5002 saturn-backend
    sudo useradd -u 965 -g saturn-backend saturn-backend-user
    sudo chown -R saturn-backend-user:saturn-backend saturn-backend
    ```
  
## Notice
Besides deploy it manually with below steps, all components are managed by Argo CD. Please also read the REAMDE.md under gitops folder

## Persistence Storages

### SQL - Postgres (PGVector)
It is the main RMDBS in most application, and also it support Vector Database.

Create a secret and apply the postgres yaml file (Do once only)
```
kubectl create secret generic postgres-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/postgres/postgres.yaml
```

### No-SQL - Mongo

Create a secret and apply the mongo yaml file (Do once only)
```
kubectl create secret generic mongo-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/mongo/mongo.yaml
```

### Memory Based - Valkey

Create a secret and apply the valkey yaml file (Do once only)
```
kubectl create secret generic valkey-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/persistence/valkey/valkey.yaml
```

## Message Services

### RabbitMQ

Create a secret and apply the rabbitmq yaml file (Do once only)
```
kubectl create secret generic rabbitmq-user-pass \
--namespace saturn-backend \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f backend/message/rabbitmq/rabbitmq.yaml
```

## Event Services

### Kafka

```
kubectl apply -f backend/event/kafka/kafka.yaml
```

## LLM Services

### Ollama

To install Ollama

```
kubectl apply -f backend/ai/llm/ollama/ollama.yaml
```

After the pod is running, run the following command to load model (e.g. gpt-oss:20b)

```
kubectl -n saturn-backend exec -it deploy/ollama -- ollama pull gpt-oss:20b
```

## Search Services
### Searxng

It is required when access internet by OpenWebUI is required.

To install Searxng, please do the following steps

Generate a secret key first (Do once only)
```
kubectl create secret generic searxng-secret \
  --from-literal=SEARXNG_SECRET="$(openssl rand -hex 32)" \
  -n saturn-backend
```

Apply the YAML file
```
kubectl apply -f backend/ai/rag/searxng/searxng.yaml
```

## Monitoring Services

### Node exporter
It provides the host level information (e.g. CPU, RAM usage)
```
kubectl apply -f backend/monitoring/node-exporter/node-exporter.yaml
```

### kube-state-metrics
It provides the K8s information such as pods, services.
** Please note that Cluster Service Account is created. **
```
kubectl apply -f backend/monitoring/kube-state-metrics/kube-state-metrics.yaml
```

### Prometheus

```
kubectl apply -f backend/monitoring/prometheus/prometheus.yaml
```

## Individual Applications
### UK Weather Services

```
kubectl apply -f backend/apps/uk-weather-services/uk-weather-services.yaml
```