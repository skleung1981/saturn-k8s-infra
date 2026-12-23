
# CHANGE LOG

v3.3.9 - Documentation corrections and Valkey username support
- Valkey now uses an ACL file; clients must send both username and password
- Remove unnecessary schema grants from the Grafana database.sql
- Add Forgejo installation steps to cicd/README.md
- Correct the Grafana steps in frontend/README.md, gitops/README.md and the root README.md
- Remove the obsolete version from the Dependency Track compose file

v3.3.8 Correction of high/medium issues
- Image version for forgejo and valkey
- hardcoded ip address for smtp in forgejo.yaml
- Add the storageClassName in PV and PVC
- Change the value of cors-allow-origin in Dependency Track
- Add strategy (Recreate) for openwebui.yaml
- Remove some comments

v3.3.7 Correction of high risk issues 
- Add volume name and storage class in PV and PVC
- Correct backend/README.md and frontend/README.md
- Update and rename coredns.values.yaml to coredns.configmap.yaml 

v3.3.6 - Use full image name due to the K8S upgrade

v3.3.5 - Add resource control, correction of UK Weather Service and port 
- Add resource control for saturn-cicd/saturn-backend/saturn-frontend
- Correct UK Weather Service
- Port should be 8080 not 8000

v3.3.4 - Add K8s monitoring tool
- Backend Services
  - node-exporter
  - kube-state-metrics
  - prometheus
- Frontend Services
  - Grafana
- Revise all README.md files

v3.3.3 - Correct pgvector version
- pgvector (pg18 -> 0.8.7-pg18-trixie)

v3.3.2 - Monthly version upgrade
- Ollama (0.40.2 -> 0.40.18)
- OpenWebUI (0.12.3 -> 0.13.5)
- Add Adminer (A web portal for database management) and managed by gitops

v3.3.1 - Context Change
- UK weather service docker image changed

v3.3.0 - Add new applications
- Add apps folder for individual applications
- Add uk-weather-services as first application

v3.2.0 - Folder structure change, postgres upgrade, ci/cd components upgrade
- Change Backend Postgres Image to pgvector/pgvector:pg18 (Support Vector)
- Re-structure folder under gitops
  - Platform applications (e.g. postgres, rabbitmq, kafka, mongo) belongs to gitops/platforms
  - Project application belongs to gitops/apps
- CI/CD
  - Jenkins version from 2.580-jdk25 to 2.588-jdk25
  - Nexus version from 3.89.0 to 3.96.5

v3.1.0 - Install Apache Kafka for saturn-backend

v3.0.0 - Use Argo CD for saturn-frontend and saturn-backend

v2.0.0 - Frontend and Backend Applications for saturn-backend/saturn-frontend and DevOps
- Frontend
  - OpenWebUI
- Backend 
  - Persistence
    - Mongo
    - Postgres
    - Valkey
  - Message
    - RabbitMQ
  - AI
    - LLM 
      - Ollama
      - SearXNG
- GitOps
  - Setup steps for Argo CD

v1.0.0 - First full setup for saturn ci/cd locally
- Postgres
    - Major Persistence Storage
    - Store data for Forgejo and Dependency-Track
- Forgejo
    - Major Source Control System
- Jenkins
    - Major CI/CD workflow for Java and Python
    - Support Docker
- Nexus 
    - Support Java, Python and Docker
- Dependency Track (API)


