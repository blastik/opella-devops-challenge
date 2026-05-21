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
| [azurerm_resource_group.rg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_subnet.subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_virtual_network.vnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_space"></a> [address\_space](#input\_address\_space) | The address space of the virtual network. | `list(string)` | n/a | yes |
| <a name="input_bgp_community"></a> [bgp\_community](#input\_bgp\_community) | The BGP community for the virtual network. | `string` | `"12076:20000"` | no |
| <a name="input_create_resource_group"></a> [create\_resource\_group](#input\_create\_resource\_group) | Whether to create a new resource group for the virtual network. If false, an existing resource group will be used. | `bool` | `false` | no |
| <a name="input_ddos_protection_plan"></a> [ddos\_protection\_plan](#input\_ddos\_protection\_plan) | "(optional) A ddos\_protection\_plan block to enable ddos protection."<br/>object({<br/>    id      = "(required) The ID of the DDoS Protection Plan to associate with the virtual network."<br/>    enabled = "(required) Whether the DDoS Protection Plan is enabled for the virtual network."<br/>}) | <pre>object({<br/>    id      = string<br/>    enabled = bool<br/>  })</pre> | `null` | no |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | The list of DNS servers for the virtual network. | `list(string)` | n/a | yes |
| <a name="input_edge_zone"></a> [edge\_zone](#input\_edge\_zone) | The edge zone of the virtual network. | `string` | `null` | no |
| <a name="input_flow_timeout_in_minutes"></a> [flow\_timeout\_in\_minutes](#input\_flow\_timeout\_in\_minutes) | The flow timeout in minutes for the virtual network. | `number` | `5` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region where the virtual network will be created. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group in which to create the virtual network. | `string` | n/a | yes |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | (optional) The virtual network subnets that should be created and added to the Virtual Network<br/>map(object({<br/>    name                            = "(required) The name of the subnet."<br/>    address\_prefixes                = "(required) The address prefixes for the subnet."<br/>    service\_endpoints               = "(optional) The service endpoints to be enabled for the subnet. possible values include: 'Microsoft.Sql', 'Microsoft.Web', 'Microsoft.ServiceBus', 'Microsoft.EventHub', 'Microsoft.Storage', 'Microsoft.KeyVault', 'Microsoft.AppPlatform', 'Microsoft.ContainerRegistry', 'Microsoft.Cache', 'Microsoft.DBforMySQL', 'Microsoft.DBforPostgreSQL', 'Microsoft.DBforMariaDB'."<br/>    default\_outbound\_access\_enabled = "(optional) Whether to enable default outbound access for the subnet. Defaults to false."<br/>    delegation                      = list(object({<br/>        name               = "(required) The name of the delegation."<br/>        service\_delegation = list(object({<br/>            name    = "(required) The name of the service delegation. possible values include: 'Microsoft.Sql/servers', 'Microsoft.Web/serverFarms', 'Microsoft.ServiceBus/namespaces', 'Microsoft.EventHub/namespaces', 'Microsoft.Storage/storageAccounts', 'Microsoft.KeyVault/vaults', 'Microsoft.AppPlatform/Spring', 'Microsoft.ContainerRegistry/registries', 'Microsoft.Cache/Redis', 'Microsoft.DBforMySQL/servers', 'Microsoft.DBforPostgreSQL/servers', 'Microsoft.DBforMariaDB/servers'."<br/>            actions         = "(required) The actions for the service delegation. this list is specified to the service to delegate to the subnet. possible values include: 'Microsoft.Network/networkInterfaces/*', 'Microsoft.Network/virtualNetworkGateways/*', 'Microsoft.Network/virtualNetworks/subnets/join/action', 'Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action', 'Microsoft.Network/virtualNetworks/subnets/prepareDelegation/action'."<br/>        }))<br/>    }))<br/>})) | <pre>map(object({<br/>    name                            = string<br/>    address_prefixes                = list(string)<br/>    service_endpoints               = optional(list(string))<br/>    default_outbound_access_enabled = optional(bool, false)<br/>    delegation = optional(list(object({<br/>      name = string<br/>      service_delegation = list(object({<br/>        name    = string<br/>        actions = list(string)<br/>      }))<br/>    })))<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to assign to the resource. | `map(string)` | `{}` | no |
| <a name="input_vnet_name"></a> [vnet\_name](#input\_vnet\_name) | The name of the virtual network. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | The ID of the virtual network. |
| <a name="output_location"></a> [location](#output\_location) | The location of the virtual network. |
| <a name="output_map_subnet_ids"></a> [map\_subnet\_ids](#output\_map\_subnet\_ids) | A map of subnet names to their corresponding IDs. |
| <a name="output_name"></a> [name](#output\_name) | The name of the virtual network. |
| <a name="output_resource"></a> [resource](#output\_resource) | The complete virtual network resource object. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group in which the virtual network is created. |
| <a name="output_subnet"></a> [subnet](#output\_subnet) | The subnets created within the virtual network. |
| <a name="output_subnet_ids_by_key"></a> [subnet\_ids\_by\_key](#output\_subnet\_ids\_by\_key) | A map of subnet keys to their corresponding IDs, names, and address prefixes. |
| <a name="output_subnets_with_default_outbound_access_enabled"></a> [subnets\_with\_default\_outbound\_access\_enabled](#output\_subnets\_with\_default\_outbound\_access\_enabled) | A list of subnet names that have default outbound access enabled. |
| <a name="output_subnets_with_service_endpoints"></a> [subnets\_with\_service\_endpoints](#output\_subnets\_with\_service\_endpoints) | A list of subnet names that have service endpoints configured. |
| <a name="output_vnet"></a> [vnet](#output\_vnet) | The virtual network resource created in Azure. |
<!-- END_TF_DOCS -->