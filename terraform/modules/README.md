# Terraform Modules

This directory contains reusable Terraform modules for the Azure RAG infrastructure.

## Available Modules

### ✅ Implemented (Demo)
- **network** - VNet, subnets, NSGs, delegations
- **storage** - Data Lake Gen2 with medallion architecture

### 📝 Placeholder (To Be Implemented)
The following modules follow the same patterns as the implemented ones:

- **openai** - Azure OpenAI service with GPT-4 and embeddings
- **ai_search** - Azure AI Search for vector search
- **postgres** - PostgreSQL Flexible Server with VNet integration
- **redis** - Redis Cache with private endpoint
- **aks** - Azure Kubernetes Service with system/user node pools
- **databricks** - Databricks workspace with VNet injection

## Module Structure

Each module follows this structure:
```
module-name/
├── main.tf          # Resource definitions
├── variables.tf     # Input variables
├── outputs.tf       # Output values
└── README.md        # Module documentation
```

## Usage Pattern

```hcl
module "example" {
  source = "../../modules/module-name"

  # Common variables
  prefix              = var.prefix
  environment         = var.environment
  resource_group_name = module.network.resource_group_name
  location            = module.network.location
  
  # Module-specific variables
  # ...
  
  tags = local.common_tags
  depends_on = [module.network]
}
```

## Design Principles

1. **Self-contained**: Each module manages related resources
2. **Reusable**: Can be used across environments
3. **Configurable**: Environment-specific SKUs via variables
4. **Secure**: Private endpoints and VNet integration by default
5. **Tagged**: All resources tagged for cost tracking

## Contributing

To add a new module:
1. Create module directory
2. Add main.tf, variables.tf, outputs.tf
3. Document in README.md
4. Test in dev environment
5. Update this README

## Notes

This is a simplified demo version. Full implementations would include:
- Comprehensive error handling
- Advanced security configurations
- Monitoring and diagnostics
- Backup and disaster recovery
- Additional customization options
