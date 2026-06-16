###############################################################################
# terraform-azurerm-vault
#
# Creates a Recovery Services Vault (and optionally its containing RG) plus an
# opt-in default daily VM backup policy. Extracted from the previous in-sub
# baseline module so it can be reused per workload subscription.
###############################################################################

locals {
  rg_name_final = coalesce(var.resource_group_name, "AzureBackupRG_${var.location}_1")
}

############################
# 1. Resource group (optional, via AVM)
############################
module "rg" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "~> 0.2"
  count   = var.create_resource_group ? 1 : 0

  name             = local.rg_name_final
  location         = var.location
  tags             = merge(var.tags, { purpose = "recovery-services-vault" })
  enable_telemetry = true
}

############################
# 2. Recovery Services Vault
############################
resource "azurerm_recovery_services_vault" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.create_resource_group ? module.rg[0].name : var.resource_group_name
  sku                 = var.sku
  storage_mode_type   = var.storage_mode_type
  soft_delete_enabled = var.soft_delete_enabled
  immutability        = var.immutability

  cross_region_restore_enabled  = var.storage_mode_type == "GeoRedundant" ? var.cross_region_restore_enabled : null
  public_network_access_enabled = var.public_network_access_enabled

  tags = merge(var.tags, { purpose = "recovery-services-vault" })
}

############################
# 3. Default daily VM backup policy (opt-in)
############################
resource "azurerm_backup_policy_vm" "default" {
  count = var.create_default_vm_backup_policy ? 1 : 0

  name                = "policy-vm-daily-${var.default_vm_backup_policy_retention_days}d"
  resource_group_name = azurerm_recovery_services_vault.this.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.this.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = var.default_vm_backup_policy_time
  }

  retention_daily {
    count = var.default_vm_backup_policy_retention_days
  }
}
