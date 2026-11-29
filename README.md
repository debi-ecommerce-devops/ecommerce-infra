<div align="center">

# DEPI Graduation Project — Automated E-Commerce Deployment Platform

**Polyglot Microservices Architecture (.NET 10 + Vue 3) with End-to-End CI/CD, Kubernetes Auto-Scaling, Observability, Ansible Configuration Management, and AWS Terraform IaC**

![.NET 10](https://img.shields.io/badge/.NET-10.0-512BD4?logo=dotnet) ![Vue 3](https://img.shields.io/badge/Vue-3.5-4FC08D?logo=vuedotjs) ![Docker](https://img.shields.io/badge/Docker-Multi--Stage-2496ED?logo=docker) ![Kubernetes](https://img.shields.io/badge/Kubernetes-HPA%20%2B%20Ingress-326CE5?logo=kubernetes) ![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?logo=githubactions) ![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C?logo=prometheus) ![Grafana](https://img.shields.io/badge/Grafana-Dashboards-F46800?logo=grafana) ![Ansible](https://img.shields.io/badge/Ansible-Automation-EE0000?logo=ansible) ![Terraform](https://img.shields.io/badge/Terraform-AWS%20IaC-844FBA?logo=terraform) ![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?logo=nginx)

</div>

---

## Official DEPI Project 4 Deliverables Matrix

| # | Official Deliverable | Implementation in Workspace |
|---|---|---|
| **1** | **Dockerized e-commerce microservices** | Multi-stage `Dockerfile` + `.dockerignore` in `users-api/`, `products-api/`, `orders-api/`, `api-gateway/`, `ecommerce-frontend/` + `docker-compose.yml` |
| **2** | **CI/CD pipelines for updates** | GitHub Actions workflows (`.github/workflows/ci-cd.yml`) in every microservice repository + Infrastructure CI/CD workflow (`scripts/infra-ci-cd.yml`) |
| **3** | **Kubernetes deployment with auto-scaling** | Declarative Kustomize stack in `k8s/` including Deployments, Services, Secrets, ConfigMaps, PVCs, Ingress, and `k8s/04-hpa.yaml` (`HorizontalPodAutoscaler` v2) |
| **4** | **Ansible scripts for server/configuration setup** | Idempotent playbooks in `ansible/` (`site.yml`, hardening, Docker, K3s Kubernetes, Nginx, automated platform rollout) |
| **5** | **Prometheus dashboards for service monitoring** | `monitoring/` stack (`prometheus.yml`, `alert-rules.yml`, `blackbox.yml`, Grafana provisioned dashboard `ecommerce-overview.json`, `docker-compose.monitoring.yml`, `k8s/monitoring/`) |
| **6** | **Nginx reverse proxy for routing** | Edge `nginx/nginx.conf`, SPA `ecommerce-frontend/nginx.conf`, and `k8s/03-ingress.yaml` |
| **7** | **Terraform scripts for AWS EC2, RDS, S3, ELB** | Modular AWS IaC in `terraform/` (`vpc.tf`, `ec2.tf`, `rds.tf` for PostgreSQL & MySQL, `s3.tf`, `elb.tf`, `outputs.tf`) |
| **8** | **Automated rollback strategies** | Zero-downtime `RollingUpdate` (`maxUnavailable: 0`) + automatic `kubectl rollout undo` in GitHub Actions CD jobs and `scripts/deploy-with-rollback.{sh,ps1}` |
| **9** | **Git repository for code and scripts** | Multi-repo GitHub organization [`debi-ecommerce-devops`](https://github.com/debi-ecommerce-devops) |

---

## Quickstart Commands

### 1. Local Full-Stack Launch (Docker Compose + Monitoring)
```bash
# Start all microservices, databases, Redis, RabbitMQ, Nginx Reverse Proxy, Prometheus & Grafana
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up --build -d
```
- **Edge Nginx Reverse Proxy:** `http://localhost`
- **Vue 3 Storefront:** `http://localhost:5173`
- **Ocelot API Gateway:** `http://localhost:5000`
- **Grafana Live Dashboard:** `http://localhost:3000` (`admin` / `admin123`)
- **Prometheus Targets & Alerts:** `http://localhost:9090`
- **RabbitMQ Management UI:** `http://localhost:15672` (`guest` / `guest`)

### 2. Kubernetes Deployment with Auto-Scaling & Rollback
```bash
minikube start
minikube addons enable ingress
minikube addons enable metrics-server

# Apply Namespace, Secrets, ConfigMaps, Databases, Microservices, Ingress, HPA & Monitoring
kubectl apply -k k8s/

# Zero-downtime update with automated health-checked rollback
./scripts/deploy-with-rollback.sh all latest
```

### 3. AWS Infrastructure Provisioning (Terraform)
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

### 4. Automated Server Configuration (Ansible)
```bash
cd ansible
ansible-playbook -i inventory.ini site.yml
```
