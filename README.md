# terraform-multi-cloud-baseline

A production-ready Terraform project that deploys a three-tier web application architecture to both **AWS** and **Azure** using reusable modules. Demonstrates cloud-agnostic infrastructure design, high availability patterns, and security best practices.

---

## Architecture

Both cloud deployments implement the same logical three-tier architecture:

```
                        ┌─────────────────────────────────┐
          Internet ───► │  Tier 1 (Public Subnet)         │
                        │  Load Balancer (ALB / Azure LB) │
                        └────────────┬────────────────────┘
                                     │ HTTP only
                        ┌────────────▼────────────────────┐
                        │  Tier 2 (Private Subnet)        │
                        │  Auto Scaling (ASG / VMSS)      │
                        │  EC2 instances / Ubuntu VMs     │
                        └────────────┬────────────────────┘
                                     │ Port 3306 / 1433 only
                        ┌────────────▼────────────────────┐
                        │  Tier 3 (Private Subnet)        │
                        │  Database (RDS MySQL / Azure SQL)│
                        └─────────────────────────────────┘
```

### AWS Resources
- **VPC** with public/private subnets across 2 Availability Zones
- **Internet Gateway** + **NAT Gateway** for tiered internet access
- **Application Load Balancer** in public subnets
- **EC2 Auto Scaling Group** with rolling instance refresh
- **RDS MySQL** (Multi-AZ in production)
- **Security Groups** enforcing least-privilege network access

### Azure Resources
- **Virtual Network** with public/private subnets
- **Network Security Groups** at the subnet level
- **Azure Load Balancer** (Standard SKU)
- **VM Scale Set** (Ubuntu 22.04) with CPU-based autoscale
- **Azure SQL Database** with geo-redundant backups in production
- **VNet Service Endpoint** for private database connectivity

---

## Project Structure

```
terraform-multi-cloud-baseline/
├── aws/                          # AWS deployment
│   ├── modules/
│   │   ├── networking/           # VPC, subnets, IGW, NAT, security groups
│   │   └── compute/              # ALB, launch template, ASG, scaling policies
│   ├── main.tf                   # Root module — composes all modules + RDS
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars.example
│
├── azure/                        # Azure deployment
│   ├── modules/
│   │   ├── networking/           # VNet, subnets, NSGs
│   │   └── compute/              # Load Balancer, VMSS, autoscale
│   ├── main.tf                   # Root module — composes all modules + SQL
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars.example
│
├── docs/
│   └── adr/                      # Architecture Decision Records
│       ├── 001-multi-cloud-strategy.md
│       └── 002-networking-design.md
│
└── .github/
    └── workflows/
        └── terraform.yml         # CI: validate + plan on push/PR
```

---

## Quick Start

### Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- AWS CLI configured (`aws configure`) — for AWS deployment
- Azure CLI authenticated (`az login`) — for Azure deployment

### Deploy to AWS

```bash
cd aws
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

### Deploy to Azure

```bash
cd azure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

### Validate (no cloud credentials required)

```bash
cd aws && terraform init -backend=false && terraform validate
cd ../azure && terraform init -backend=false && terraform validate
```

---

## Security Design

| Control | AWS Implementation | Azure Implementation |
|---------|-------------------|----------------------|
| Network segmentation | Security Groups per tier | NSGs per subnet |
| No direct internet to app/db | Private subnets + NAT GW | Private subnet + NSG deny rule |
| Encrypted storage | RDS `storage_encrypted = true` | SQL TLS 1.2 minimum |
| IMDSv2 enforcement | `http_tokens = "required"` | N/A (Azure IMDS is secure by default) |
| Secrets handling | `sensitive = true` variables | `sensitive = true` variables |
| Production safeguards | `deletion_protection`, Multi-AZ | `geo_backup_enabled` |

**Note:** In a real production environment, database passwords should be stored in AWS Secrets Manager or Azure Key Vault and referenced at runtime, not passed as Terraform variables.

---

## Environment Differences

The same codebase supports `dev`, `staging`, and `prod` environments via a single variable. Key behavioral differences:

| Setting | dev | prod |
|---------|-----|------|
| AWS RDS Multi-AZ | false | true |
| AWS RDS deletion protection | false | true |
| AWS backup retention | 1 day | 7 days |
| Azure geo-redundant backups | false | true |

---

## CI/CD

GitHub Actions runs on every push and pull request:

1. `terraform fmt -check` — enforces consistent formatting
2. `terraform init -backend=false` — validates provider configuration
3. `terraform validate` — checks HCL syntax and module references
4. `terraform plan` — (push to main only) runs a real plan against cloud accounts using GitHub Secrets

See [.github/workflows/terraform.yml](.github/workflows/terraform.yml) for the full pipeline.

---

## Architecture Decision Records

Design decisions are documented as ADRs in [docs/adr/](docs/adr/):

- [ADR-001: Multi-Cloud Strategy](docs/adr/001-multi-cloud-strategy.md) — why separate dirs instead of shared abstraction
- [ADR-002: Network Segmentation](docs/adr/002-networking-design.md) — three-tier network design and security rationale

---

## Skills Demonstrated

- Infrastructure as Code with Terraform (modules, variables, outputs, locals)
- Multi-cloud architecture design (AWS and Azure)
- High availability: multi-AZ (AWS), zone-redundant scale sets (Azure)
- Network security: tiered subnets, least-privilege security groups/NSGs
- Auto-scaling: ASG with rolling refresh (AWS), VMSS with CPU-based autoscale (Azure)
- CI/CD: GitHub Actions with `terraform validate` and `terraform plan`
- Architectural documentation: Architecture Decision Records (ADRs)
- Security best practices: IMDSv2, encrypted storage, sensitive variable handling
