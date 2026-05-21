<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.33.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 4.33.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_linux_virtual_machine.vm](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine) | resource |
| [azurerm_managed_disk.data_disks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/managed_disk) | resource |
| [azurerm_network_interface.nic](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface) | resource |
| [azurerm_network_interface_security_group_association.nic_nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface_security_group_association) | resource |
| [azurerm_network_security_group.nsg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group) | resource |
| [azurerm_network_security_rule.rules](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule) | resource |
| [azurerm_public_ip.pip](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip) | resource |
| [azurerm_virtual_machine_data_disk_attachment.data_disks](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_machine_data_disk_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_accelerated_networking_enabled"></a> [accelerated\_networking\_enabled](#input\_accelerated\_networking\_enabled) | Whether accelerated networking is enabled for the network interface. | `bool` | `false` | no |
| <a name="input_admin_ssh_public_key"></a> [admin\_ssh\_public\_key](#input\_admin\_ssh\_public\_key) | The SSH public key used to access the Linux virtual machine. | `string` | `null` | no |
| <a name="input_admin_ssh_public_key_secret"></a> [admin\_ssh\_public\_key\_secret](#input\_admin\_ssh\_public\_key\_secret) | (optional) An existing Key Vault secret that contains the SSH public key used to access the Linux virtual machine.<br/>object({<br/>    name         = "(required) The name of the Key Vault secret."<br/>    key\_vault\_id = "(required) The ID of the existing Key Vault."<br/>}) | <pre>object({<br/>    name         = string<br/>    key_vault_id = string<br/>  })</pre> | `null` | no |
| <a name="input_admin_username"></a> [admin\_username](#input\_admin\_username) | The admin username for the Linux virtual machine. | `string` | `"azureuser"` | no |
| <a name="input_boot_diagnostics_storage_account_uri"></a> [boot\_diagnostics\_storage\_account\_uri](#input\_boot\_diagnostics\_storage\_account\_uri) | The storage account URI for boot diagnostics. If null, Azure managed boot diagnostics are used. | `string` | `null` | no |
| <a name="input_computer_name"></a> [computer\_name](#input\_computer\_name) | The computer name assigned inside the Linux virtual machine. | `string` | `null` | no |
| <a name="input_create_vm"></a> [create\_vm](#input\_create\_vm) | Whether to create the Linux virtual machine and its network interface. | `bool` | `false` | no |
| <a name="input_custom_data"></a> [custom\_data](#input\_custom\_data) | The custom cloud-init data for the Linux virtual machine. The module base64 encodes this value. | `string` | `null` | no |
| <a name="input_data_disks"></a> [data\_disks](#input\_data\_disks) | (optional) The managed data disks that should be created and attached to the Linux virtual machine.<br/>map(object({<br/>    lun                  = "(required) The logical unit number for the data disk."<br/>    disk\_size\_gb         = "(required) The size of the data disk in GB."<br/>    storage\_account\_type = "(optional) The storage account type for the data disk."<br/>    caching              = "(optional) The caching type for the data disk attachment."<br/>    create\_option        = "(optional) The create option for the data disk attachment."<br/>})) | <pre>map(object({<br/>    lun                  = number<br/>    disk_size_gb         = number<br/>    storage_account_type = optional(string, "Standard_LRS")<br/>    caching              = optional(string, "ReadWrite")<br/>    create_option        = optional(string, "Empty")<br/>  }))</pre> | `{}` | no |
| <a name="input_enable_network_security_group"></a> [enable\_network\_security\_group](#input\_enable\_network\_security\_group) | Whether to create and associate a network security group with the network interface. | `bool` | `true` | no |
| <a name="input_enable_public_ip"></a> [enable\_public\_ip](#input\_enable\_public\_ip) | Whether to create and attach a public IP address to the network interface. | `bool` | `false` | no |
| <a name="input_encryption_at_host_enabled"></a> [encryption\_at\_host\_enabled](#input\_encryption\_at\_host\_enabled) | Whether host-based encryption is enabled for the Linux virtual machine. | `bool` | `false` | no |
| <a name="input_identity"></a> [identity](#input\_identity) | (optional) The managed identity configuration for the Linux virtual machine.<br/>object({<br/>    type         = "(optional) The identity type. Possible values include 'SystemAssigned', 'UserAssigned', and 'SystemAssigned, UserAssigned'."<br/>    identity\_ids = "(optional) The user assigned identity IDs."<br/>}) | <pre>object({<br/>    type         = optional(string, "SystemAssigned")<br/>    identity_ids = optional(list(string), [])<br/>  })</pre> | `null` | no |
| <a name="input_ip_forwarding_enabled"></a> [ip\_forwarding\_enabled](#input\_ip\_forwarding\_enabled) | Whether IP forwarding is enabled for the network interface. | `bool` | `false` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region where the Linux virtual machine will be created. | `string` | n/a | yes |
| <a name="input_os_disk"></a> [os\_disk](#input\_os\_disk) | (optional) The operating system disk configuration for the Linux virtual machine.<br/>object({<br/>    caching              = "(optional) The caching type for the OS disk."<br/>    storage\_account\_type = "(optional) The storage account type for the OS disk."<br/>    disk\_size\_gb         = "(optional) The size of the OS disk in GB."<br/>}) | <pre>object({<br/>    caching              = optional(string, "ReadWrite")<br/>    storage_account_type = optional(string, "Standard_LRS")<br/>    disk_size_gb         = optional(number)<br/>  })</pre> | `{}` | no |
| <a name="input_private_ip_address"></a> [private\_ip\_address](#input\_private\_ip\_address) | The static private IP address for the network interface. | `string` | `null` | no |
| <a name="input_private_ip_address_allocation"></a> [private\_ip\_address\_allocation](#input\_private\_ip\_address\_allocation) | The private IP address allocation method for the network interface. | `string` | `"Dynamic"` | no |
| <a name="input_public_ip_allocation_method"></a> [public\_ip\_allocation\_method](#input\_public\_ip\_allocation\_method) | The allocation method for the public IP address. | `string` | `"Static"` | no |
| <a name="input_public_ip_sku"></a> [public\_ip\_sku](#input\_public\_ip\_sku) | The SKU of the public IP address. | `string` | `"Standard"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group in which to create the Linux virtual machine. | `string` | n/a | yes |
| <a name="input_security_rules"></a> [security\_rules](#input\_security\_rules) | (optional) The network security rules that should be added to the VM network security group.<br/>list(object({<br/>    name        = "(required) The name of the security rule."<br/>    priority    = "(required) The priority of the security rule."<br/>    direction   = "(required) The direction of the security rule. Possible values include 'Inbound' and 'Outbound'."<br/>    access      = "(required) Whether network traffic is allowed or denied. Possible values include 'Allow' and 'Deny'."<br/>    protocol    = "(required) The network protocol. Possible values include 'Tcp', 'Udp', 'Icmp', 'Esp', 'Ah', and '*'."<br/>})) | <pre>list(object({<br/>    name                                       = string<br/>    priority                                   = number<br/>    direction                                  = string<br/>    access                                     = string<br/>    protocol                                   = string<br/>    source_port_range                          = optional(string, "*")<br/>    source_port_ranges                         = optional(list(string))<br/>    destination_port_range                     = optional(string, "*")<br/>    destination_port_ranges                    = optional(list(string))<br/>    source_address_prefix                      = optional(string, "*")<br/>    source_address_prefixes                    = optional(list(string))<br/>    destination_address_prefix                 = optional(string, "*")<br/>    destination_address_prefixes               = optional(list(string))<br/>    source_application_security_group_ids      = optional(list(string))<br/>    destination_application_security_group_ids = optional(list(string))<br/>    description                                = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_source_image_reference"></a> [source\_image\_reference](#input\_source\_image\_reference) | (optional) The source image reference for the Linux virtual machine.<br/>object({<br/>    publisher = "(required) The publisher of the image."<br/>    offer     = "(required) The offer of the image."<br/>    sku       = "(required) The SKU of the image."<br/>    version   = "(required) The version of the image."<br/>}) | <pre>object({<br/>    publisher = string<br/>    offer     = string<br/>    sku       = string<br/>    version   = string<br/>  })</pre> | <pre>{<br/>  "offer": "0001-com-ubuntu-server-jammy",<br/>  "publisher": "Canonical",<br/>  "sku": "22_04-lts",<br/>  "version": "latest"<br/>}</pre> | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | The ID of the subnet where the Linux virtual machine network interface will be created. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to assign to the resource. | `map(string)` | `{}` | no |
| <a name="input_vm_name"></a> [vm\_name](#input\_vm\_name) | The name of the Linux virtual machine. | `string` | `null` | no |
| <a name="input_vm_size"></a> [vm\_size](#input\_vm\_size) | The size of the Linux virtual machine. | `string` | `"Standard_B1s"` | no |
| <a name="input_zone"></a> [zone](#input\_zone) | The availability zone for the Linux virtual machine. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_data_disk_ids"></a> [data\_disk\_ids](#output\_data\_disk\_ids) | A map of data disk keys to managed disk IDs. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the Linux virtual machine. |
| <a name="output_name"></a> [name](#output\_name) | The name of the Linux virtual machine. |
| <a name="output_network_interface_id"></a> [network\_interface\_id](#output\_network\_interface\_id) | The ID of the Linux virtual machine network interface. |
| <a name="output_network_security_group_id"></a> [network\_security\_group\_id](#output\_network\_security\_group\_id) | The ID of the network security group associated with the Linux virtual machine network interface. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | The principal ID of the Linux virtual machine managed identity. |
| <a name="output_private_ip_address"></a> [private\_ip\_address](#output\_private\_ip\_address) | The private IP address of the Linux virtual machine network interface. |
| <a name="output_public_ip_address"></a> [public\_ip\_address](#output\_public\_ip\_address) | The public IP address of the Linux virtual machine. Returns null when public IP creation is disabled. |
<!-- END_TF_DOCS -->