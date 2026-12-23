# Outstanding Tasks: Repo Review Findings

## Overview
This repo holds plain K8S manifests for a single-node homelab (cicd, backend, frontend), with Argo CD (app-of-apps) managing backend and frontend.

Full rescan on 2026-12-23, after v3.3.8. Items fixed in v3.3.7 and v3.3.8, and later fixes, are removed (item numbers are kept stable, so gaps mean fixed or accepted): PVC pinning, README host-dir setup, the coredns dump, resource limits, OpenWebUI `Recreate`, Valkey log level, the Ingress annotation and comment cleanup, image pinning, Forgejo SMTP host, Dependency-Track CORS, the `gitops/README.md` paths and duplicate Argo install (#1), the Forgejo install steps (#2), the Grafana DB setup steps and `database.sql` cleanup (#3), the Valkey password on the command line (#11, now an ACL file with username support), the root README lists (#16), and the nits (#19).

What is in good shape: every image is pinned. Every hostPath PV/PVC pair is pinned with `volumeName` and `storageClassName: ""`. PVs use `Retain` with Argo `Prune=false`. Stateful apps use `Recreate`. The AppProject is scoped. Secrets stay out of git, and each namespace has its own UIDs/GIDs.

Findings are listed most important first. "Fix" is the suggested change.

## Medium: security (fine for a homelab, but worth knowing)

7. **ingress-nginx is retired upstream** (maintenance ended March 2026). Plan to move to Traefik or a Gateway API implementation. This is a follow-up project.
8. **Secrets are created by hand with `kubectl`**, so Argo can't rebuild the cluster from git. Consider Sealed Secrets or SOPS. This is a follow-up project.

## Low: robustness and consistency

9. **Probes are missing on most workloads.** Only Nexus and Jenkins have a readiness probe, and only Grafana has both readiness and liveness. Add readiness probes to the databases (`pg_isready`, `mongosh --eval 'db.adminCommand("ping")'`, `valkey-cli ping`), RabbitMQ and Kafka, and an HTTP `/health` probe to OpenWebUI. For Grafana, `/api/health` is a better probe path than `/robots.txt`.
10. **Some workloads have no memory limit or no resources at all.**
    - Ollama has only `nvidia.com/gpu: 1`, with no CPU/memory requests or limits. Loaded models live in host RAM too, so on one node this is the pod most likely to cause OOM kills elsewhere.
    - Prometheus and Grafana have requests but no memory limit.
    - `uk-weather-services` and `node-exporter` have no `resources` at all.
12. **Forgejo SSH isn't reachable from outside the cluster.** `forgejo-service` is ClusterIP only, and its 2222→22 port is named `agent` (copied from Jenkins). Forgejo still shows `ssh://…:2222` clone URLs, which won't work from the host.
    **Fix:** either expose it (a NodePort, or ingress-nginx TCP services) and rename the port to `ssh`, or set `FORGEJO__server__DISABLE_SSH: "true"` so the UI offers only HTTPS.

## Accepted risks (no action planned)
- Adminer is reachable through the ingress at `/frontend/adminer` with no extra access control, and it can reach every DB in the cluster.
- (#4) Forgejo webhooks can call any address (`FORGEJO__webhook__ALLOWED_HOST_LIST: "*"` in `cicd/forgejo.yaml`), so any repo admin can make Forgejo send requests to internal services (SSRF).
- (#5) Forgejo and Dependency-Track log in to the cicd Postgres as its superuser (shared `postgres-user-pass` secret). A compromise of either app gives full control of both databases.
- (#6) Jenkins mounts `/var/run/docker.sock` (`cicd/jenkins.yaml`), so any job can get root on the host. Only run trusted jobs.
- (#13) PV and PVC sizes don't match for Prometheus and Grafana (PV 8Gi, PVC 4Gi). Cosmetic only: the claim still binds the whole PV.
- (#14) No CI checks on the manifests. Argo auto-syncs `main` with prune enabled, so a mistake in a merged manifest (e.g. a deleted Service) goes live straight away. Review diffs before merging.
- (#15) Argo CD is installed from the floating `stable` URL (`gitops/README.md`), so a reinstall can pull a different version.
- (#17) The Argo root app in `gitops/root-platform.yaml` is named `root`, while the other is `root-apps`. Naming only.
- (#18) `cicd/` uses both `/opt` (postgres, forgejo) and `/mnt` (nexus, jenkins, dependency-track) for storage.

## Suggested order
No quick fixes are left. Bigger or design work: 7, 8, 9, 10, 12.

Files affected (representative):
- `cicd/forgejo.yaml` (12)
- `backend/ai/llm/ollama/ollama.yaml` (10)
- `backend/monitoring/prometheus/prometheus.yaml`, `frontend/monitoring/grafana/grafana.yaml` (10)
- `CHANGELOG.md`: new entry

## Verification
- `kubectl apply --dry-run=server -f <file>` for each changed manifest (or `kubeconform` offline)
- Follow the updated READMEs on a scratch namespace or VM to confirm every path and step works
- Check that the Argo CD apps are Synced/Healthy after merging
