# ---------------------------------------------------------------------------
# Main – Dev Environment
#
# Wires together the networking, AKS, ACR, and Key Vault modules.
# ---------------------------------------------------------------------------

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
    project     = var.project_name
  })
}

# ---------------------------------------------------------------------------
# Resource Group
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

# ---------------------------------------------------------------------------
# Networking
# ---------------------------------------------------------------------------
module "networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  vnet_name           = "vnet-${local.name_prefix}"
  tags                = local.common_tags
}

# ---------------------------------------------------------------------------
# Azure Container Registry
# ---------------------------------------------------------------------------
module "acr" {
  source = "../../modules/acr"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  acr_name            = replace("acr${local.name_prefix}", "-", "")
  sku                 = var.acr_sku
  tags                = local.common_tags
}

# ---------------------------------------------------------------------------
# Key Vault
# ---------------------------------------------------------------------------
module "keyvault" {
  source = "../../modules/keyvault"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  key_vault_name      = "kv-${local.name_prefix}"
  tenant_id           = var.tenant_id
  tags                = local.common_tags
}

# ---------------------------------------------------------------------------
# AKS Cluster
# ---------------------------------------------------------------------------
module "aks" {
  source = "../../modules/aks"

  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  cluster_name             = "aks-${local.name_prefix}"
  dns_prefix               = local.name_prefix
  kubernetes_version       = var.kubernetes_version
  vnet_subnet_id           = module.networking.aks_subnet_id
  system_node_pool_count   = var.system_node_pool_count
  user_node_pool_min_count = var.user_node_pool_min_count
  user_node_pool_max_count = var.user_node_pool_max_count
  acr_id                   = module.acr.acr_id
  key_vault_id             = module.keyvault.key_vault_id
  tags                     = local.common_tags
}
