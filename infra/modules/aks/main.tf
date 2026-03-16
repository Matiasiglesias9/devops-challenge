# ---------------------------------------------------------------------------
# AKS Module – Main
#
# Creates:
#   • An AKS cluster with a system node pool
#   • A user (workload) node pool with autoscaling
#   • IAM role assignments for ACR pull and Key Vault read
# ---------------------------------------------------------------------------

resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version
  tags                = var.tags

  default_node_pool {
    name                         = var.system_node_pool_name
    vm_size                      = var.system_node_pool_vm_size
    node_count                   = var.system_node_pool_count
    vnet_subnet_id               = var.vnet_subnet_id
    only_critical_addons_enabled = true

    tags = var.tags
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = var.network_plugin
  }

  oidc_issuer_enabled       = true
  workload_identity_enabled = true
}

# ---------------------------------------------------------------------------
# User (workload) node pool
# ---------------------------------------------------------------------------
resource "azurerm_kubernetes_cluster_node_pool" "workload" {
  name                  = var.user_node_pool_name
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this.id
  vm_size               = var.user_node_pool_vm_size
  vnet_subnet_id        = var.vnet_subnet_id

  enable_auto_scaling = true
  min_count           = var.user_node_pool_min_count
  max_count           = var.user_node_pool_max_count

  tags = var.tags
}

# ---------------------------------------------------------------------------
# IAM – AKS kubelet identity → ACR Pull
# ---------------------------------------------------------------------------
resource "azurerm_role_assignment" "aks_acr_pull" {
  count                = var.acr_id != "" ? 1 : 0
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}

# ---------------------------------------------------------------------------
# IAM – AKS kubelet identity → Key Vault Secrets User
# ---------------------------------------------------------------------------
resource "azurerm_role_assignment" "aks_kv_read" {
  count                = var.key_vault_id != "" ? 1 : 0
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}
