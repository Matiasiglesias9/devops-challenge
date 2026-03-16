# ---------------------------------------------------------------------------
# Networking Module – Outputs
# ---------------------------------------------------------------------------

output "vnet_id" {
  description = "Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "aks_subnet_id" {
  description = "Resource ID of the AKS subnet."
  value       = azurerm_subnet.aks.id
}

output "services_subnet_id" {
  description = "Resource ID of the services subnet."
  value       = azurerm_subnet.services.id
}
