# Installation Guide for Saturn Frontend Components

The frontend contains user-facing applications such as OpenWebUI.

## Prerequisites

### K8S

- Namespace
    - saturn-frontend
        ```bash
        kubectl create namespace saturn-frontend
        ```

- Secrets
    - Each application may own one or more secrets
        
- User permission
    - Try to use a single user to own all frontend components
    ```bash
    mkdir -p /opt/saturn-frontend/
    cd /opt/saturn-frontend/
    mkdir openwebui
    sudo groupadd -g 5001 saturn-frontend
    sudo useradd -u 964 -g saturn-frontend saturn-frontend-user
    sudo chown -R saturn-frontend-user:saturn-frontend saturn-frontend
    ```

## OpenWebUI Service
OpenWebUI is considered a frontend application here.

### OpenWebUI

To install OpenWebUI, follow these steps:

Generate a secret key first (do once only):
```bash
kubectl create secret generic openwebui-secret \
  --from-literal=OPENWEBUI_SECRET="$(openssl rand -hex 32)" \
  -n saturn-frontend
```

Apply the YAML file:
```bash
kubectl apply -f frontend/ai/llm/openwebui/openwebui.yaml
```

## Database Service
### Adminer

To install Adminer, follow these steps:

Apply the YAML file:
```bash
kubectl apply -f frontend/database/adminer/adminer.yaml
```

## Monitoring Service
### Grafana

Generate a secret key first (do once only):
```bash
kubectl create secret generic postgres-grafana-user-pass \
--namespace saturn-frontend \
--from-literal=username='<username>' \
--from-literal=password='<password>'
```

To install Grafana, follow these steps:

```bash
kubectl apply -f frontend/monitoring/grafana/grafana.yaml
```