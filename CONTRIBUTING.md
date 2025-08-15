# Contributing Guidelines

We welcome contributions to the AWS EKS Terraform module! This document provides guidelines for contributing to this project.

## Getting Started

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for your changes
5. Run the tests to ensure they pass
6. Commit your changes (`git commit -m 'Add some amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

## Development Environment

### Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials
- [terraform-docs](https://terraform-docs.io/) for documentation generation
- [tflint](https://github.com/terraform-linters/tflint) for linting

### Setting Up

1. Clone your fork locally
2. Install required tools
3. Configure AWS credentials
4. Run `terraform init` in the module directory

## Code Standards

### Terraform Code Style

- Follow [Terraform best practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)
- Use meaningful variable and resource names
- Include proper descriptions for all variables and outputs
- Use consistent indentation (2 spaces)
- Sort arguments alphabetically within resource blocks where possible

### Documentation

- Update the README.md when adding new features
- Use terraform-docs to generate documentation
- Include examples for new functionality
- Document any breaking changes in pull request descriptions

### Variables and Outputs

- All variables should have descriptions
- Use appropriate variable types and validation where possible
- Mark sensitive outputs appropriately
- Group related variables logically

## Testing

### Manual Testing

1. Create a test environment
2. Test with the basic example
3. Test with the complete example
4. Verify all outputs are correct
5. Test cleanup (terraform destroy)

### Automated Testing

We use Go-based testing with Terratest:

```bash
cd test
go test -v -timeout 30m
```

## Pull Request Process

1. Update the README.md with details of changes if applicable
2. Update examples if your changes affect module usage
3. Ensure all tests pass
4. Update version numbers following [Semantic Versioning](https://semver.org/)
5. The PR will be merged once approved by maintainers

## Issue Reporting

When reporting issues, please include:

- Terraform version
- AWS provider version
- Module version being used
- Complete error messages
- Steps to reproduce
- Expected vs actual behavior

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.

## Questions?

If you have questions about contributing, please open an issue for discussion before starting work on significant changes.
