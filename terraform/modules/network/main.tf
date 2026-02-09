# Network Module - Foundation for Azure RAG Infrastructure
# Creates VNet, subnets, NSGs, and network security rules

# Resource Group for all infrastructure
resource "azurerm_resource_group" "main" {
  name     = "${var.prefix}-rg-${var.environment}-${var.location_short}"
  location = var.location
  tags     = var.tags
}

# Virtual Network - Isolated network for all services
resource "azurerm_virtual_network" "main" {
  name                = "${var.prefix}-vnet-${var.environment}-${var.location_short}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# Subnets - One for each service type for isolation
resource "azurerm_subnet" "subnets" {
  for_each = var.subnets

  name                 = each.value.name
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = each.value.address_prefixes

  # Delegation for PostgreSQL subnet
  dynamic "delegation" {
    for_each = each.key == "postgresql" ? [1] : []
    content {
      name = "postgresql-delegation"
      service_delegation {
        name = "Microsoft.DBforPostgreSQL/flexibleServers"
        actions = [
          "Microsoft.Network/virtualNetworks/subnets/join/action"
        ]
      }
    }
  }

  # Delegation for Databricks subnets
  dynamic "delegation" {
    for_each = contains(["databricks_public", "databricks_private"], each.key) ? [1] : []
    content {
      name = "databricks-delegation"
      service_delegation {
        name = "Microsoft.Databricks/workspaces"
        actions = [
          "Microsoft.Network/virtualNetworks/subnets/join/action",
          "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action",
          "Microsoft.Network/virtualNetworks/subnets/unprepareNetworkPolicies/action"
        ]
      }
    }
  }
}

# Network Security Groups - Control traffic to subnets
resource "azurerm_network_security_group" "aks_system" {
  name                = "${var.prefix}-nsg-aks-system-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags

  # Allow HTTPS inbound
  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "databricks_public" {
  name                = "${var.prefix}-nsg-databricks-public-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags
}

resource "azurerm_network_security_group" "databricks_private" {
  name                = "${var.prefix}-nsg-databricks-private-${var.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags
}

# Associate NSGs with subnets
resource "azurerm_subnet_network_security_group_association" "aks_system" {
  subnet_id                 = azurerm_subnet.subnets["aks_system"].id
  network_security_group_id = azurerm_network_security_group.aks_system.id
}

resource "azurerm_subnet_network_security_group_association" "databricks_public" {
  subnet_id                 = azurerm_subnet.subnets["databricks_public"].id
  network_security_group_id = azurerm_network_security_group.databricks_public.id
}

resource "azurerm_subnet_network_security_group_association" "databricks_private" {
  subnet_id                 = azurerm_subnet.subnets["databricks_private"].id
  network_security_group_id = azurerm_network_security_group.databricks_private.id
}
