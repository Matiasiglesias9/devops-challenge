# ---------------------------------------------------------------------------
# Networking Module – Variables
# ---------------------------------------------------------------------------

variable "resource_group_name" {
  description = "Name of the resource group where networking resources will be created."
  type        = string
}

variable "location" {
  description = "Azure region for the resources."
  type        = string
}

variable "vnet_name" {
  description = "Name of the Virtual Network."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the VNet (CIDR)."
  type        = list(string)
  default     = ["10.0.0.0/16"]

  validation {
    condition     = length(var.vnet_address_space) > 0
    error_message = "At least one CIDR block must be provided."
  }
}

variable "aks_subnet_name" {
  description = "Name of the subnet dedicated to AKS."
  type        = string
  default     = "snet-aks"
}

variable "aks_subnet_prefix" {
  description = "CIDR prefix for the AKS subnet."
  type        = string
  default     = "10.0.0.0/20"
}

variable "services_subnet_name" {
  description = "Name of the subnet for other services (e.g., Key Vault private endpoints)."
  type        = string
  default     = "snet-services"
}

variable "services_subnet_prefix" {
  description = "CIDR prefix for the services subnet."
  type        = string
  default     = "10.0.16.0/24"
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
