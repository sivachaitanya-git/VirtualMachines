resource "azurerm_resource_group" "rg" {
  for_each = var.environments // Create a resource group for each environment
  name     = "rg-${each.key}" // Name the resource group based on the environment key
  location = var.location
  // Use the location variable for the resource group location

  lifecycle {
    ignore_changes = [tags] // Ignore changes to tags
  }

}

resource "azurerm_virtual_network" "vnet" {
  for_each = var.environments   // Create a virtual network for each environment
  name     = "vnet-${each.key}" // Name the virtual network based on the environment key
  location = var.location
  // Use the location variable for the virtual network location
  resource_group_name = azurerm_resource_group.rg[each.key].name // Associate with the corresponding resource group
  #dev = 10.1.0.0/16
  #qa = 10.2.0.0/16
  #prod = 10.3.0.0/16
  address_space = ["10.${each.key == "dev" ? 1 : each.key == "qa" ? 2 : 3}.0.0/16"] // Define the address space for the virtual network

  depends_on = [azurerm_resource_group.rg]

}
resource "azurerm_subnet" "snet" {
  for_each             = var.environments                                                  // Create a subnet for each environment
  name                 = "subnet-${each.key}"                                              // Name the subnet based on the environment key
  resource_group_name  = azurerm_resource_group.rg[each.key].name                          // Associate with the corresponding resource group
  virtual_network_name = azurerm_virtual_network.vnet[each.key].name                       // Associate with the corresponding virtual network
  address_prefixes     = ["10.${each.key == "dev" ? 1 : each.key == "qa" ? 2 : 3}.1.0/24"] // Define the address prefix for the subnet

  # depends_on = [ azurerm_virtual_network.vnet ]
}

resource "azurerm_public_ip" "pip" {
  for_each            = var.environments                         // Create a public IP for each environment
  name                = "pip-${each.key}"                        // Name the public IP based on the environment key
  location            = var.location                   // Use the location variable for the public IP location
  resource_group_name = azurerm_resource_group.rg[each.key].name // Associate with the corresponding resource group
  allocation_method   = "Static"                                 // Set the allocation method to static
  lifecycle {
    create_before_destroy = true // Ensure the public IP is created before destroying the old one

    # depends_on = [ azurerm_resource_group.rg ]
  }
}

resource "azurerm_network_interface" "nic" {
  for_each = var.environments  // Create a network interface for each environment
  name     = "nic-${each.key}" // Name the network interface based on the environment key
  location = var.location
  // Use the location variable for the network interface location
  resource_group_name = azurerm_resource_group.rg[each.key].name // Associate with the corresponding resource group

  ip_configuration {
    name                          = "ipconfig-${each.key}"             // Name the IP configuration based on the environment key
    subnet_id                     = azurerm_subnet.snet[each.key].id   // Associate with the corresponding subnet
    private_ip_address_allocation = "Dynamic"                          // Set private IP allocation to dynamic
    public_ip_address_id          = azurerm_public_ip.pip[each.key].id // Associate with the corresponding public IP
  }
  depends_on = [azurerm_public_ip.pip, azurerm_subnet.snet]
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = var.environments                         // Create a Linux virtual machine for each environment
  name                = "vm-${each.key}"                         // Name the virtual machine based on the environment key
  location            = var.location                   // Use the location variable for the virtual machine location
  resource_group_name = azurerm_resource_group.rg[each.key].name // Associate with the corresponding resource group
  size                = each.value                               // Set the size of the virtual machine based on the environment value
  admin_username      = var.adminusername                        // Use the admin username variable for the virtual machine
  admin_ssh_key {
    username   = var.adminusername            // Use the admin username variable for the SSH key
    public_key = file(var.ssh_publickey_path) // Read the public key from the specified path
  }
  disable_password_authentication = true // Disable password authentication for security

  os_disk {
    name                 = "osdisk-${each.key}" // Name the OS disk based on the environment key
    caching              = "ReadWrite"          // Set caching to ReadWrite for the OS disk
    storage_account_type = "Standard_LRS"       // Set storage account type to Standard_LRS for the OS disk
  }
  network_interface_ids = [azurerm_network_interface.nic[each.key].id] // Associate with the corresponding network interface


  source_image_reference {
    publisher = "Canonical"        // Set the publisher for the source image reference
    offer     = "ubuntu-24_04-lts" // Set the offer for the source image reference
    sku       = "server"           // Set the SKU for the source image reference
    version   = "latest"           // Set the version for the source image reference
  }
  lifecycle {
    ignore_changes = [size, tags] // Ignore changes to size and tags

  }
}
resource "azurerm_resource_group" "countdemo" {
  count = 2
  name  = "count-rg-${count.index + 1}"

  #count.0-->0
  #count.1-->1
  location = var.location
}



