# Deployment Guide

## Prerequisites

### Required Tools
```bash
# Azure CLI
az --version  # Should be 2.50+
az login

# Terraform
terraform --version  # Should be 1.5+

# kubectl (for AKS management)
kubectl version --client
```

### Azure Permissions
You need the following permissions in your Azure subscription:
- Contributor role (or specific resource permissions)
- Ability to create service principals
- Network Administrator (for VNet operations)

## Step-by-Step Deployment

### 1. Clone Repository
```bash
git clone https://github.com/Ongza-Dev/azure-rag-infrastructure.git
cd azure-rag-infrastructure
```

### 2. Configure Variables
```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
```hcl
project_name = "myrag"
environment  = "dev"
location     = "East US"
location_short = "eus"

postgresql_admin_username = "pgadmin"
postgresql_admin_password = "YourSecurePassword123!"

kubernetes_version = "1.28"
```

### 3. Initialize Terraform
```bash
terraform init
```

This will:
- Download required providers (azurerm, random)
- Initialize backend (local by default)
- Prepare modules

### 4. Plan Deployment
```bash
terraform plan -out=tfplan
```

Review the plan carefully:
- Check resource names
- Verify SKUs and configurations
- Estimate costs

### 5. Deploy Infrastructure
```bash
terraform apply tfplan
```

Deployment takes approximately 15-20 minutes.

### 6. Verify Deployment
```bash
# View all outputs
terraform output

# View specific output
terraform output openai_endpoint

# View sensitive outputs
terraform output -json | jq '.openai_key.value'
```

## Post-Deployment Configuration

### Configure kubectl for AKS
```bash
# Get AKS credentials
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw aks_cluster_name)

# Verify connection
kubectl get nodes
```

### Access Databricks Workspace
```bash
# Get workspace URL
terraform output databricks_workspace_url

# Open in browser and configure
```

### Test OpenAI Connection
```bash
OPENAI_ENDPOINT=$(terraform output -raw openai_endpoint)
OPENAI_KEY=$(terraform output -raw openai_key)

curl "$OPENAI_ENDPOINT/openai/deployments/gpt-4/chat/completions?api-version=2024-02-01" \
  -H "Content-Type: application/json" \
  -H "api-key: $OPENAI_KEY" \
  -d '{
    "messages": [{"role": "user", "content": "Hello!"}],
    "max_tokens": 50
  }'
```

## Environment Management

### Deploy to Production
```bash
cd terraform/environments/prod
cp ../dev/terraform.tfvars terraform.tfvars

# Update environment-specific values
# Then follow steps 3-6
```

### Update Existing Infrastructure
```bash
# Make changes to .tf files or variables
terraform plan
terraform apply
```

### Destroy Infrastructure
```bash
# ⚠️ WARNING: This will delete all resources
terraform destroy
```

## Troubleshooting

### Common Issues

**Issue**: Terraform init fails
```bash
# Solution: Clear cache and reinitialize
rm -rf .terraform .terraform.lock.hcl
terraform init
```

**Issue**: OpenAI deployment fails (quota)
```bash
# Solution: Request quota increase
az cognitiveservices account list-skus --location eastus
# Submit quota request in Azure Portal
```

**Issue**: AKS node pool creation fails
```bash
# Solution: Check VM quota
az vm list-usage --location eastus --output table
```

**Issue**: Private endpoint DNS not resolving
```bash
# Solution: Verify private DNS zone configuration
az network private-dns zone list --resource-group <rg-name>
```

### Getting Help

1. Check Terraform plan output for errors
2. Review Azure Activity Log in portal
3. Verify service quotas and limits
4. Check module documentation

## Best Practices

### Security
- Store `terraform.tfvars` in secure location (never commit)
- Use Azure Key Vault for production secrets
- Enable Azure AD authentication for services
- Regularly rotate credentials

### Cost Management
- Tag all resources appropriately
- Set up budget alerts in Azure
- Review cost reports monthly
- Use auto-shutdown for dev environments

### State Management
- Use remote backend for production (Azure Storage)
- Enable state locking
- Regular state backups
- Never manually edit state

## Next Steps

After successful deployment:
1. Deploy applications to AKS
2. Configure Databricks notebooks
3. Set up monitoring and alerts
4. Implement backup strategy
5. Document runbooks
