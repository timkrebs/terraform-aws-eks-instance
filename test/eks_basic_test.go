package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/aws"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestEKSBasic(t *testing.T) {
	t.Parallel()

	// Pick a random AWS region to test in
	awsRegion := aws.GetRandomStableRegion(t, nil, nil)

	// Give the example and the cluster a unique ID
	uniqueID := random.UniqueId()
	clusterName := "test-eks-" + uniqueID

	// Construct the terraform options with default retryable errors to handle the most common retryable errors in
	// terraform testing.
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		// The path to where our Terraform code is located
		TerraformDir: "../examples/basic",

		// Variables to pass to our Terraform code using -var options
		Vars: map[string]interface{}{
			"region":       awsRegion,
			"cluster_name": clusterName,
			// You'll need to provide a VPC ID for testing
			"vpc_id":     "vpc-12345678", // Replace with a real VPC ID for testing
			"node_count": 2,
		},
	})

	// At the end of the test, run `terraform destroy` to clean up any resources that were created
	defer terraform.Destroy(t, terraformOptions)

	// This will run `terraform init` and `terraform apply` and fail the test if there are any errors
	terraform.InitAndApply(t, terraformOptions)

	// Run `terraform output` to get the value of output variables
	clusterEndpoint := terraform.Output(t, terraformOptions, "cluster_endpoint")
	actualClusterName := terraform.Output(t, terraformOptions, "cluster_name")
	clusterArn := terraform.Output(t, terraformOptions, "cluster_arn")

	// Verify we're getting back the outputs we expect
	assert.NotEmpty(t, clusterEndpoint)
	assert.Equal(t, clusterName, actualClusterName)
	assert.Contains(t, clusterArn, clusterName)

	// Verify the cluster exists in AWS
	cluster := aws.GetEksCluster(t, awsRegion, actualClusterName)
	assert.Equal(t, "ACTIVE", *cluster.Status)
	assert.Equal(t, clusterName, *cluster.Name)
}

func TestEKSWithCustomNodeCount(t *testing.T) {
	t.Parallel()

	// Pick a random AWS region to test in
	awsRegion := aws.GetRandomStableRegion(t, nil, nil)

	// Give the example and the cluster a unique ID
	uniqueID := random.UniqueId()
	clusterName := "test-eks-custom-" + uniqueID

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",

		Vars: map[string]interface{}{
			"region":       awsRegion,
			"cluster_name": clusterName,
			"vpc_id":       "vpc-12345678", // Replace with a real VPC ID for testing
			"node_count":   5,              // Test with custom node count
		},
	})

	defer terraform.Destroy(t, terraformOptions)

	terraform.InitAndApply(t, terraformOptions)

	// Verify the cluster was created
	actualClusterName := terraform.Output(t, terraformOptions, "cluster_name")
	assert.Equal(t, clusterName, actualClusterName)

	// Verify the cluster exists and is active
	cluster := aws.GetEksCluster(t, awsRegion, actualClusterName)
	assert.Equal(t, "ACTIVE", *cluster.Status)

	// Note: Checking exact node count would require additional AWS API calls
	// to list node groups and their scaling configurations
}
