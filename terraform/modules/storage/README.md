# Storage Module

Creates Azure Data Lake Gen2 storage with medallion architecture for data quality progression.

## Features

- **Data Lake Gen2**: Hierarchical namespace enabled
- **Medallion Architecture**: Bronze (raw) → Silver (cleaned) → Gold (business-ready)
- **Lifecycle Policies**: Automatic tier transitions to optimize costs
- **Private Endpoint**: Secure access via VNet
- **Security**: TLS 1.2, no public blob access

## Resources Created

- Storage Account (Data Lake Gen2)
- 3 Containers (bronze, silver, gold)
- Lifecycle management policy
- Private endpoint

## Usage

```hcl
module "storage" {
  source = "../../modules/storage"

  prefix                     = "myrag"
  resource_group_name        = module.network.resource_group_name
  location                   = module.network.location
  environment                = "dev"
  location_short             = "eus"
  data_lake_containers       = local.data_lake_containers
  private_endpoint_subnet_id = module.network.subnet_ids["private_endpoints"]
  tags                       = local.common_tags
}
```

## Lifecycle Policy

- **Bronze**: Hot → Cool (30 days) → Archive (90 days)
- **Silver**: Hot → Cool (60 days)
- **Gold**: Remains hot (frequently accessed)

## Outputs

| Name | Description |
|------|-------------|
| storage_account_name | Name of the storage account |
| primary_dfs_endpoint | Data Lake endpoint URL |
| container_names | Names of created containers |
