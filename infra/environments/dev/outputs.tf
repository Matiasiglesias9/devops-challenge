# ---------------------------------------------------------------------------
# Outputs – Dev Environment
# ---------------------------------------------------------------------------

output "resource_group_name" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.this.name
}

output "vnet_id" {
  description = "Resource ID of the Virtual Network."
  value       = module.networking.vnet_id
}

output "aks_subnet_id" {
  description = "Resource ID of the AKS subnet."
  value       = module.networking.aks_subnet_id
}

output "aks_cluster_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.cluster_name
}

output "aks_cluster_id" {
  description = "Resource ID of the AKS cluster."
  value       = module.aks.cluster_id
}

output "acr_login_server" {
  description = "Login server URL for the Container Registry."
  value       = module.acr.acr_login_server
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.keyvault.key_vault_uri
}
