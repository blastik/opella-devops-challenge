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
| [azurerm_key_vault.kv](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault) | resource |
| [azurerm_key_vault_access_policy.access_policies](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_access_policy) | resource |
| [azurerm_key_vault_access_policy.managed_identity](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_access_policy) | resource |
| [azurerm_key_vault_secret.secrets](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_policies"></a> [access\_policies](#input\_access\_policies) | (optional) The access policies that should be created for the key vault.<br/>list(object({<br/>    object\_id               = "(required) The object ID of the user, service principal, or security group."<br/>    key\_permissions         = "(optional) The list of key permissions for the access policy."<br/>    secret\_permissions      = "(optional) The list of secret permissions for the access policy."<br/>    certificate\_permissions = "(optional) The list of certificate permissions for the access policy."<br/>})) | <pre>list(object({<br/>    object_id               = string<br/>    key_permissions         = optional(list(string), [])<br/>    secret_permissions      = optional(list(string), [])<br/>    certificate_permissions = optional(list(string), [])<br/>  }))</pre> | `[]` | no |
| <a name="input_create_key_vault"></a> [create\_key\_vault](#input\_create\_key\_vault) | Whether to create the key vault and its child resources. | `bool` | `false` | no |
| <a name="input_create_managed_identity_policy"></a> [create\_managed\_identity\_policy](#input\_create\_managed\_identity\_policy) | Whether to create a default access policy for the current client. | `bool` | `true` | no |
| <a name="input_enabled_for_deployment"></a> [enabled\_for\_deployment](#input\_enabled\_for\_deployment) | Whether the key vault is accessible to Azure virtual machines for deployment. | `bool` | `true` | no |
| <a name="input_enabled_for_disk_encryption"></a> [enabled\_for\_disk\_encryption](#input\_enabled\_for\_disk\_encryption) | Whether the key vault is accessible for Azure Disk Encryption. | `bool` | `true` | no |
| <a name="input_enabled_for_template_deployment"></a> [enabled\_for\_template\_deployment](#input\_enabled\_for\_template\_deployment) | Whether the key vault is accessible to Azure Resource Manager for template deployments. | `bool` | `true` | no |
| <a name="input_key_vault_name"></a> [key\_vault\_name](#input\_key\_vault\_name) | The name of the key vault. | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region where the key vault will be created. | `string` | n/a | yes |
| <a name="input_network_rules"></a> [network\_rules](#input\_network\_rules) | (optional) The network rules that should be applied to the key vault.<br/>object({<br/>    bypass                     = "(optional) The traffic that can bypass the network rules. Possible values include 'AzureServices' and 'None'."<br/>    default\_action             = "(optional) The default action when no network rule matches. Possible values include 'Allow' and 'Deny'."<br/>    ip\_rules                   = "(optional) The list of public IP addresses or CIDR ranges allowed to access the key vault."<br/>    virtual\_network\_subnet\_ids = "(optional) The list of subnet IDs allowed to access the key vault."<br/>}) | <pre>object({<br/>    bypass                     = optional(string, "AzureServices")<br/>    default_action             = optional(string, "Allow")<br/>    ip_rules                   = optional(list(string), [])<br/>    virtual_network_subnet_ids = optional(list(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_purge_protection_enabled"></a> [purge\_protection\_enabled](#input\_purge\_protection\_enabled) | Whether purge protection is enabled for the key vault. | `bool` | `true` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group in which to create the key vault. | `string` | n/a | yes |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | A map of secret names and values to create in the key vault. | `map(string)` | `null` | no |
| <a name="input_sku_name"></a> [sku\_name](#input\_sku\_name) | The SKU name of the key vault. | `string` | `"standard"` | no |
| <a name="input_soft_delete_retention_days"></a> [soft\_delete\_retention\_days](#input\_soft\_delete\_retention\_days) | The number of days to retain deleted key vault items. | `number` | `90` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | A map of tags to assign to the resource. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | The ID of the Key Vault. |
| <a name="output_location"></a> [location](#output\_location) | The Azure region where the Key Vault is created. |
| <a name="output_name"></a> [name](#output\_name) | The name of the Key Vault. |
| <a name="output_resource"></a> [resource](#output\_resource) | The complete Key Vault resource object. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group in which the Key Vault is created. |
| <a name="output_secret_ids"></a> [secret\_ids](#output\_secret\_ids) | Map of secret names to their IDs in the Key Vault. |
| <a name="output_sku_name"></a> [sku\_name](#output\_sku\_name) | The SKU name of the Key Vault. |
| <a name="output_tenant_id"></a> [tenant\_id](#output\_tenant\_id) | The tenant ID of the Key Vault. |
| <a name="output_vault_uri"></a> [vault\_uri](#output\_vault\_uri) | The URI of the Key Vault, used to interact with the vault. |
<!-- END_TF_DOCS -->