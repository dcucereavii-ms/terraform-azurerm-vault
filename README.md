# terraform-azurerm-vault

Creates an Azure **Recovery Services Vault** (RSV), optionally its containing resource group (via the AVM `avm-res-resources-resourcegroup` module), and an opt-in default daily VM backup policy.

Extracted from the former per-sub baseline module to support per-workload reuse.

## Usage

```hcl
module "vault" {
  source  = "app.terraform.io/diana-igm-sandbox/vault/azurerm"
  version = "~> 0.1.0"

  name                                    = "rsv-${var.sub_alias}-${var.location}"
  location                                = var.location
  tags                                    = local.base_tags
  storage_mode_type                       = "GeoRedundant"
  cross_region_restore_enabled            = true
  immutability                            = "Unlocked"
  default_vm_backup_policy_retention_days = 30
}
```

## Inputs / Outputs

See `variables.tf` and `outputs.tf`.
