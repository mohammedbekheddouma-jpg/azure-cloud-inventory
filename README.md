cat > README.md <<'EOF'
# Azure Cloud Resource Inventory

A Bash-based Azure automation tool for discovering cloud resources using Azure CLI.

## Features

- Discover Azure resources by region and service.
- Filter resources by Resource Group.
- Select an Azure subscription.
- Support table and JSON output.
- Validate Azure CLI installation and authentication.
- Validate enabled Azure subscriptions.
- Handle errors with meaningful exit codes.
- Local testing with a mock Azure CLI.
- Automated tests and GitHub Actions CI.
- ShellCheck static analysis.

## Supported Services

| Service | Azure Resource Type |
|---|---|
| Virtual Machines | Microsoft.Compute/virtualMachines |
| Storage Accounts | Microsoft.Storage/storageAccounts |
| SQL Servers | Microsoft.Sql/servers |
| Virtual Networks | Microsoft.Network/virtualNetworks |

## Technologies

- Bash
- Linux
- Azure CLI
- ShellCheck
- Git and GitHub
- GitHub Actions

## Project Structure

```text
azure-cloud-inventory/
├── .github/
│   └── workflows/
│       └── ci.yml
├── scripts/
│   └── azure_resource_list.sh
├── tests/
│   ├── mocks/
│   │   └── az
│   ├── test_azure_resource_list.sh
│   └── test_cli_options.sh
└── README.md
