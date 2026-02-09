# Azure RAG Infrastructure - Terraform

Production-ready Terraform infrastructure for deploying a Retrieval Augmented Generation (RAG) application on Azure.

## 🎯 Project Overview

This project demonstrates enterprise-grade Infrastructure as Code (IaC) for an AI-powered document processing platform using:
- **Azure OpenAI** for GPT-4 and embeddings
- **Azure AI Search** for vector search capabilities
- **Azure Data Lake** with medallion architecture (bronze/silver/gold)
- **Azure Kubernetes Service (AKS)** for container orchestration
- **Databricks** for data processing pipelines
- **PostgreSQL** for metadata storage
- **Redis** for caching

## 🏗️ Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Data Lake     │    │   Azure OpenAI   │    │  AI Search      │
│  (Bronze/Silver │◄──►│   (GPT-4 +       │◄──►│  (Vector Index) │
│   /Gold Tiers)  │    │   Embeddings)     │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│      AKS        │    │   PostgreSQL     │    │   Databricks    │
│ (App Hosting)   │    │   (Metadata)     │    │   (ETL/ML)      │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 📁 Project Structure

```
.
├── terraform/
│   ├── modules/
│   │   ├── network/          # VNet, subnets, NSGs
│   │   ├── storage/          # Data Lake Gen2
│   │   ├── openai/           # Azure OpenAI service
│   │   ├── ai_search/        # AI Search service
│   │   ├── postgres/         # PostgreSQL database
│   │   ├── redis/            # Redis cache
│   │   ├── aks/              # Kubernetes cluster
│   │   └── databricks/       # Databricks workspace
│   └── environments/
│       ├── dev/              # Development environment
│       └── prod/             # Production environment
├── docs/
│   ├── architecture.md       # Detailed architecture
│   └── deployment.md         # Deployment guide
└── README.md
```

## 🚀 Key Features

### Security
- ✅ Private endpoints for all services
- ✅ VNet integration and network isolation
- ✅ Azure Key Vault for secrets management
- ✅ Managed identities for service authentication
- ✅ Network Security Groups (NSGs) with proper rules

### Cost Optimization
- ✅ Environment-specific SKUs (Basic for dev, Standard/Premium for prod)
- ✅ Auto-scaling for AKS workloads
- ✅ Data lifecycle policies (Hot → Cool → Archive)
- ✅ Spot VMs for Databricks clusters
- ✅ Resource tagging for cost allocation

### High Availability
- ✅ Multi-zone deployment support
- ✅ Geo-redundant storage options
- ✅ AKS with system and user node pools
- ✅ PostgreSQL with backup retention

## 📋 Prerequisites

- Azure CLI (v2.50+)
- Terraform (v1.5+)
- Azure subscription with appropriate permissions
- Git

## 🛠️ Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com/Ongza-Dev/azure-rag-infrastructure.git
cd azure-rag-infrastructure
```

### 2. Configure Variables
```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Deploy Infrastructure
```bash
terraform init
terraform plan
terraform apply
```

### 4. Verify Deployment
```bash
terraform output
```

## 💰 Estimated Costs

**Development Environment (~$300-400/month):**
- Networking: $0
- Storage (LRS): ~$20
- OpenAI (Pay-as-you-go): ~$5-50
- AI Search (Basic): ~$75
- PostgreSQL (Burstable): ~$15
- Redis (Basic): ~$15
- AKS (2 nodes): ~$150
- Databricks (Standard): ~$50-100

**Production Environment (~$1000-1500/month):**
- Higher SKUs and redundancy
- More compute resources
- Geo-redundant storage

## 🔧 Module Documentation

Each module is self-contained and reusable:

- **[network](terraform/modules/network/)** - Creates VNet with 6 subnets for service isolation
- **[storage](terraform/modules/storage/)** - Data Lake Gen2 with medallion architecture
- **[openai](terraform/modules/openai/)** - Azure OpenAI with GPT-4 and embedding models
- **[ai_search](terraform/modules/ai_search/)** - AI Search service for vector search
- **[postgres](terraform/modules/postgres/)** - PostgreSQL Flexible Server
- **[redis](terraform/modules/redis/)** - Redis Cache for session/query caching
- **[aks](terraform/modules/aks/)** - Kubernetes cluster with monitoring
- **[databricks](terraform/modules/databricks/)** - Databricks workspace for data processing

## 📚 Documentation

- [Architecture Details](docs/architecture.md)
- [Deployment Guide](docs/deployment.md)
- [Cost Optimization](docs/cost-optimization.md)
- [Security Best Practices](docs/security.md)

## 🤝 Contributing

This is a portfolio/demo project. Feel free to fork and adapt for your needs.

## ⚠️ Disclaimer

This is a simplified portfolio version demonstrating infrastructure patterns and best practices. It's designed for learning and showcasing DevOps/IaC skills.

## 📝 License

MIT License - See LICENSE file for details

## 👤 Author

**Ongza-Dev**
- GitHub: [@Ongza-Dev](https://github.com/Ongza-Dev)
- Portfolio project demonstrating Azure infrastructure automation

---

**Tech Stack:** Terraform | Azure | Kubernetes | OpenAI | Databricks | PostgreSQL | Redis
