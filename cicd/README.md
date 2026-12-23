# Local Linux Server (Saturn) running K8S for CI/CD

For reference only: how I built my local development CI/CD on my PC (saturn) using K8S.

## Installation

### Self-signed Certificate 

A self-signed certificate is required in several places. The steps below create a CA cert and a server cert (signed by the CA cert).
Please use the commands in [tls/README.md](../tls/README.md).

The files are required for the following:
- Import it to the local host (Fedora)
```bash
sudo cp saturn-local-ca.cert.pem /etc/pki/ca-trust/source/anchors/saturn-local-ca.crt
sudo update-ca-trust
```
 
- K8S (Ingress)
    - Please follow the steps 'Import the Self-signed cert to K8S'

### K8S setup

As this is a local K8S, there is no cluster IP; the host IP is used as the node IP.
To let pods access the host IP, add the hosts part in [coredns](coredns-configmap.yaml).

```bash
kubectl -n kube-system edit configmap coredns
```

```bash
.:53 {
  hosts {
     192.168.0.133 saturn
     fallthrough
  }
  # ... existing config
}
```

#### Requirements
- No swap
- No SELinux (disabled)

#### Create a namespace for Saturn CI/CD

A namespace is recommended so that components are grouped by namespace.

```bash
kubectl create namespace saturn-cicd
```

#### Import the Self-signed cert to K8S 

Create a secret for the self-signed cert (do once only).
```bash
cd tls
kubectl create secret tls saturn-ingress-tls \
  --cert=saturn-local-server.cert.pem --key=saturn-local-server.key.pem -n saturn-cicd \
  --dry-run=client -o yaml | kubectl apply -f -
```

#### Install and Update the ingress nginx controller

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

helm upgrade --install my-ingress ingress-nginx/ingress-nginx -n ingress-nginx --create-namespace
```

Set the self-signed cert and update the IP address to the host IP address (e.g. 192.168.0.133).
1. Get the CHART version (e.g. 4.14.2)
2. Set the self-signed cert. If it is not in the same namespace, include the namespace (e.g. saturn-cicd/saturn-ingress-tls)
```bash
kubectl get pods -n ingress-nginx
helm list -n ingress-nginx

helm upgrade my-ingress ingress-nginx/ingress-nginx -n ingress-nginx \
  --version <ingress-chart-version> \
  --reuse-values \
  --set controller.publishService.enabled=false \
  --set controller.extraArgs.publish-status-address=<Host IP address> \
  --set controller.extraArgs.default-ssl-certificate=<Self Signed Cert with namespace>
```

### Postgres
It is used to store data for local CI/CD services such as Forgejo and Dependency Track.

#### Local user/group (Optional)
Make sure the correct permissions are applied.
- Username (UID): cicd-postgres (967)
- Group (GID): cicd (5000)

#### Storage
- Path: /opt/saturn-cicd/postgres
- Size (GB): 30

#### Steps

Create a secret in K8S and apply the postgres YAML file (do once only).
```bash
kubectl create secret generic postgres-user-pass \
--namespace saturn-cicd \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f cicd/postgres.yaml
```

### Forgejo
It is used to store all source code privately, an internal postgres database under saturn-cicd is used.  

#### Local user/group (Optional)
Make sure the correct permissions are applied.
- Username (UID): cicd-forgejo (969)
- Group (GID): cicd (5000)

#### Storage
- Path: /opt/saturn-cicd/forgejo
- Size (GB): 20

#### Steps
Create the database first, then apply the Forgejo YAML file (do once only). Forgejo creates its tables automatically, but not the database itself.
```bash
kubectl exec -n saturn-cicd deploy/postgres -- \
  psql -U <Your username> -d postgres -c 'CREATE DATABASE forgejo;'

kubectl apply -f cicd/forgejo.yaml
```

### Nexus
Nexus Repository (`sonatype/nexus3`) is the local artifact repository. It stores build outputs and caches dependencies for Jenkins and the K8S applications, such as Docker images, Maven artifacts and PyPI packages.

It exposes two ports, both through the ingress:
- 8081: Web UI and Maven/PyPI repositories at `https://saturn:30088/cicd/nexus/`. The `/cicd/nexus/` path is set by `NEXUS_CONTEXT`.
- 8082: Docker registry, routed from `/v2` so that Docker clients can use `saturn:30088` directly as the registry host.

#### Local user/group
- Username (UID): cicd-nexus (200)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd/nexus
- Size (GB): 400

#### Steps

Apply the nexus YAML file:
```bash
kubectl apply -f cicd/nexus.yaml
```

Wait until the pod is ready. The first start takes a few minutes, and the readiness probe only starts checking after 60 seconds:
```bash
kubectl get pod -n saturn-cicd -l app=nexus -w
```

Get the initial admin password. It is generated on first start, and Nexus deletes the file after the setup wizard is completed:
```bash
kubectl exec -n saturn-cicd deploy/nexus -- cat /nexus-data/admin.password
```

Log in at https://saturn:30088/cicd/nexus/ as `admin` with that password, then complete the setup wizard and change the password.

In the Nexus portal:
- Disable public (anonymous) access
- Add the cert using the existing local self-signed certificate
- Create the repos you need, such as docker, maven and pypi. For the Docker (hosted) repo, set its HTTP connector port to **8082** so that it matches the service and the `/v2` ingress route.

On each Docker client (e.g. the host), update `/etc/docker/daemon.json` to add `saturn:30088` to `insecure-registries`, then restart Docker and log in:
```bash
sudo systemctl restart docker
docker login saturn:30088
```

### Jenkins
Jenkins is used to build Java and Python projects.

#### Local user/group
- Username (UID): cicd-jenkins (970)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd-sec/jenkins
- Size (GB): 150

#### Steps

Apply the jenkins YAML file:
```bash
kubectl apply -f cicd/jenkins.yaml
```

#### Installed Tools
- Create secret file
- Additional Plugins
    - Configure Manager
- Maven (3.9.16)
    - Setting file for repo
    - Set to install automatically
- Docker (29.7.2)
    - Set to install automatically

### Dependency-Track (API)
Dependency-Track analyses the Software Bill of Materials (SBOM) of each project to find vulnerable or outdated components and licence risks.

Only the API server (`dependencytrack/apiserver`) runs in K8S. It:
- Stores its data in the shared Postgres (database `dependency_track`), using the `postgres-user-pass` secret
- Keeps its local data (e.g. the vulnerability mirror) under `/data`, which is mounted from the host storage below
- Is exposed through the ingress at `https://saturn:30088/cicd/dependency-track-api`

The web UI (`dependencytrack/frontend`) runs separately with Docker Compose and points at the API URL above.

#### Local user/group
- Username (UID): cicd-dependency-track (966)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd-sec/dependency-track
- Size (GB): 20

#### Steps

Create the database in Postgres (do once only). The API server expects it to exist already:
```bash
kubectl exec -it -n saturn-cicd deploy/postgres -- \
  psql -U <Your username> -d postgres -c 'CREATE DATABASE dependency_track;'
```

Apply the dependency-track YAML file:
```bash
kubectl apply -f cicd/dependency-track.yaml
```

Check that the API server is up. The first start can take several minutes while it initialises the database and downloads vulnerability data:
```bash
kubectl logs -f -n saturn-cicd deploy/dependency-track-api
curl -k https://saturn:30088/cicd/dependency-track-api/api/version
```

Start the web UI with Docker Compose. It is served at http://localhost:8080:
```bash
docker compose -f cicd/docker-compose-dependency-track-ui.yaml up -d
```