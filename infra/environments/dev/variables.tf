# ---------------------------------------------------------------------------
# Variables – Dev Environment
# ---------------------------------------------------------------------------

variable "environment" {
  description = "Environment name (dev, staging, prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "East US 2"
}

variable "project_name" {
  description = "Short project name used as a prefix for resource names."
  type        = string
  default     = "devops"

  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.project_name))
    error_message = "project_name must be 3-10 lowercase alphanumeric characters."
  }
}

variable "tenant_id" {
  description = "Azure AD tenant ID."
  type        = string
  sensitive   = true
}

variable "kubernetes_version" {
  description = "Kubernetes version for AKS."
  type        = string
  default     = "1.30"
}

variable "system_node_pool_count" {
  description = "Number of nodes in the AKS system node pool."
  type        = number
  default     = 2
}

variable "user_node_pool_min_count" {
  description = "Minimum autoscale count for the user node pool."
  type        = number
  default     = 1
}

variable "user_node_pool_max_count" {
  description = "Maximum autoscale count for the user node pool."
  type        = number
  default     = 3
}

variable "acr_sku" {
  description = "ACR SKU tier."
  type        = string
  default     = "Standard"
}

variable "tags" {
  description = "Common tags applied to every resource."
  type        = map(string)
  default     = {}
}
