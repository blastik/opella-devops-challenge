# Azure Infrastructure Terraform

This repository provisions a reusable Azure infrastructure baseline for a small web application showcase across development, QA, and production environments. The stack combines networking, storage, app hosting, database, secrets management, monitoring, and secure deployment patterns.

## Architecture

```mermaid
flowchart LR
    User[User] --> App[Azure App Service]
    App --> DB[(Azure Database for MySQL Flexible Server)]
    App --> KV[Azure Key Vault]
    App --> Mon[Azure Monitor]
    VNet[Virtual Network] --> App
    VNet --> DB
    NSG[Network Security Group] --> VNet
    Subnet[Subnet + Private Endpoint] --> DB
```

## What this infrastructure includes
- Resource Group for environment isolation
- Virtual Network, subnet, NSG, public IP, NIC, and Linux VM
- Storage Account for diagnostics and auxiliary workloads
- Azure App Service Plan and Linux Web App with HTTPS-only and TLS 1.2 settings
- Azure Database for MySQL Flexible Server with backup and monitoring support
- Azure Key Vault for secrets storage
- Private endpoint support for the database tier
- Azure Monitor action group, autoscaling, and alerting
- Environment-specific Terraform variable files for dev, qa, and prod
- WordPress browser demo with a public App Service URL in dev

## Deployment flow

```mermaid
flowchart TD
    Dev[Developer] --> GitHub[GitHub Actions]
    GitHub --> Validate[Terraform Validate / Test]
    Validate --> Plan[Terraform Plan]
    Plan --> Apply[Terraform Apply]
    Apply --> Azure[Azure Resources]
```

## Repository layout
- `module/resource-group`: creates the resource group
- `module/network`: creates the VNet, subnet, NSG, public IP, NIC, and Linux VM
- `module/storage-account`: creates the storage account
- `environments/dev.tfvars`: development values
- `environments/prod.tfvars`: production values
- `tests/`: Terraform test suite for module wiring and core resources
- `.github/workflows/`: CI/CD workflows for deployment

## Prerequisites
- Terraform 1.5 or newer
- Azure subscription and service principal credentials
- A valid SSH public key for VM access (recommended)
- A subnet ID for the MySQL private endpoint if private networking is enabled

## GitHub Environment setup
Create three GitHub Environments named `dev`, `qa`, and `prod`.

Recommended environment settings:
- `dev`: no approval required, or a lightweight approval if you want a promotion check
- `qa`: required reviewers enabled
- `prod`: required reviewers enabled with the strictest approval policy

The GitHub Actions workflows expect these secrets to be configured at the repository or GitHub Environment level:
- `AZURE_CLIENT_ID`: application (client) ID of the Azure service principal
- `AZURE_SUBSCRIPTION_ID`: target Azure subscription ID
- `AZURE_TENANT_ID`: Azure Active Directory tenant ID
- `VM_ADMIN_PASSWORD`: strong password used for the Linux VM admin account
- `MYSQL_ADMIN_PASSWORD`: strong password used for the Azure Database for MySQL Flexible Server admin account

These values are used by the deployment workflows to authenticate to Azure and to populate Terraform variables during plan and apply.

OIDC is enabled through `azure/login` and `ARM_USE_OIDC=true`, so a client secret is not required for these workflows.

For OIDC-based deployments, keep the Azure credential set separate per GitHub Environment so `dev`, `qa`, and `prod` can use different identities while still targeting the same Azure subscription.

The same environment separation should be used for destroy operations so each environment can be cleaned up only with its own OIDC-backed identity and approval gate.

## Backend access prerequisite
The GitHub identity used by Terraform must be able to read and write the backend state storage before any `terraform init` runs against the azurerm backend.

At minimum, grant the identity:
- `Storage Blob Data Contributor` on the Terraform backend storage account or the `tfstate` container

If the storage account has network restrictions, also make sure the GitHub runner can reach the blob endpoint.

## Usage
1. Export or configure Azure credentials.
2. Provide sensitive values via `TF_VAR_*` environment variables (recommended) and non-sensitive values via tfvars.
3. Initialize Terraform:
   ```bash
   terraform init
   ```
4. Review the plan:
   ```bash
   export TF_VAR_admin_password='YourStrongPassword123!'
   export TF_VAR_mysql_admin_password='YourStrongMySQLPassword123!'
   export TF_VAR_client_id='<azure-client-id>'
   export TF_VAR_tenant_id='<azure-tenant-id>'
   terraform plan -var-file=environments/dev.tfvars
   ```
5. Apply the configuration:
   ```bash
   terraform apply -var-file=environments/dev.tfvars
   ```

After deployment, use the `webapp_url` output to open the WordPress demo in a browser.

## Security and reliability highlights
- HTTPS-only web app access
- Minimum TLS version 1.2 for the web app
- SSH access can be restricted using `allowed_ssh_cidrs`
- SSH public key authentication is supported
- Key Vault stores sensitive database credentials
- MySQL private endpoint support helps reduce public exposure
- Azure Monitor alerting and autoscaling provide operational visibility and elasticity
- Resource names are environment-scoped so deployments stay isolated even when they target the same subscription

## Testing
The Terraform test suite validates the root module wiring for core infrastructure resources. The current tests cover:
- network module outputs
- storage account wiring
- expected root-module outputs for the deployed baseline

The suite is intentionally lightweight and uses mocked Azure resources so it can run safely without a live subscription.

   
## Just for reference:     
   ![Env Prod](image.png)