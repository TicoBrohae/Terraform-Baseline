variable "project_name" {
  description = "Name of the project. Used for resource naming and tagging."
  type        = string
  default     = "multi-cloud-baseline"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "location" {
  description = "Azure region to deploy resources into."
  type        = string
  default     = "East US"
}

# ── Networking ────────────────────────────────────────────────────────────────

variable "vnet_address_space" {
  description = "Address space for the Virtual Network."
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "public_subnet_prefix" {
  description = "Address prefix for the public subnet (load balancer)."
  type        = string
  default     = "10.1.1.0/24"
}

variable "private_subnet_prefix" {
  description = "Address prefix for the private subnet (compute + database)."
  type        = string
  default     = "10.1.10.0/24"
}

# ── Compute ───────────────────────────────────────────────────────────────────

variable "vm_sku" {
  description = "VM size for the Scale Set instances."
  type        = string
  default     = "Standard_B1s"
}

variable "vm_admin_username" {
  description = "Admin username for VM instances."
  type        = string
  default     = "azureadmin"
}

variable "vm_admin_password" {
  description = "Admin password for VM instances. Use a key vault in production."
  type        = string
  sensitive   = true
}

variable "vmss_instance_count" {
  description = "Initial number of VM instances in the Scale Set."
  type        = number
  default     = 2
}

# ── Database ──────────────────────────────────────────────────────────────────

variable "db_admin_login" {
  description = "Administrator login for Azure SQL Server."
  type        = string
  default     = "sqladmin"
  sensitive   = true
}

variable "db_admin_password" {
  description = "Administrator password for Azure SQL Server."
  type        = string
  sensitive   = true
}

variable "db_sku_name" {
  description = "SKU for the Azure SQL Database."
  type        = string
  default     = "Basic"
}
