# Network Module

Creates the foundational networking infrastructure for the RAG platform.

## Resources Created

- Resource Group
- Virtual Network
- 6 Subnets (AKS system, AKS user, PostgreSQL, Databricks public/private, Private endpoints)
- Network Security Groups
- Subnet delegations for PostgreSQL and Databricks

## Usage

```hcl
module "network" {
  source = "../../modules/network"

  prefix             = "myrag"
  environment        = "dev"
  location           = "East US"
  location_short     = "eus"
  vnet_address_space = ["10.0.0.0/16"]
  subnets            = local.subnets
  tags               = local.common_tags
}
```

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| prefix | Prefix for resource names | string | yes |
| environment | Environment name | string | yes |
| location | Azure region | string | yes |
| vnet_address_space | VNet address space | list(string) | yes |
| subnets | Map of subnets | map(object) | yes |
| tags | Resource tags | map(string) | yes |

## Outputs

| Name | Description |
|------|-------------|
| resource_group_name | Name of the resource group |
| vnet_id | ID of the virtual network |
| subnet_ids | Map of subnet IDs |
