# ---------------------------------------------------------------------------
# Root-level variables
# ---------------------------------------------------------------------------

variable "required" {
  description = "Required variables for the virtual network module."
  type = object({
    resource_group_name = string
    vnet_name           = string
    location            = string
    address_space       = list(string)
  })
}

variable "optional" {
  description = "Optional variables for the virtual network, key vault, and VM modules."
  type = object({
    create_resource_group   = optional(bool, false)
    create_key_vault        = optional(bool, false)
    create_vm               = optional(bool, false)
    dns_servers             = optional(list(string), [])
    edge_zone               = optional(string, null)
    flow_timeout_in_minutes = optional(number, 4)
    bgp_community           = optional(string, null)
    ddos_protection_plan = optional(object({
      id      = string
      enabled = bool
    }), null)

    subnets = optional(map(object({
      name                            = string
      address_prefixes                = list(string)
      service_endpoints               = optional(list(string))
      default_outbound_access_enabled = optional(bool, false)
      delegation = optional(list(object({
        name = string
        service_delegation = list(object({
          name    = string
          actions = list(string)
        }))
      })))
    })), {})

    tags = optional(map(string), {})

    key_vault = optional(object({
      key_vault_name                  = optional(string)
      sku_name                        = optional(string, "standard")
      enabled_for_deployment          = optional(bool, true)
      enabled_for_disk_encryption     = optional(bool, true)
      enabled_for_template_deployment = optional(bool, true)
      purge_protection_enabled        = optional(bool, true)
      soft_delete_retention_days      = optional(number, 90)
      access_policies = optional(list(object({
        object_id               = string
        key_permissions         = optional(list(string), [])
        secret_permissions      = optional(list(string), [])
        certificate_permissions = optional(list(string), [])
      })), [])
      network_rules = optional(object({
        bypass                     = optional(string, "AzureServices")
        default_action             = optional(string, "Allow")
        ip_rules                   = optional(list(string), [])
        virtual_network_subnet_ids = optional(list(string), [])
      }), {})
      secrets                        = optional(map(string), null)
      create_managed_identity_policy = optional(bool, true)
    }), {})

    vm = optional(object({
      vm_name              = optional(string)
      subnet_key           = optional(string, "subnet1")
      admin_username       = optional(string, "azureuser")
      admin_ssh_public_key = optional(string)
      admin_ssh_public_key_secret = optional(object({
        name         = string
        key_vault_id = string
      }))
      vm_size                       = optional(string, "Standard_B1s")
      computer_name                 = optional(string)
      zone                          = optional(string)
      enable_public_ip              = optional(bool, false)
      public_ip_allocation_method   = optional(string, "Static")
      public_ip_sku                 = optional(string, "Standard")
      enable_network_security_group = optional(bool, true)
      security_rules = optional(list(object({
        name                                       = string
        priority                                   = number
        direction                                  = string
        access                                     = string
        protocol                                   = string
        source_port_range                          = optional(string, "*")
        source_port_ranges                         = optional(list(string))
        destination_port_range                     = optional(string, "*")
        destination_port_ranges                    = optional(list(string))
        source_address_prefix                      = optional(string, "*")
        source_address_prefixes                    = optional(list(string))
        destination_address_prefix                 = optional(string, "*")
        destination_address_prefixes               = optional(list(string))
        source_application_security_group_ids      = optional(list(string))
        destination_application_security_group_ids = optional(list(string))
        description                                = optional(string)
      })), [])
      accelerated_networking_enabled = optional(bool, false)
      ip_forwarding_enabled          = optional(bool, false)
      private_ip_address_allocation  = optional(string, "Dynamic")
      private_ip_address             = optional(string)
      identity = optional(object({
        type         = optional(string, "SystemAssigned")
        identity_ids = optional(list(string), [])
      }))
      custom_data                          = optional(string)
      boot_diagnostics_storage_account_uri = optional(string)
      encryption_at_host_enabled           = optional(bool, false)
      source_image_reference = optional(object({
        publisher = string
        offer     = string
        sku       = string
        version   = string
        }), {
        publisher = "Canonical"
        offer     = "0001-com-ubuntu-server-jammy"
        sku       = "22_04-lts"
        version   = "latest"
      })
      os_disk = optional(object({
        caching              = optional(string, "ReadWrite")
        storage_account_type = optional(string, "Standard_LRS")
        disk_size_gb         = optional(number)
      }), {})
      data_disks = optional(map(object({
        lun                  = number
        disk_size_gb         = number
        storage_account_type = optional(string, "Standard_LRS")
        caching              = optional(string, "ReadWrite")
        create_option        = optional(string, "Empty")
      })), {})
    }), {})
  })
  default = {}

  validation {
    condition     = length(var.optional.tags) == 0 || alltrue([for tag in ["environment", "project"] : contains(keys(var.optional.tags), tag)])
    error_message = "The optional.tags map must include environment and project when tags are provided."
  }
}
