## Azure Key Vault
[![Changelog](https://img.shields.io/badge/changelog-release-green.svg)](CHANGELOG.md) [![Notice](https://img.shields.io/badge/notice-copyright-yellow.svg)](NOTICE) [![Apache V2 License](https://img.shields.io/badge/license-Apache%20V2-orange.svg)](LICENSE)

This Terraform module creates [Key Vault](https://learn.microsoft.com/en-us/azure/key-vault/) in compliance with Geodis policies and guidelines ([EA Portal](https://geodis.sharepoint.com/sites/EACommunityofPractice/SitePages/Geodis-Azure-Cloud-User-Guide.aspx))

### Limitations
RBAC assignement or Access Policy are not managed with this modules.
- RBAC must be managed with resource [azurerm_role_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment)
- Access Policy must be managed with resource [azurerm_key_vault_access_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_access_policy)

### Global versioning rule for Geodis Azure modules
| Module version | Terraform version | AzureRM version |
| -------------- | ----------------- | --------------- |
| >= 1.x.x       | 1.3.x             | >= 3.42         |

### Usage
```hcl
terraform {
    required_providers {
        azurerm = {
            source = "hashicorp/azurerm"
        version = "~> 3.42"
        }
    }

    backend "azurerm" {
        resource_group_name  = var.backend_tf_resource_group
        storage_account_name = var.backend_tf_storage_account_name
        container_name       = var.backend_tf_container_name
        key                  = var.backend_tf_key
    }

}

provider "azurerm" {
    features {}
    subscription_id = var.subscription_id
}

module "resource_group_kv" {
    source = "git::https://myapps.extranet.geodis.org/scm/issc/infrastructure/terraform/azure/resource_group.git?ref=v1.0.1"

    location        = var.location
    name            = var.resource_group
    tags            = var.tags
}

module "private_dns_zone" {

    source = "git::https://myapps.extranet.geodis.org/scm/issc/infrastructure/terraform/azure/private_dns_zone.git?ref=v1.0.2"

    resource_group_name  = var.resource_group_network
    virtual_network_name = var.virtual_network_name
    private_dns_zone     = ["privatelink.vaultcore.azure.net"]
}

module "key_vault_fully_public" {
    source = "git::https://myapps.extranet.geodis.org/scm/issc/infrastructure/terraform/azure/key_vault.git?ref=v1.0.1"

    location                                             = var.location
    resource_group_name                                  = module.resource_group_kv.name
    name                                                 = var.kv1
    network_acls = {
        default_action             = "Allow"
        bypass                     = "AzureServices"
    }
    tags = {
        ISSC_Desription = "Test KV fully public"
    }
}

module "key_vault_public_with_acls_restriction" {
    source = "git::https://myapps.extranet.geodis.org/scm/issc/infrastructure/terraform/azure/key_vault.git?ref=v1.0.1"

    location                                             = var.location
    resource_group_name                                  = module.resource_group_kv.name
    name                                                 = var.kv1
    network_acls = {
        default_action             = "Deny"
        virtual_network_subnet_ids = [data.azurerm_subnet.subnet_vnet_integration.id]
        ip_rules                   = ["185.160.33.0/24", "185.160.32.0/24", "147.161.184.0/23", "147.161.232.0/23", "165.225.76.0/23"]
        bypass                     = "AzureServices"
    }
    tags = {
        ISSC_Desription = "Test KV in public with ACLs"
    }
}

module "key_vault_private" {
    source = "git::https://myapps.extranet.geodis.org/scm/issc/infrastructure/terraform/azure/key_vault.git?ref=v1.1.1"

    location                                             = local.location
    resource_group_name                                  = module.resource_group_kv.name
    name                                                 = var.kv2
    network_private                                      = true
    wait_dns_synchronization                             = true
    network_resource_group_name                          = var.resource_group_network
    network_virtual_network_name                         = var.virtual_network_name
    network_virtual_network_subnet_name_private_endpoint = var.virtual_network_subnet_name_private_endpoint
    network_private_dns_zone_id                          = module.private_dns_zone.id["privatelink.vaultcore.azure.net"]
    tags = {
        ISSC_Desription = "Test KV in private with Private Endpoint"
    }
}

output "key_vault_private_id" {
    value       = module.key_vault_private.id
    description = "Key Vault Private IP"
}

output "key_vault_private_vault_uri" {
    value       = module.key_vault_private.vault_uri
    description = "Key Vault URI"
}

output "key_vault_private_ip" {
    value       = module.key_vault_private.private_ip
    description = "Key Vault Private Ip"
}
```

### Providers
[azurerm](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

### Modules
N/A

### Resources
| Name | Type |
|------|------|
| [azurerm_key_vault](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault) | resource |
| [azurerm_private_endpoint](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [time_sleep](https://registry.terraform.io/providers/hashicorp/time/latest/docs/resources/sleep) | resource |


### Inputs
| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| location | Azure location for Key Vault | `string` | N/A | ![required](https://img.shields.io/badge/yes-red.svg) |
| subscription\_id | Azure Subscription Id | `string` | N/A | ![deprecated](https://img.shields.io/badge/deprecated-grey.svg) with v1.0.1 |
| resource\_group\_name | Resource Group Name where to deploy Key Vault | `string` | N/A | ![required](https://img.shields.io/badge/yes-red.svg) |
| name | Key Vault Name | `string` | N/A | ![required](https://img.shields.io/badge/yes-red.svg) |
| network\_private | To set Key Vault in private | `bool` | `false` | ![required](https://img.shields.io/badge/no-green.svg) |
| network\_resource\_group\_name  | Resource Group where is located Virtual Network. Network resources (Private Endpoint) are deployed in this Resource Group | `string` | `null` | ![required](https://img.shields.io/badge/yes-orange.svg) if `network_private = true` |
| network\_virtual\_network\_name | Virtual Network Name | `string` | `null` | ![required](https://img.shields.io/badge/yes-orange.svg) if `network_private = true` |
| network\_virtual\_network\_subnet\_name\_private\_endpoint | Subnet Name dedicated to Private Endpoint | `string` | `null` | ![required](https://img.shields.io/badge/yes-orange.svg) if `network_private = true` |
| network\_private\_dns\_zone\_id | Private DNS Zone "privatelink.vaultcore.azure.net" Id used for FQDN records |`string` | `null` | ![required](https://img.shields.io/badge/yes-orange.svg) if `network_private = true` |
| network_acls | Key Vault Network ACLS. Object with attributes: `bypass`, `default_action`, `ip_rules`, `virtual_network_subnet_ids`. Not set to disable. See [documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault.html#bypass) for more information. | `map(any)`<sup>(1)<sup> | `null` | ![required](https://img.shields.io/badge/no-green.svg) |
| enabled_for_deployment | Key Vault enabled for Deployment status | `boolean` | `false` | ![required](https://img.shields.io/badge/no-green.svg) |
| enabled_for_disk_encryption | Key Vault enabled for Disk Encryption status | `boolean` | `false` | ![required](https://img.shields.io/badge/no-green.svg) |
| enabled_for_template_deployment | Key Vault enabled for Template Deployment status | `boolean` | `false` | ![required](https://img.shields.io/badge/no-green.svg) |
| enable_rbac_authorization | KeyVault Access Policy managed by [RBAC](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-guide?tabs=azure-cli#azure-built-in-roles-for-key-vault-data-plane-operations) (Recommanded to use this option instead of Legacy [Access Policy](https://learn.microsoft.com/en-us/azure/key-vault/general/assign-access-policy?tabs=azure-portal) method) | `boolean` | `true` | ![required](https://img.shields.io/badge/no-green.svg) |
| soft_delete_retention_days | Key Vault soft delete retention days (between 7 and 90) | `number` | `7` | ![required](https://img.shields.io/badge/no-green.svg) |
| tags | Tags to set on Key Vault | `map(any)` | `null` | ![required](https://img.shields.io/badge/no-green.svg) |
| wait_dns_synchronization | Time to wait for DNS propagation in Geodis Network <sup>(2)<sup>  | `boolean` | `false` | ![optional](https://img.shields.io/badge/no-green.svg) |


#### (1) KeyVault Network Acls Rules
##### Input `network_acls`

Use to set Firewall Access Restriction if KeyVault is in public (without Private Endpoint)
> **Note**
> By default with this module, KeyVault are in Public with Network ACLS configured with Deny. KeyVault won't be accessible on Internet. Please see exemple to deploy a KeyVault fully public (not recommended)

| Key | Description | Default |
|--------------------------|----------------|------------------------|
| bypass | Set exceptions for some [Azure Services](https://learn.microsoft.com/en-us/azure/key-vault/general/network-security#key-vault-firewall-enabled-trusted-services-only). Valid options are `AzureServices`, or `None`. More details on [Terraform documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault.html#bypass)  | `["None"]` |
| default_action | Default Action. More details on [Terraform documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault.html#default_action) | `Deny` |
| ip_rules | List of Public IP(s) allow(s) to access to the Storage Account in Public | `[]` |
| virtual_network_subnet_ids | List of Subnet ID(s) allow(s) to access to the Storage Account in Public with [Service EndPoints](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-service-endpoints-overview) through Azure backbone | `[]` |

#### (2) Private DNS Zone Synchronization :
Once a KeyVault is configured in private, DNS resolution are working only after [Azure Private DNS Zone Synchronisation](https://myapps.extranet.geodis.org/confluence/pages/viewpage.action?pageId=161941458) script execution. This script runs every 15 min.
This option lets you the capability to "sleep" the terraform execution during 20 minutes to ensure DNS resolution are working.

### Outputs
| Name | Description |
|------|-------------|
| id | Key Vault Id |
| name | Key Vault Name |
| vault_uri | Key Vault URI |
| resource\_group\_name | Resource Group Name where is located Key Vault |
| private_ip | Private Ip assigned to the KeyVault if private |
| subnet_id_private_endpoint | Subnet Id used for Private EndPoint |


### Related documentation
No Related documentation
