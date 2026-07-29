# GCP 3-Tier Web Application — Production Terraform

Production-ready external Terraform configuration for a globally accessible, highly available 3-tier web application on Google Cloud Platform.

## Architecture

```mermaid
flowchart TB
    subgraph Internet["Global Users"]
        Users([Users Worldwide])
    end

    subgraph Edge["Tier 1 — Web / Edge"]
        DNS[Cloud DNS / External DNS]
        GLB[Global HTTPS Load Balancer<br/>Anycast IP]
        CDN[Cloud CDN]
        Armor[Cloud Armor WAF + Rate Limiting]
        SSL[Managed SSL Certificate]
    end

    subgraph App["Tier 2 — Application (us-central1)"]
        GKE[GKE Autopilot<br/>Private Cluster]
        HPA[Horizontal Pod Autoscaler<br/>2–20 replicas]
        Pods[Web App Pods<br/>Multi-zone spread]
        WI[Workload Identity]
    end

    subgraph Data["Tier 3 — Data"]
        SQL[(Cloud SQL PostgreSQL 15<br/>Regional HA)]
        Redis[(Memorystore Redis 7<br/>Standard HA)]
        SM[Secret Manager]
    end

    subgraph Network["Private VPC"]
        NAT[Cloud NAT]
        PSA[Private Service Access]
        FW[Firewall Rules]
    end

    Users --> DNS --> GLB
    GLB --> Armor
    GLB --> CDN
    GLB --> SSL
    CDN --> GKE
    Armor --> GKE
    GKE --> HPA --> Pods
    Pods --> WI
    WI --> SM
    Pods --> SQL
    Pods --> Redis
    GKE --> NAT
    SQL --> PSA
    Redis --> PSA
    FW --> GKE
```

![Architecture Diagram](../docs/architecture-diagram.png)

## Design Highlights

| Concern | Implementation |
|---------|----------------|
| **Global low latency** | Global external Application Load Balancer (anycast) + Cloud CDN at the edge |
| **High availability** | Multi-zone GKE pods, Cloud SQL regional HA, Redis Standard HA, zonal NEG backends |
| **Autoscaling** | GKE Autopilot (node scaling) + HPA (2–20 pods on CPU/memory) |
| **Security** | Private GKE nodes, no public DB/Redis IPs, Cloud Armor, TLS 1.2+, Workload Identity, Secret Manager |
| **Throughput** | CDN caching, connection draining, rate-based load balancing to NEG endpoints |

## Repository Layout

```
terraform/
├── main.tf                 # Root module wiring
├── variables.tf
├── outputs.tf
├── locals.tf
├── providers.tf
├── versions.tf
├── apis.tf                 # Required GCP API enablement
├── kubernetes.tf           # App deployment, HPA, NEG-backed Service
├── terraform.tfvars.example
└── modules/
    ├── networking/           # VPC, subnets, NAT, PSA, firewall
    ├── security/           # IAM, Cloud Armor
    ├── gke/                # GKE Autopilot private cluster
    ├── database/           # Cloud SQL PostgreSQL HA
    ├── cache/              # Memorystore Redis HA
    └── loadbalancer/       # Global HTTPS LB + CDN
k8s/manifests/              # Optional standalone Kubernetes manifests
docs/                       # Architecture diagram
```

## Prerequisites

- Terraform >= 1.5
- `gcloud` CLI authenticated with permissions to create GCP resources
- A GCP project with billing enabled
- A domain name (for managed SSL certificate provisioning)

## Quick Start

1. **Copy and edit variables**

   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars
   # Edit project_id, domain_name, region
   ```

2. **Initialize and plan**

   ```bash
   terraform init
   terraform plan
   ```

3. **Apply**

   ```bash
   terraform apply
   ```

   The first apply provisions networking, GKE, database, cache, deploys the app, waits for NEG creation, then attaches the global load balancer. If NEG annotations are not yet populated, run `terraform apply` a second time.

4. **Configure DNS**

   Point your domain's `A` record to the `global_load_balancer_ip` output. SSL certificate provisioning can take 15–60 minutes after DNS propagates.

5. **Access the cluster**

   ```bash
   gcloud container clusters get-credentials $(terraform output -raw gke_cluster_name) \
     --region $(terraform output -raw gke_cluster_location) \
     --project YOUR_PROJECT_ID
   ```

## Replacing the Sample App

The included deployment uses Google's `hello-app` sample image. Replace the container image in `kubernetes.tf` (or `k8s/manifests/webapp.yaml`) with your application image. Ensure your app:

- Listens on port `8080`
- Responds to HTTP `GET /` for health checks
- Reads database and Redis connection info from the `webapp-config` ConfigMap
- Fetches DB credentials from Secret Manager using Workload Identity

## State Management

Uncomment and configure the GCS backend in `versions.tf` for team use:

```hcl
backend "gcs" {
  bucket = "your-terraform-state-bucket"
  prefix = "production/3tier-webapp"
}
```

## Security Notes

- Application pods have no public IPs; ingress is only through the global load balancer.
- Cloud SQL and Redis are reachable only via private VPC networking.
- Database passwords are stored in Secret Manager, not in Terraform state plaintext after initial creation (still treat state as sensitive).
- Review Cloud Armor rules and tighten `allowed_source_ranges` if restricting access to known CIDRs.

## Cost Optimization

- GKE Autopilot bills per pod resource requests — right-size requests after load testing.
- Cloud CDN reduces origin traffic for cacheable static assets.
- Adjust `db_tier`, `redis_memory_gb`, and HPA `maxReplicas` to match actual load.

## Cleanup

```bash
terraform destroy
```

Cloud SQL has `deletion_protection = true`; disable it in `modules/database/main.tf` before destroying if needed.
