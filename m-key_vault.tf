resource "azurerm_key_vault" "key_vault" {
  name                            = var.name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  tenant_id                       = data.azurerm_client_config.current.tenant_id 
  sku_name                        = var.sku_name                           
  enabled_for_deployment          = var.enabled_for_deployment
  enabled_for_disk_encryption     = var.enabled_for_disk_encryption
  enabled_for_template_deployment = var.enabled_for_template_deployment
  rbac_authorization_enabled      = var.rbac_authorization_enabled
  public_network_access_enabled   = var.network_private == true ? false : true
  soft_delete_retention_days      = var.soft_delete_retention_days
  dynamic "network_acls" {
    for_each = var.network_acls == null ? [] : [var.network_acls]
    iterator = acl

    content {
      bypass                     = acl.value.bypass
      default_action             = acl.value.default_action
      ip_rules                   = acl.value.ip_rules
      virtual_network_subnet_ids = acl.value.virtual_network_subnet_ids
    }
  }
  tags = merge(tomap({
    Infra_As_Code = "Terraform"
    }),
    var.tags
  )
  lifecycle {
    ignore_changes = [
      tags["Application_Code"],
      tags["Application_Name"],
      tags["Created_By"],
      tags["Environment"],
      tags["Owner"],
      tags["Supported_By"],
      tags["Creation_Date"]
    ]


  }

  timeouts {
    create = "30m" # Default value
    update = "30m" # Default value
    read   = "20m" # From 5m to 20m to manage Private DNS Synchronisation wich run every 15m --> https://myapps.extranet.geodis.org/confluence/pages/viewpage.action?pageId=191627466
    delete = "30m" # Default value
  }

}

### KEY VAULT - PRIVATE ENDPOINT

resource "azurerm_private_endpoint" "private_endpoint_key_vault" {
  #If statement in private requested
  count = var.network_private == true ? 1 : 0

  name                = "${var.name}-pec"
  location            = var.location
  resource_group_name = var.network_resource_group_name
  subnet_id           = data.azurerm_subnet.subnet_private_endpoint[0].id

  private_service_connection {
    name                           = "${var.name}-pec"
    private_connection_resource_id = azurerm_key_vault.key_vault.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "privatelink.vaultcore.azure.net"
    private_dns_zone_ids = [var.network_private_dns_zone_id]
  }

  tags = {
    Infra_As_Code = "Terraform"
  }

  lifecycle {
    ignore_changes = [
      tags["Application_Code"],
      tags["Application_Name"],
      tags["Created_By"],
      tags["Environment"],
      tags["Owner"],
      tags["Supported_By"],
      tags["Creation_Date"]
    ]
  }

  timeouts {
    create = "30m" # Default value
    update = "30m" # Default value
    read   = "20m" # From 5m to 20m to manage Private DNS Synchronisation wich run every 15m --> https://myapps.extranet.geodis.org/confluence/pages/viewpage.action?pageId=191627466
    delete = "30m" # Default value
  }

}