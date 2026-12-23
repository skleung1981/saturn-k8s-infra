# Saturn K8S Infrastructure 

**This repo originally lives in my local CI/CD environment (Forgejo); the one you're viewing is a mirror on GitHub.**

It documents how I built a local CI/CD environment and applications on my new PC, 'saturn'. It covers four major areas:

- CI/CD
  - Naturally, this is the first thing to set up: a CI/CD environment in which I can build applications.
  - Please see README.md in the cicd folder for more details.
- Backend
  - Both shared backend services (such as RabbitMQ) and individual applications are located here.
  - Please see README.md in the backend folder for more details.
- Frontend
  - This is where I build my frontend applications. They are typically built as Docker images and deployed to K8S.
  - Please see README.md in the frontend folder for more details.
- DevOps/GitOps
  - Argo CD is used for the whole GitOps process.


![](./images/saturn-architecture.png)

### CI (folder: cicd)
The following are currently installed:
- Forgejo 
- Jenkins
- Nexus
- Dependency Track (API)
- Postgres (For Forgejo and Dependency Track)

### CD (folder: gitops, namespace: saturn-gitops)
This is used to manage the applications in saturn-backend and saturn-frontend. Applications in saturn-cicd are excluded.
- Argo CD

### Backend (folder: backend, namespace: saturn-backend)
- AI
  - LLM
    - Ollama
  - RAG
    - SearXNG
- Event
  - Kafka
- Message
  - RabbitMQ
- Monitoring
  - Prometheus
  - Node Exporter
  - Kube State Metrics
- Persistent Storage
  - Postgres (PGVector)
  - Mongo
  - Valkey
- Applications 
  - UK Weather Services

### Frontend (folder: frontend, namespace: saturn-frontend)
- AI
  - LLM
    - OpenWebUI
- Monitoring
  - Grafana
- Database
  - Adminer (a web portal for database management)