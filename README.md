# gcp-3tier-external-production

Production Terraform configuration for a globally accessible, highly available 3-tier web application on Google Cloud Platform.

## What's included

- **Tier 1 (Web):** Global HTTPS Load Balancer, Cloud CDN, Cloud Armor, managed SSL
- **Tier 2 (App):** GKE Autopilot with HPA, private nodes, Workload Identity
- **Tier 3 (Data):** Cloud SQL PostgreSQL (regional HA), Memorystore Redis (standard HA), Secret Manager

See [terraform/README.md](terraform/README.md) for full documentation, deployment steps, and the architecture diagram.

![Architecture Diagram](docs/architecture-diagram.png)
