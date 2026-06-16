###############################################################################
# Identity / placement
###############################################################################
variable "name" {
  description = "Recovery Services Vault name. Must be unique within the region."
  type        = string
}

variable "location" {
  description = "Azure region for the vault and (when created) its resource group."
  type        = string
}

variable "tags" {
  description = "Tags applied to the vault, the optional RG, and the optional VM backup policy."
  type        = map(string)
  default     = {}
}

###############################################################################
# Resource group placement
###############################################################################
variable "create_resource_group" {
  description = "When true, the module creates `azurerm_resource_group.this` via the AVM RG module. When false, supply `resource_group_name` for an existing RG."
  type        = bool
  default     = true
}

variable "resource_group_name" {
  description = "RG to host the vault. Required when `create_resource_group = false`; defaults to `AzureBackupRG_<location>_1` when created here."
  type        = string
  default     = null
}

###############################################################################
# Vault configuration
###############################################################################
variable "sku" {
  description = "RSV SKU. Only 'Standard' is supported by Azure today."
  type        = string
  default     = "Standard"
}

variable "storage_mode_type" {
  description = "Replication strategy for vault storage."
  type        = string
  default     = "GeoRedundant"
  validation {
    condition     = contains(["GeoRedundant", "ZoneRedundant", "LocallyRedundant"], var.storage_mode_type)
    error_message = "storage_mode_type must be GeoRedundant, ZoneRedundant, or LocallyRedundant."
  }
}

variable "cross_region_restore_enabled" {
  description = "Enable cross-region restore. Only valid when `storage_mode_type = \"GeoRedundant\"`."
  type        = bool
  default     = false
}

variable "soft_delete_enabled" {
  description = "Enable soft delete on backup items (recommended)."
  type        = bool
  default     = true
}

variable "immutability" {
  description = "Vault immutability setting. 'Disabled' | 'Unlocked' | 'Locked'."
  type        = string
  default     = "Unlocked"
  validation {
    condition     = contains(["Disabled", "Unlocked", "Locked"], var.immutability)
    error_message = "immutability must be Disabled, Unlocked, or Locked."
  }
}

variable "public_network_access_enabled" {
  description = "Allow public endpoint access to the vault (set to false for private-endpoint-only)."
  type        = bool
  default     = true
}

###############################################################################
# Default VM backup policy (opt-in)
###############################################################################
variable "create_default_vm_backup_policy" {
  description = "Create a daily VM backup policy `policy-vm-daily-<retention>d` on this vault."
  type        = bool
  default     = true
}

variable "default_vm_backup_policy_retention_days" {
  description = "Retention in days for the default daily VM backup policy."
  type        = number
  default     = 30
}

variable "default_vm_backup_policy_time" {
  description = "Time of day (HH:mm, UTC) the daily VM backup runs."
  type        = string
  default     = "23:00"
}
