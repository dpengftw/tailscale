resource "azurerm_email_communication_service" "email" {
  name                = var.prefix
  resource_group_name = azurerm_resource_group.wireguard.name
  data_location       = "Asia Pacific"
  tags                = var.tags
}

resource "azurerm_communication_service" "email" {
  name                = var.prefix
  resource_group_name = azurerm_resource_group.wireguard.name
  data_location       = "Asia Pacific"
  tags                = var.tags
}
