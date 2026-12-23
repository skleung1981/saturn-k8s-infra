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
    sudo groupadd -g 5001 saturn-frontend
    sudo useradd -u 964 -g saturn-frontend saturn-frontend-user
    sudo mkdir -p /opt/saturn-frontend/{openwebui,grafana} 
    sudo chown -R saturn-frontend-user:saturn-frontend /opt/saturn-frontend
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

Grafana stores its data in the **backend** Postgres (`saturn-backend`), so that Postgres must be running first.

To install Grafana, follow these steps:

1. Create the database and user (do once only). In Adminer (`https://saturn:30088/frontend/adminer`), log in with:
    - System: PostgreSQL
    - Server: `postgres-service.saturn-backend.svc.cluster.local`
    - Username / Password: the backend `postgres-user-pass` credentials

   Replace `<Enter your password>` in [database.sql](monitoring/grafana/database.sql) with a password for Grafana, then run it in Adminer's **SQL command** page. It works from any database.

2. Create the secret (do once only). The username must be `grafana` and the password must match the one used in `database.sql`:
    ```bash
    kubectl create secret generic postgres-grafana-user-pass \
    --namespace saturn-frontend \
    --from-literal=username='grafana' \
    --from-literal=password='<password used in database.sql>'
    ```

3. Apply the YAML file:
    ```bash
    kubectl apply -f frontend/monitoring/grafana/grafana.yaml
    ```
