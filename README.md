# Azure Cloud Resource Inventory

A Bash-based automation tool for discovering and listing Azure cloud resources by region and service using Azure CLI.

The project focuses on Linux automation, Bash scripting, Azure CLI integration, error handling, and automated testing.

## Project Overview

Azure Cloud Resource Inventory is a command-line tool designed to simplify Azure resource discovery.

Users provide an Azure region and a resource service, and the script retrieves matching resource information through Azure CLI.

The project also includes a mock Azure CLI implementation to enable local testing without requiring an active Azure subscription.

## Features

- List Azure resources by region and resource type.
- Support multiple Azure resource services.
- Validate command-line arguments.
- Check Azure CLI availability.
- Verify Azure authentication.
- Handle errors using meaningful exit codes.
- Support local testing through a mock Azure CLI.
- Automated test suite covering success and failure scenarios.
- Static code analysis using ShellCheck.

## Supported Services

| Service | Azure Resource Type |
|---|---|
| Virtual Machines | `Microsoft.Compute/virtualMachines` |
| Storage Accounts | `Microsoft.Storage/storageAccounts` |
| Azure SQL Servers | `Microsoft.Sql/servers` |
| Virtual Networks | `Microsoft.Network/virtualNetworks` |

## Technologies

- Bash
- Linux
- Microsoft Azure CLI
- ShellCheck
- Git
- GitHub

## Project Structure

```text
azure-cloud-inventory/
│
├── scripts/
│   └── azure_resource_list.sh
│
├── tests/
│   ├── mocks/
│   │   └── az
│   │
│   └── test_azure_resource_list.sh
│
└── README.md
```

## Requirements

For real Azure resource discovery:

- Linux environment
- Bash 4 or later
- Azure CLI installed
- An authenticated Azure account
- An active Azure subscription with permission to read resource metadata

For local testing:

- Bash
- ShellCheck

## Installation

Clone the repository:

```bash
git clone https://github.com/mohammedbekheddouma-jpg/azure-cloud-inventory.git
```

Navigate to the project directory:

```bash
cd azure-cloud-inventory
```

Make the scripts executable:

```bash
chmod +x scripts/azure_resource_list.sh
chmod +x tests/mocks/az
chmod +x tests/test_azure_resource_list.sh
```

## Usage

General syntax:

```bash
./scripts/azure_resource_list.sh <azure_region> <azure_service>
```

Examples:

List Virtual Machines:

```bash
./scripts/azure_resource_list.sh eastus vm
```

List Storage Accounts:

```bash
./scripts/azure_resource_list.sh eastus storage
```

List Azure SQL Servers:

```bash
./scripts/azure_resource_list.sh eastus sql
```

List Virtual Networks:

```bash
./scripts/azure_resource_list.sh eastus network
```

## Authentication

Authenticate with Azure CLI:

```bash
az login
```

Check the active Azure account:

```bash
az account show --output table
```

Select a subscription when necessary:

```bash
az account set --subscription "<subscription-id-or-name>"
```

## Local Testing Without Azure Subscription

The project includes a mock Azure CLI implementation for testing without connecting to real Azure services.

Run the application using the mock:

```bash
PATH="$PWD/tests/mocks:$PATH" ./scripts/azure_resource_list.sh eastus vm
```

The mock returns synthetic resource data for testing purposes.

## Automated Testing

Run the automated test suite:

```bash
./tests/test_azure_resource_list.sh
```

The test suite covers:

1. Successful resource listing.
2. Uppercase service validation.
3. Authentication failure.
4. Resource listing failure.
5. Invalid service validation.
6. Missing arguments.
7. Empty region validation.
8. Missing Azure CLI dependency.

**Current test result:**

- Passed: 8
- Failed: 0

These results were obtained using the local mock Azure CLI, not a live Azure subscription.

## Static Code Analysis

Run ShellCheck:

```bash
shellcheck scripts/azure_resource_list.sh
shellcheck tests/mocks/az
shellcheck tests/test_azure_resource_list.sh
```

Validate Bash syntax:

```bash
bash -n scripts/azure_resource_list.sh
bash -n tests/mocks/az
bash -n tests/test_azure_resource_list.sh
```

## Exit Codes

| Exit Code | Description |
|---|---|
| `0` | Successful execution |
| `2` | Invalid arguments |
| `3` | Unsupported service |
| `4` | Azure CLI not installed |
| `5` | Azure authentication failure |
| `6` | Resource retrieval failure |

## Security Considerations

- Avoid hardcoding credentials or access tokens.
- Use Azure RBAC with read-only permissions for resource inventory operations.
- Do not expose sensitive authentication information in logs.
- Use secure authentication methods when integrating with automation environments.

## Planned Improvements

- JSON reporting and structured output.
- Resource filtering and advanced querying.
- Logging and report generation.
- Improved input and region validation.
- GitHub Actions CI/CD integration.
- Additional Azure services.
- Resource inventory and cost-monitoring extensions.

## Project Status

The Bash application and local automated test suite are implemented.

All eight automated tests currently pass using the mock Azure CLI.

Live Azure integration and CI pipeline execution are pending validation.

## Author

**Mohammed Ibrahim Bekheddouma Abdi**

Computer Science Engineering Student  
University of Science and Technology of Oran Mohamed Boudiaf (USTO-MB), Algeria.

GitHub: [mohammedbekheddouma-jpg](https://github.com/mohammedbekheddouma-jpg)
