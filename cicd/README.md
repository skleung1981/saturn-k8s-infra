# Local Linux Server (Saturn) running K8S for CI/CD

For reference only about how I build my local development CI/CD on my PC (saturn) using K8S

## Installation

### Self-signed Certificate 

A self-signed certificate is required in different area. What the below created is a CA cert and a server certs (signed by the CA cert).
Please use the commands in [tls/README.md](../tls/README.md)

The files are required to the following
- Import it to local host (Feodra)
```
sudo cp saturn-local-ca.cert.pem /etc/pki/ca-trust/source/anchors/saturn-local-ca.crt
sudo update-ca-trust
```
 
- K8S (Ingress)
    - Please follow the steps 'Import the Self-signed cert to K8S'

### K8S setup

As it is a local K8S, there is no cluster IP, the host ip is used as node ip. 
To let the pod access the host ip, update the [coredns](coredns.values.yaml)

```
kubectl -n kube-system edit configmap coredns
```

```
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
- No selinux (Disable)

#### Create a namespace for Saturn CI/CD

A namespace is recommended so all components are classified by different namespace. 

```
kubectl create namespace saturn-cicd
```

#### Import the Self-signed cert to K8S 

Create a secret fo the self-signed cert. (Do once only)
```
cd tls
kubectl create secret tls saturn-ingress-tls \
  --cert=saturn-local-server.cert.pem --key=saturn-local-server.key.pem -n saturn-cicd \
  --dry-run=client -o yaml | kubectl apply -f -
```

#### Install and Update the ingress nginx controller

```
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

helm upgrade --install my-ingress ingress-nginx/ingress-nginx -n ingress-nginx --create-namespace
```

Set the self-signed cert and update the ip address using host ip address(e.g. 192.168.0.133)
1. Get the CHART version (e.g. 4.14.2)
2. Set the self-signed cert. if it is not same namespace, include the namespace (e.g. saturn-cicd/saturn-ingress-tls)
```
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
It is used to store data for local ci/cd services such as Forgejo, Dependency Track and etc.

#### Local user/group (Optional)
Make sure a correct permission is applied.
- Username (UID): cicd-postgres (967)
- Group (GID): cicd (5000)

#### Storage
- Path: /opt/saturn-cicd/postgres
- Size (GB): 30

#### Steps

Create a secret in K8S and apply the postgres yaml file (Do once only)
```
kubectl create secret generic postgres-user-pass \
--namespace saturn-cicd \
--from-literal=username=<Your username> \
--from-literal=password='<Your Password>'

kubectl apply -f cicd/postgres.yaml
```

### Nexus
<To be filled>

#### Local user/group
- Username (UID): cicd-nexus (200)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd/nexus
- Size (GB): 400

#### Steps

Apply the postgres yaml file
```
kubectl apply -f cicd/nexus.yaml
```

In the nexus portal
- disable public access
- add cert using existing local self-signed certificate
- create the repo you need such as docker, maven and pypi
- update dasmon.json that located in /etc/docker. Add/Append saturn:30088 in the insecure-registries

### Jenkins
The jenkins support to build java and python projects

#### Local user/group
- Username (UID): cicd-jenkins (970)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd-sec/jenkins
- Size (GB): 150

#### Steps

Apply the jenkins yaml file
```
kubectl apply -f cicd/jenkins.yaml
```

#### Installed Tool
- Create secret file
- Additional Plugins
    - Configure Manager
- Maven (3.9.16)
    - Setting file for repo
    - Set Install automatically    
- Docker (29.7.2)
    - Set Install automatically

### Dependency-Track (API)
<To be filled>

#### Local user/group
- Username (UID): cicd-dependency-track (966)
- Group (GID): cicd (5000)

#### Storage
- Path: /mnt/saturn-cicd-sec/dependency-track
- Size (GB): 20

### Steps

Apply the dependency-track yaml fil
```
kubectl apply -f cicd/dependency-track.yaml
```