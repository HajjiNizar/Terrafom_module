data "azurerm_subnet" "subnet_private_endpoint" {
  count = var.network_private == true ? 1 : 0

  name                 = var.network_virtual_network_subnet_name_private_endpoint
  virtual_network_name = var.network_virtual_network_name
  resource_group_name  = var.network_resource_group_name
}
