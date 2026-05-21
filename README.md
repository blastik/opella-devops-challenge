# Azure Infrastructure Modules

A comprehensive Terraform module for provisioning Azure infrastructure: Virtual Networks with subnets, service endpoints, and delegations, plus optional Azure Key Vault and Linux Virtual Machine resources — all configurable and secured through a single interface.

## Table of Contents

- [Module Overview](#module-overview)
- [Requirements](#requirements)
- [Modules](#modules)
- [Inputs](#inputs)
- [Outputs](#outputs)
- [Usage](#usage)
- [Environment-Specific Usage](#environment-specific-usage)
- [Remote State](#remote-state)
- [Documentation Automation](#documentation-automation)
- [Tests](#tests)
- [Security Controls](#security-controls)
- [Policies & Best Practices](#policies--best-practices)
- [Examples](#examples)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Module Overview

This module provides a flexible and scalable way to deploy Azure infrastructure with the following capabilities:

- **Virtual Network Creation**: Deploy vNets with configurable address spaces
- **Subnet Management**: Create multiple subnets with custom configurations
- **Service Endpoints**: Enable service endpoints for Azure services
- **Service Delegation**: Configure service delegations for specialized services
- **Resource Grouping**: Optional automatic resource group creation
- **DDoS Protection**: Integrate with Azure DDoS Protection plans
- **DNS Configuration**: Custom DNS server configuration
- **Azure Key Vault** (optional): Provision a Key Vault with secrets, access policies, network rules, soft-delete, and purge protection — gated by `optional.create_key_vault`
- **Linux Virtual Machine** (optional): Provision a Linux VM with an attached NSG, public IP, SSH access (inline key or via Key Vault secret), managed identity, data disks, and encryption at host — gated by `optional.create_vm`
- **Tagging**: Apply consistent tags across all resources

---

## Inputs

### Required Variables

| Variable | Type | Description |
|----------|------|-------------|
| `resource_group_name` | `string` | The name of the resource group in which to create the virtual network |
| `vnet_name` | `string` | The name of the virtual network |
| `location` | `string` | The Azure region where the virtual network will be created |
| `address_space` | `list(string)` | The address space(s) of the virtual network (e.g., `["10.0.0.0/16"]`) |

### Optional Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `create_resource_group` | `bool` | `false` | Whether to create a new resource group for the virtual network |
| `dns_servers` | `list(string)` | `[]` | List of IP addresses of DNS servers for the virtual network |
| `edge_zone` | `string` | `null` | Specifies the Edge Zone within the Azure Region where the Virtual Network should exist |
| `flow_timeout_in_minutes` | `number` | `4` | The flow timeout in minutes for the Virtual Network |
| `bgp_community` | `string` | `"12076:20000"` | The BGP community value for the virtual network |
| `ddos_protection_plan` | `object` | `null` | DDoS protection plan configuration with `id` and `enabled` properties |
| `tags` | `map(string)` | `{}` | A mapping of tags to assign to the resources |
| `subnets` | `map(object)` | `{}` | Map of subnets to create within the virtual network |

### Subnet Configuration

Each subnet in the `subnets` map can include:

```hcl
subnets = {
  subnet_key = {
    name                            = "subnet-name"
    address_prefixes                = ["10.0.1.0/24"]
    service_endpoints               = optional(list(string))  # Optional: ["Microsoft.Storage", "Microsoft.Sql"]
    default_outbound_access_enabled = optional(bool, false)   # Optional: Enable/disable default outbound access
    delegation                      = optional(list(object))  # Optional: Service delegations
  }
}
```

#### Service Endpoints Options
- `Microsoft.Sql` - SQL Database
- `Microsoft.Web` - App Service
- `Microsoft.ServiceBus` - Service Bus
- `Microsoft.EventHub` - Event Hubs
- `Microsoft.Storage` - Storage Accounts
- `Microsoft.KeyVault` - Key Vault
- `Microsoft.AppPlatform` - Spring Cloud
- `Microsoft.ContainerRegistry` - Container Registry
- `Microsoft.Cache` - Azure Cache for Redis
- `Microsoft.DBforMySQL` - MySQL Database
- `Microsoft.DBforPostgreSQL` - PostgreSQL Database
- `Microsoft.DBforMariaDB` - MariaDB

---

## Outputs

| Output | Type | Description |
|--------|------|-------------|
| `vnet` | `object` | The complete virtual network resource created in Azure |
| `id` | `string` | The ID of the virtual network |
| `name` | `string` | The name of the virtual network |
| `location` | `string` | The location of the virtual network |
| `resource_group_name` | `string` | The name of the resource group in which the virtual network is created |
| `resource` | `object` (sensitive) | The complete virtual network resource object with all properties |
| `subnet` | `object` | The subnets created within the virtual network |
| `subnet_ids_by_key` | `map(object)` | A map of subnet keys to their IDs, names, and address prefixes |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.33 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_azure_key_vault"></a> [azure\_key\_vault](#module\_azure\_key\_vault) | ./modules/key_vault | n/a |
| <a name="module_azure_vnet"></a> [azure\_vnet](#module\_azure\_vnet) | ./modules/azure_vnet | n/a |
| <a name="module_linux_vm"></a> [linux\_vm](#module\_linux\_vm) | ./modules/linux_vm | n/a |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_optional"></a> [optional](#input\_optional) | Optional variables for the virtual network, key vault, and virtual machine modules | <pre>object({<br/>    create_resource_group   = optional(bool, false)<br/>    create_key_vault        = optional(bool, false)<br/>    create_vm               = optional(bool, false)<br/>    dns_servers             = optional(list(string), [])<br/>    edge_zone               = optional(string, null)<br/>    flow_timeout_in_minutes = optional(number, 4)<br/>    bgp_community           = optional(string, null)<br/>    ddos_protection_plan = optional(object({<br/>      id      = string<br/>      enabled = bool<br/>    }), null)<br/>    subnets = optional(map(object({<br/>      name                            = string<br/>      address_prefixes                = list(string)<br/>      service_endpoints               = optional(list(string))<br/>      default_outbound_access_enabled = optional(bool, false)<br/>      delegation = optional(list(object({<br/>        name = string<br/>        service_delegation = list(object({<br/>          name    = string<br/>          actions = list(string)<br/>        }))<br/>      })))<br/>    })), {})<br/>    tags = optional(map(string), {})<br/>    key_vault = optional(object({<br/>      key_vault_name                  = optional(string)<br/>      sku_name                        = optional(string, "standard")<br/>      enabled_for_deployment          = optional(bool, true)<br/>      enabled_for_disk_encryption     = optional(bool, true)<br/>      enabled_for_template_deployment = optional(bool, true)<br/>      purge_protection_enabled        = optional(bool, true)<br/>      soft_delete_retention_days      = optional(number, 90)<br/>      access_policies = optional(list(object({<br/>        object_id               = string<br/>        key_permissions         = optional(list(string), [])<br/>        secret_permissions      = optional(list(string), [])<br/>        certificate_permissions = optional(list(string), [])<br/>      })), [])<br/>      network_rules = optional(object({<br/>        bypass                     = optional(string, "AzureServices")<br/>        default_action             = optional(string, "Allow")<br/>        ip_rules                   = optional(list(string), [])<br/>        virtual_network_subnet_ids = optional(list(string), [])<br/>      }), {})<br/>      secrets                        = optional(map(string), null)<br/>      create_managed_identity_policy = optional(bool, true)<br/>    }), {})<br/>    vm = optional(object({<br/>      vm_name              = optional(string)<br/>      subnet_key           = optional(string, "subnet1")<br/>      admin_username       = optional(string, "azureuser")<br/>      admin_ssh_public_key = optional(string)<br/>      admin_ssh_public_key_secret = optional(object({<br/>        name         = string<br/>        key_vault_id = string<br/>      }))<br/>      vm_size                       = optional(string, "Standard_B1s")<br/>      computer_name                 = optional(string)<br/>      zone                          = optional(string)<br/>      enable_public_ip              = optional(bool, false)<br/>      public_ip_allocation_method   = optional(string, "Static")<br/>      public_ip_sku                 = optional(string, "Standard")<br/>      enable_network_security_group = optional(bool, true)<br/>      security_rules = optional(list(object({<br/>        name                                       = string<br/>        priority                                   = number<br/>        direction                                  = string<br/>        access                                     = string<br/>        protocol                                   = string<br/>        source_port_range                          = optional(string, "*")<br/>        source_port_ranges                         = optional(list(string))<br/>        destination_port_range                     = optional(string, "*")<br/>        destination_port_ranges                    = optional(list(string))<br/>        source_address_prefix                      = optional(string, "*")<br/>        source_address_prefixes                    = optional(list(string))<br/>        destination_address_prefix                 = optional(string, "*")<br/>        destination_address_prefixes               = optional(list(string))<br/>        source_application_security_group_ids      = optional(list(string))<br/>        destination_application_security_group_ids = optional(list(string))<br/>        description                                = optional(string)<br/>      })), [])<br/>      accelerated_networking_enabled = optional(bool, false)<br/>      ip_forwarding_enabled          = optional(bool, false)<br/>      private_ip_address_allocation  = optional(string, "Dynamic")<br/>      private_ip_address             = optional(string)<br/>      identity = optional(object({<br/>        type         = optional(string, "SystemAssigned")<br/>        identity_ids = optional(list(string), [])<br/>      }))<br/>      custom_data                          = optional(string)<br/>      boot_diagnostics_storage_account_uri = optional(string)<br/>      encryption_at_host_enabled           = optional(bool, false)<br/>      source_image_reference = optional(object({<br/>        publisher = string<br/>        offer     = string<br/>        sku       = string<br/>        version   = string<br/>        }), {<br/>        publisher = "Canonical"<br/>        offer     = "0001-com-ubuntu-server-jammy"<br/>        sku       = "22_04-lts"<br/>        version   = "latest"<br/>      })<br/>      os_disk = optional(object({<br/>        caching              = optional(string, "ReadWrite")<br/>        storage_account_type = optional(string, "Standard_LRS")<br/>        disk_size_gb         = optional(number)<br/>      }), {})<br/>      data_disks = optional(map(object({<br/>        lun                  = number<br/>        disk_size_gb         = number<br/>        storage_account_type = optional(string, "Standard_LRS")<br/>        caching              = optional(string, "ReadWrite")<br/>        create_option        = optional(string, "Empty")<br/>      })), {})<br/>    }), {})<br/>  })</pre> | `{}` | no |
| <a name="input_required"></a> [required](#input\_required) | Required variables for the virtual network module | <pre>object({<br/>    resource_group_name = string<br/>    vnet_name           = string<br/>    location            = string<br/>    address_space       = list(string)<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_key_vault_id"></a> [key\_vault\_id](#output\_key\_vault\_id) | The ID of the key vault. Returns null when key vault creation is disabled. |
| <a name="output_key_vault_name"></a> [key\_vault\_name](#output\_key\_vault\_name) | The name of the key vault. Returns null when key vault creation is disabled. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group used by the deployment. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | A map of subnet names to their corresponding IDs. |
| <a name="output_vm_data_disk_ids"></a> [vm\_data\_disk\_ids](#output\_vm\_data\_disk\_ids) | A map of VM data disk keys to managed disk IDs. |
| <a name="output_vm_id"></a> [vm\_id](#output\_vm\_id) | The ID of the Linux virtual machine. Returns null when VM creation is disabled. |
| <a name="output_vm_name"></a> [vm\_name](#output\_vm\_name) | The name of the Linux virtual machine. Returns null when VM creation is disabled. |
| <a name="output_vm_network_security_group_id"></a> [vm\_network\_security\_group\_id](#output\_vm\_network\_security\_group\_id) | The ID of the VM network security group. Returns null when NSG creation is disabled. |
| <a name="output_vm_private_ip_address"></a> [vm\_private\_ip\_address](#output\_vm\_private\_ip\_address) | The private IP address of the Linux virtual machine. Returns null when VM creation is disabled. |
| <a name="output_vm_public_ip_address"></a> [vm\_public\_ip\_address](#output\_vm\_public\_ip\_address) | The public IP address of the Linux virtual machine. Returns null when public IP creation is disabled. |
| <a name="output_vnet_id"></a> [vnet\_id](#output\_vnet\_id) | The ID of the virtual network. |
| <a name="output_vnet_name"></a> [vnet\_name](#output\_vnet\_name) | The name of the virtual network. |
<!-- END_TF_DOCS -->

---

## Usage

### Basic Usage

```hcl
module "azure_vnet" {
  source = "./modules/azure_vnet"

  required = {
    resource_group_name = "rg-dev-vnet"
    vnet_name           = "dev-vnet"
    location            = "eastus"
    address_space       = ["10.0.0.0/16"]
  }

  optional = {
    create_resource_group = false
    create_key_vault      = true
    create_vm             = true
    dns_servers           = ["10.0.0.4"]
    subnets = {
      subnet1 = {
        name              = "dev-subnet-1"
        address_prefixes  = ["10.0.1.0/24"]
        service_endpoints = ["Microsoft.Storage"]
      }
      subnet2 = {
        name             = "dev-subnet-2"
        address_prefixes = ["10.0.2.0/24"]
      }
    }
    tags = {
      environment = "dev"
      project     = "azure_vnet_module"
    }
    key_vault = {
      key_vault_name             = "kv-dev-opella-001"
      sku_name                   = "standard"
      purge_protection_enabled   = false
      soft_delete_retention_days = 7
      network_rules = {
        bypass         = "AzureServices"
        default_action = "Allow"
      }
    }
    vm = {
      vm_name              = "vm-dev-eastus-001"
      subnet_key           = "subnet1"
      admin_username       = "azureuser"
      admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAWkadxpRRLuGcdY2mjQ5ZY1Av5FXK+Hl9Hp5NUM1shM dev@example.com"
      vm_size              = "Standard_B1s"
    }
  }
}
```

To avoid storing the SSH public key in tfvars, store the public key in an
existing Key Vault secret and use this VM configuration instead:

```hcl
vm = {
  vm_name        = "vm-dev-eastus-001"
  subnet_key     = "subnet1"
  admin_username = "azureuser"
  admin_ssh_public_key_secret = {
    name         = "vm-admin-ssh-public-key"
    key_vault_id = "/subscriptions/<subscription-id>/resourceGroups/<resource-group>/providers/Microsoft.KeyVault/vaults/<vault-name>"
  }
  vm_size = "Standard_B1s"
}
```

### Environment-Specific Usage

Deploy using different tfvars files for different environments:

```bash
# Development
terraform plan -var-file=environment/dev.tfvars

# Pre-Production
terraform plan -var-file=environment/preprod.tfvars

# Production
terraform plan -var-file=environment/prod.tfvars
```

Key Vault names are globally unique in Azure. Before applying, replace the
sample `key_vault_name` values in the environment tfvars files with names that
are unique in your tenant/subscription context.

The sample VM is private-only and uses a placeholder SSH public key for
planning. Before applying, replace `admin_ssh_public_key` with your own public
key or switch to `admin_ssh_public_key_secret`.

### Remote State

Use Azure Storage for shared remote state when deploying from GitHub Actions or
from multiple workstations. Copy `backend.tf.example` to `backend.tf`, update the
storage account details, and use a different backend `key` per environment such
as `dev/terraform.tfstate`, `preprod/terraform.tfstate`, and
`prod/terraform.tfstate`.

### Documentation Automation

The pipeline runs `terraform-docs` using `.terraform-docs.yml` and checks that
the generated module documentation in this README is current.

### Tests

Run the built-in Terraform tests with:

```bash
terraform test
```

---

## Security Controls

### 1. **Network Segmentation**
- Use subnets to isolate resources by function and security level
- Implement separate subnets for different tiers (web, app, database)
- Example:
  ```hcl
  subnets = {
    web_tier = {
      name             = "web-subnet"
      address_prefixes = ["10.0.1.0/24"]
    }
    app_tier = {
      name             = "app-subnet"
      address_prefixes = ["10.0.2.0/24"]
    }
    db_tier = {
      name             = "db-subnet"
      address_prefixes = ["10.0.3.0/24"]
    }
  }
  ```

### 2. **Network Security Groups (NSGs)**
- Apply NSGs to subnets to control inbound/outbound traffic
- Use the principle of least privilege
- Restrict traffic to only required ports and protocols

### 3. **Service Endpoints**
- Enable service endpoints to restrict access to Azure services
- Example for Storage and SQL:
  ```hcl
  subnets = {
    app_subnet = {
      name              = "app-subnet"
      address_prefixes  = ["10.0.2.0/24"]
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
    }
  }
  ```

### 4. **DDoS Protection**
- Enable DDoS Protection Standard for high-security environments
- Example:
  ```hcl
  optional = {
    ddos_protection_plan = {
      id      = azurerm_network_ddos_protection_plan.example.id
      enabled = true
    }
  }
  ```

### 5. **DNS Security**
- Use custom DNS servers for enhanced control
- Implement DNS filtering and logging
- Example:
  ```hcl
  optional = {
    dns_servers = ["168.63.129.16", "8.8.8.8"]  # Azure DNS + Google DNS
  }
  ```

### 6. **Service Delegation**
- Restrict subnet usage to specific Azure services
- Example for App Service:
  ```hcl
  subnets = {
    app_service_subnet = {
      name              = "app-service-subnet"
      address_prefixes  = ["10.0.4.0/24"]
      delegation = [{
        name = "delegation"
        service_delegation = [{
          name    = "Microsoft.Web/serverFarms"
          actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
        }]
      }]
    }
  }
  ```

### 7. **Resource Tagging**
- Implement comprehensive tagging strategy for cost allocation and security tracking
- Example:
  ```hcl
  tags = {
    environment      = "production"
    project          = "core-infrastructure"
    cost_center      = "engineering"
    compliance       = "pci-dss"
    data_sensitivity = "confidential"
    owner            = "network-team"
  }
  ```

### 8. **Outbound Access Control**
- Disable default outbound access when using service delegations
- Example:
  ```hcl
  subnets = {
    restricted_subnet = {
      name                            = "restricted-subnet"
      address_prefixes                = ["10.0.5.0/24"]
      default_outbound_access_enabled = false
    }
  }
  ```

---

## Policies & Best Practices

### 1. **Network Design Best Practices**
- **CIDR Planning**: Use appropriate subnet sizes (e.g., /24, /25, /26) based on resource requirements
- **Non-overlapping Address Spaces**: Ensure vNets don't overlap if peering is planned
- **Future Expansion**: Reserve address space for future growth (typically 20-30% unused capacity)

### 2. **Compliance & Governance**
- **Azure Policy**: Enforce network configurations through Azure Policy
  - Enforce allowed service endpoints
  - Require NSG rules
  - Mandate specific tags
  - Enforce specific regions

- **Role-Based Access Control (RBAC)**: Implement least privilege access
  - Network Contributor role for network operations
  - Reader role for auditing and monitoring

### 3. **Monitoring & Logging**
- **Enable Virtual Network Flow Logs**: Monitor traffic patterns
- **NSG Flow Logs**: Capture allowed/denied traffic
- **Azure Network Watcher**: Monitor network health and performance
- **Log Analytics**: Centralize and analyze network logs

### 4. **Access Control**
- **Disable Public IP Assignment**: Restrict public exposure
- **Private Endpoints**: Use private endpoints to access Azure services privately
- **Firewall Rules**: Implement application-level firewall rules

### 5. **Data Protection**
- **Encryption in Transit**: Enable encryption for data traveling through the network
- **Private Link Services**: Use private connectivity for Azure services
- **VPN Gateway**: Use VPN for secure remote access

### 6. **Backup & Disaster Recovery**
- **Backup Network Configurations**: Store network diagrams and configs in version control
- **Multi-Region Redundancy**: For critical environments, replicate vNets across regions
- **Traffic Manager**: Distribute traffic across multiple regions

### 7. **Documentation**
- **Network Diagram**: Maintain updated network architecture diagrams
- **IP Address Management (IPAM)**: Document IP ranges and assignments
- **Change Log**: Track network modifications and approvals

### 8. **Naming Conventions**
Implement consistent naming conventions:
```
vnet-{environment}-{region}-{purpose}
subnet-{tier}-{environment}-{region}
rg-{environment}-{purpose}
```

Example:
```
vnet-prod-eastus-core
subnet-web-prod-eastus
rg-prod-networking
```

### 9. **Cost Optimization**
- **Remove Unused VNets**: Delete vNets that are no longer in use
- **Consolidate Subnets**: Combine underutilized subnets where possible
- **Monitor Data Transfer Costs**: Track egress data transfer

### 10. **Automation & Infrastructure as Code**
- **Version Control**: Store all Terraform code in Git
- **Automated Testing**: Use Terraform validation and linting
- **CI/CD Pipeline**: Automate testing and deployment
- **State Management**: Use remote state (Azure Storage or Terraform Cloud)

---

## Examples

### Production Environment with High Security

```hcl
module "azure_vnet_prod" {
  source = "./modules/azure_vnet"

  required = {
    resource_group_name = "rg-prod-vnet"
    vnet_name           = "vnet-prod-eastus"
    location            = "eastus"
    address_space       = ["10.0.0.0/16"]
  }

  optional = {
    create_resource_group = false
    dns_servers           = ["168.63.129.16"]  # Azure DNS
    ddos_protection_plan = {
      id      = azurerm_network_ddos_protection_plan.prod.id
      enabled = true
    }
    flow_timeout_in_minutes = 6
    subnets = {
      web_tier = {
        name              = "subnet-web-prod"
        address_prefixes  = ["10.0.1.0/24"]
        service_endpoints = ["Microsoft.KeyVault", "Microsoft.Storage"]
      }
      app_tier = {
        name             = "subnet-app-prod"
        address_prefixes = ["10.0.2.0/24"]
      }
      db_tier = {
        name             = "subnet-db-prod"
        address_prefixes = ["10.0.3.0/24"]
        service_endpoints = ["Microsoft.Sql"]
      }
    }
    tags = {
      environment      = "production"
      compliance       = "pci-dss"
      data_sensitivity = "confidential"
      owner            = "platform-engineering"
      cost_center      = "infrastructure"
    }
  }
}
```

### Development Environment

```hcl
module "azure_vnet_dev" {
  source = "./modules/azure_vnet"

  required = {
    resource_group_name = "rg-dev-vnet"
    vnet_name           = "vnet-dev-eastus"
    location            = "eastus"
    address_space       = ["10.100.0.0/16"]
  }

  optional = {
    dns_servers = ["10.100.0.4"]
    subnets = {
      general = {
        name             = "subnet-dev"
        address_prefixes = ["10.100.1.0/24"]
      }
    }
    tags = {
      environment = "development"
      owner       = "dev-team"
    }
  }
}
```

---

## Troubleshooting

### Common Issues

1. **Address Space Conflicts**: Ensure address spaces don't overlap with existing vNets
2. **Service Endpoint Failures**: Verify the service endpoint is available in your region
3. **Subnet Creation Failures**: Check that subnet address prefix is within vNet address space
4. **DNS Resolution Issues**: Verify DNS server IP addresses are correct and accessible

### Support & Contribution

For issues, questions, or contributions, please refer to the project's GitHub repository.

---

## License

This module is provided as-is for use in infrastructure automation projects.

---

**Last Updated**: May 21, 2026
