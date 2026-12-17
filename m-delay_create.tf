
data "azurerm_client_config" "current" {}
resource "time_sleep" "wait_20_minutes" {
  count = var.network_private == true && var.wait_dns_synchronization == true ? 1 : 0

  create_duration = "20m"
}
resource "null_resource" "next" {
  depends_on = [time_sleep.wait_20_minutes]
}