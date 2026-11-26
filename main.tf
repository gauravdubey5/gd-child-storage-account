locals {
  storage_containers = merge([
    for sa_key, sa in var.storage_accounts : {
      for container_name in lookup(sa, "containers", []) :
      "${sa_key}-${container_name}" => {
        sa_key                = sa_key
        name                  = container_name
        container_access_type = lookup(sa, "container_access_type", "private")
      }
    }
  ]...)
}

resource "azurerm_storage_account" "storage_accounts" {
  for_each                        = var.storage_accounts
  name                            = each.value.name
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  account_tier                    = lookup(each.value, "account_tier", "Standard")
  account_replication_type        = lookup(each.value, "account_replication_type", "LRS")
  account_kind                    = lookup(each.value, "account_kind", "StorageV2")
  access_tier                     = lookup(each.value, "access_tier", "Hot")
  min_tls_version                 = lookup(each.value, "min_tls_version", "TLS1_2")
  https_traffic_only_enabled      = lookup(each.value, "https_traffic_only_enabled", true)
  allow_nested_items_to_be_public = lookup(each.value, "allow_nested_items_to_be_public", false)
  public_network_access_enabled   = lookup(each.value, "public_network_access_enabled", true)
  shared_access_key_enabled       = lookup(each.value, "shared_access_key_enabled", true)

  dynamic "blob_properties" {
    for_each = lookup(each.value, "blob_versioning_enabled", null) != null || lookup(each.value, "blob_delete_retention_days", null) != null ? [1] : []
    content {
      versioning_enabled = lookup(each.value, "blob_versioning_enabled", false)
      dynamic "delete_retention_policy" {
        for_each = lookup(each.value, "blob_delete_retention_days", null) != null ? [each.value.blob_delete_retention_days] : []
        content {
          days = delete_retention_policy.value
        }
      }
    }
  }

  dynamic "network_rules" {
    for_each = lookup(each.value, "network_rules", null) != null ? [each.value.network_rules] : []
    content {
      default_action             = lookup(network_rules.value, "default_action", "Deny")
      bypass                     = lookup(network_rules.value, "bypass", ["AzureServices"])
      ip_rules                   = lookup(network_rules.value, "ip_rules", [])
      virtual_network_subnet_ids = lookup(network_rules.value, "virtual_network_subnet_ids", [])
    }
  }

  tags = lookup(each.value, "tags", {})
}

resource "azurerm_storage_container" "containers" {
  for_each              = local.storage_containers
  name                  = each.value.name
  storage_account_id    = azurerm_storage_account.storage_accounts[each.value.sa_key].id
  container_access_type = each.value.container_access_type
}
