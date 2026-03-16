# ---------------------------------------------------------------------------
# AKS Module – Variables
# ---------------------------------------------------------------------------

variable "resource_group_name" {
  description = "Name of the resource group."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "cluster_name" {
  description = "Name of the AKS cluster."
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS API server."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the cluster."
  type        = string
  default     = "1.30"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+$", var.kubernetes_version))
    error_message = "kubernetes_version must be in MAJOR.MINOR format (e.g., 1.30)."
  }
}

# -- System node pool -------------------------------------------------------
variable "system_node_pool_name" {
  description = "Name of the system node pool."
  type        = string
  default     = "system"
}

variable "system_node_pool_vm_size" {
  description = "VM size for the system node pool."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "system_node_pool_count" {
  description = "Number of nodes in the system node pool."
  type        = number
  default     = 2

  validation {
    condition     = var.system_node_pool_count >= 1
    error_message = "System node pool must have at least 1 node."
  }
}

# -- User node pool ----------------------------------------------------------
variable "user_node_pool_name" {
  description = "Name of the user (workload) node pool."
  type        = string
  default     = "workload"
}

variable "user_node_pool_vm_size" {
  description = "VM size for the user node pool."
  type        = string
  default     = "Standard_D4s_v5"
}

variable "user_node_pool_min_count" {
  description = "Minimum number of nodes in the user node pool (autoscaling)."
  type        = number
  default     = 1
}

variable "user_node_pool_max_count" {
  description = "Maximum number of nodes in the user node pool (autoscaling)."
  type        = number
  default     = 5
}

# -- Networking --------------------------------------------------------------
variable "vnet_subnet_id" {
  description = "Resource ID of the subnet where AKS nodes will be placed."
  type        = string
}

variable "network_plugin" {
  description = "Network plugin for the cluster (azure or kubenet)."
  type        = string
  default     = "azure"

  validation {
    condition     = contains(["azure", "kubenet"], var.network_plugin)
    error_message = "network_plugin must be 'azure' or 'kubenet'."
  }
}

# -- ACR integration ---------------------------------------------------------
variable "acr_id" {
  description = "Resource ID of the Azure Container Registry to attach."
  type        = string
  default     = ""
}

# -- Key Vault integration ---------------------------------------------------
variable "key_vault_id" {
  description = "Resource ID of the Key Vault (for IAM role assignment)."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
