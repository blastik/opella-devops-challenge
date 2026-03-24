package test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestVnetModule(t *testing.T) {
	t.Parallel()

	// Ensure Azure credentials are available before running.
	requireEnvVars(t, "ARM_SUBSCRIPTION_ID", "ARM_TENANT_ID")

	// Compute absolute path to the fixture directory
	fixtureDir, err := filepath.Abs("./fixture")
	if err != nil {
		t.Fatalf("Failed to get absolute path to fixture: %v", err)
	}

	terraformOptions := &terraform.Options{
		TerraformDir: fixtureDir,
		VarFiles:     []string{"terraform.tfvars"},
	}

	// destroy all resources at the end of the test
	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	// assert VNet outputs
	vnetID := terraform.Output(t, terraformOptions, "vnet_id")
	assert.NotEmpty(t, vnetID, "vnet_id should not be empty")

	vnetName := terraform.Output(t, terraformOptions, "vnet_name")
	assert.Equal(t, "terratest-vnet", vnetName, "vnet_name should match input")

	// assert subnet outputs
	subnetIDs := terraform.OutputMap(t, terraformOptions, "subnet_ids")
	assert.Contains(t, subnetIDs, "web-sn", "subnet_ids should contain web-sn")
	assert.Contains(t, subnetIDs, "app-sn", "subnet_ids should contain app-sn")

	subnetPrefixes := terraform.OutputMap(t, terraformOptions, "subnet_address_prefixes")
	assert.Equal(t, "10.0.1.0/24", subnetPrefixes["web-sn"])
	assert.Equal(t, "10.0.2.0/24", subnetPrefixes["app-sn"])

	// assert NSG created only for subnets with rules
	nsgIDs := terraform.OutputMap(t, terraformOptions, "nsg_ids")
	assert.Contains(t, nsgIDs, "web-sn", "NSG should exist for web-sn (has rules)")
	assert.NotContains(t, nsgIDs, "app-sn", "NSG should not exist for app-sn (no rules)")
}

// requireEnvVars fails the test immediately if any required environment variables are missing
func requireEnvVars(t *testing.T, vars ...string) {
	t.Helper()
	for _, v := range vars {
		require.NotEmptyf(t, os.Getenv(v), "required environment variable %s is not set — see .env.example", v)
	}
}
