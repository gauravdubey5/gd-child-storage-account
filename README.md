# gd-child-storage-account: Azure Storage Account Terraform Module

This child module creates and manages Azure Storage Accounts with TLS 1.2 enforcement, HTTPS-only access, optional blob versioning/retention policies, network rules, and optional blob containers.

Part of the **Azure Parent–Child Infrastructure Architecture** under GitHub account `gauravdubey5`.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `storage_accounts` | Mapping of Storage Account configurations (`name`, `resource_group_name`, `location`, optional `containers`, `network_rules`, etc.) | `any` | `{}` | yes |

## Outputs

| Name | Description |
|------|-------------|
| `storage_accounts` | The created Storage Accounts (marked sensitive) |
| `storage_account_ids` | Non-sensitive map of Storage Account resource IDs |
| `storage_containers` | The created Storage Containers |
