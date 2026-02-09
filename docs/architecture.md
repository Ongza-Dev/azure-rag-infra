# Architecture Documentation

## Overview

This infrastructure implements a production-ready RAG (Retrieval Augmented Generation) pipeline on Azure, designed for AI-powered document processing and semantic search applications.

## Design Principles

1. **Security First**: All services use private endpoints and VNet integration
2. **Cost Optimization**: Environment-specific SKUs and auto-scaling
3. **Modularity**: Reusable Terraform modules for each service
4. **Scalability**: Kubernetes and Databricks for elastic compute
5. **Data Quality**: Medallion architecture (Bronze → Silver → Gold)

## Network Architecture

### VNet Design
- **Address Space**: 10.0.0.0/16
- **Subnets**: 6 isolated subnets for service segregation

| Subnet | CIDR | Purpose |
|--------|------|---------|
| aks-system | 10.0.1.0/24 | AKS system node pool |
| aks-user | 10.0.2.0/23 | AKS user workloads |
| postgresql | 10.0.4.0/24 | Database VNet integration |
| databricks-public | 10.0.5.0/24 | Databricks control plane |
| databricks-private | 10.0.6.0/24 | Databricks data plane |
| private-endpoints | 10.0.7.0/24 | Private endpoints for PaaS services |

### Security Groups
- NSGs applied to each subnet
- Minimal required rules (deny by default)
- Service-specific delegations for PostgreSQL and Databricks

## Data Flow

```
1. Document Ingestion
   └─> Data Lake (Bronze) - Raw documents

2. Processing Pipeline
   └─> Databricks - Extract, clean, transform
   └─> Data Lake (Silver) - Cleaned data

3. Embedding Generation
   └─> Azure OpenAI - Generate embeddings
   └─> AI Search - Index vectors

4. Business Layer
   └─> Data Lake (Gold) - Aggregated data
   └─> PostgreSQL - Metadata

5. Application Layer
   └─> AKS - Frontend/Backend
   └─> Redis - Caching
   └─> OpenAI - Query processing
   └─> AI Search - Semantic search
```

## Service Integration

### Authentication
- **Managed Identities**: Service-to-service authentication
- **Key Vault**: Secrets management (future enhancement)
- **Azure AD**: User authentication

### Networking
- **Private Endpoints**: Storage, OpenAI, Redis
- **VNet Integration**: PostgreSQL, AKS, Databricks
- **Private DNS**: Automatic resolution for private endpoints

## High Availability

### Production Configuration
- **AKS**: 3 nodes per pool, multi-zone
- **PostgreSQL**: Geo-redundant backup
- **Storage**: GRS replication
- **OpenAI**: Global Standard deployment

### Disaster Recovery
- Automated backups for PostgreSQL (7-35 days)
- Geo-redundant storage for critical data
- Infrastructure as Code for rapid redeployment

## Monitoring & Observability

### Planned Integrations
- Azure Monitor for infrastructure metrics
- Log Analytics for AKS logs
- Application Insights for application telemetry
- Cost Management for budget tracking

## Scalability

### Horizontal Scaling
- **AKS**: Auto-scaling based on CPU/memory
- **Databricks**: Auto-scaling clusters
- **OpenAI**: Pay-per-token model

### Vertical Scaling
- Environment-specific SKUs
- Easy SKU upgrades via Terraform variables

## Cost Optimization

### Development Environment
- Basic/Burstable SKUs
- LRS storage replication
- Minimal node counts
- Auto-shutdown for Databricks

### Production Environment
- Standard/Premium SKUs
- GRS storage replication
- Multi-zone deployment
- Reserved capacity for predictable workloads

## Future Enhancements

1. **Key Vault Integration**: Centralized secrets management
2. **Application Gateway**: WAF and load balancing
3. **Azure Front Door**: Global load balancing
4. **Monitoring Stack**: Complete observability solution
5. **CI/CD Pipeline**: Automated deployments
6. **Backup Strategy**: Automated backup and restore
