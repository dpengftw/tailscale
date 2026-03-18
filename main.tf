provider "azurerm" {
  features {}
  storage_use_azuread = true
}

terraform {
    required_providers {
        azurerm = {
          source  = "hashicorp/azurerm"
          version = "~> 4.60.0" # Specify your desired version
        }
    }

    backend "azurerm" {
        resource_group_name  = "allpurpose"
        storage_account_name = "allpurposetofu"
        container_name       = "tfstate"
        key                  = "wireguard.tfstate"
    }
}

resource "azurerm_resource_group" "wireguard" {
  name     = var.rg_name
  location = var.location
}

resource "azurerm_virtual_network" "main" {
  name                = "${var.prefix}-network"
  address_space       = ["10.0.0.0/26"]
  location            = azurerm_resource_group.wireguard.location
  resource_group_name = azurerm_resource_group.wireguard.name
  tags                = var.tags
}

resource "azurerm_subnet" "internal" {
  name                 = "internal"
  resource_group_name  = azurerm_resource_group.wireguard.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.0.0/28"]
}

resource "azurerm_public_ip" "pip" {
  name                = "${var.prefix}-pip"
  resource_group_name = azurerm_resource_group.wireguard.name
  location            = azurerm_resource_group.wireguard.location
  allocation_method   = "Static"
}

resource "azurerm_network_interface" "main" {
  name                = "${var.prefix}-nic"
  resource_group_name = azurerm_resource_group.wireguard.name
  location            = azurerm_resource_group.wireguard.location

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.internal.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_network_security_group" "wireguard" {
  name                = "${var.prefix}-sg"
  location            = azurerm_resource_group.wireguard.location
  resource_group_name = azurerm_resource_group.wireguard.name

  security_rule {
    access                     = "Allow"
    direction                  = "Inbound"
    name                       = "wireguard"
    priority                   = 100
    protocol                   = "Udp"
    source_port_range          = "*"
    source_address_prefix      = "*"
    destination_port_range     = "51820"
    destination_address_prefix = azurerm_network_interface.main.private_ip_address
  }

  security_rule {
    access                     = "Allow"
    direction                  = "Inbound"
    name                       = "ssh"
    priority                   = 200
    protocol                   = "Tcp"
    source_port_range          = "*"
    source_address_prefix      = "*"
    destination_port_range     = "22"
    destination_address_prefix = azurerm_network_interface.main.private_ip_address
  }

  tags = var.tags
}

resource "azurerm_network_interface_security_group_association" "main" {
  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = azurerm_network_security_group.wireguard.id
}

resource "azurerm_linux_virtual_machine" "wireguard_vm" {
  name                = "${var.prefix}-vm"
  resource_group_name = azurerm_resource_group.wireguard.name
  location            = azurerm_resource_group.wireguard.location
  size                = "Standard_A1_v2"
  priority            = "Spot"
  eviction_policy     = "Deallocate"

  admin_username = "dpeng"

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "StandardSSD_LRS"
    caching              = "ReadWrite"
  }

  admin_ssh_key {
    username   = "dpeng"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  network_interface_ids = [azurerm_network_interface.main.id]

  custom_data = base64encode(
  templatefile(var.user_data_file, {
    primary_connection_string = azurerm_communication_service.email.primary_connection_string
  })
  )

  tags = var.tags
}
