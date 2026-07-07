locals {
  tags = merge(
    {
      environment         = var.environment
      managed_by          = "terraform"
      project             = "azure-infra-project-1"
      workload            = "webapp-showcase"
      cost_center         = "shared-platform"
      data_classification = "internal"
    },
    var.tags
  )
}
