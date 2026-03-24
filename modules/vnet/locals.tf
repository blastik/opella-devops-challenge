locals {

  subnets = {
    for k, v in var.subnets :
    k => merge(v, {
      delegation        = try(v.delegation, null)
      service_endpoints = try(v.service_endpoints, [])
      nsg_rules         = try(v.nsg_rules, [])
    })
  }

  subnets_with_nsg = {
    for name, subnet in local.subnets : name => subnet
    if length(subnet.nsg_rules) > 0
  }

  nsg_rules_flat = merge([
    for subnet_name, subnet in local.subnets_with_nsg : {
      for rule in subnet.nsg_rules :
      "${subnet_name}_${rule.name}" => merge(rule, { subnet_name = subnet_name })
    }
  ]...)
}