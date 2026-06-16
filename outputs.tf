output "vault_id" {
  description = "Resource ID of the Recovery Services Vault."
  value       = azurerm_recovery_services_vault.this.id
}

output "vault_name" {
  description = "Name of the Recovery Services Vault."
  value       = azurerm_recovery_services_vault.this.name
}

output "resource_group_name" {
  description = "Name of the resource group hosting the vault."
  value       = azurerm_recovery_services_vault.this.resource_group_name
}

output "default_vm_backup_policy_id" {
  description = "Resource ID of the default daily VM backup policy, if created."
  value       = length(azurerm_backup_policy_vm.default) > 0 ? azurerm_backup_policy_vm.default[0].id : null
}
