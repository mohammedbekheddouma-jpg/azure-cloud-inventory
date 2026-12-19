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

Requirements
- Bash 4+
- Azure CLI
- Python 3 (for JSON test validation)
- ShellCheck (for static analysis)
For live Azure discovery, an authenticated account and an enabled subscription with read permissions are required.
Installation
git clone https://github.com/mohammedbekheddouma-jpg/azure-cloud-inventory.git
cd azure-cloud-inventory
chmod +x scripts/azure_resource_list.sh
chmod +x tests/mocks/az tests/test_azure_resource_list.sh tests/test_cli_options.sh


Usage
./scripts/azure_resource_list.sh \
  --region eastus \
  --service vm \
  --resource-group dev-rg \
  --subscription <SUBSCRIPTION_ID> \
  --output json


Available options:
Option	Description
--region	Azure region
--service	vm, storage, sql, network
--resource-group	Optional Resource Group filter
--subscription	Optional subscription ID
--output	table or json
--help	Show help
The previous positional syntax is also supported:
./scripts/azure_resource_list.sh eastus vm


Authentication
az login
az account show --output table
az account list --output table


Local Testing
The project includes a mock Azure CLI implementation that returns synthetic resource data without connecting to Azure.
PATH="$PWD/tests/mocks:$PATH" \
./scripts/azure_resource_list.sh --region eastus --service vm --output json


Automated Tests
Run both test suites:
./tests/test_azure_resource_list.sh
./tests/test_cli_options.sh


Current local results:
- Original tests: 10 passed.
- CLI options tests: 6 passed.
- Total: 16 passed, 0 failed.
Static Analysis
bash -n scripts/azure_resource_list.sh
shellcheck scripts/azure_resource_list.sh tests/mocks/az \
  tests/test_azure_resource_list.sh tests/test_cli_options.sh


Continuous Integration
GitHub Actions automatically runs:
- Bash syntax validation.
- ShellCheck.
- Automated test suites.
Exit Codes
Code	Meaning
0	Success
2	Invalid arguments
3	Unsupported service
4	Azure CLI unavailable
5	Authentication failure
6	Resource retrieval failure
7	No enabled subscription
8	Subscription verification failure
Security
- No credentials or tokens are hardcoded.
- Resource discovery uses Azure CLI read operations.
- Use Azure RBAC Reader permissions where appropriate.
- Avoid exposing sensitive authentication information in logs.
Project Status
The CLI, mock-based automated tests, static analysis, and GitHub Actions workflow have been validated.

Live Azure resource discovery has not yet been tested because an accessible Azure subscription is not currently available.
Author
Mohammed Ibrahim Bekheddouma Abdi

Computer Science Engineering Student
USTO-MB, Algeria

GitHub: https://github.com/mohammedbekheddouma-jpg
EOF

ثم:

```bash
git add README.md
git commit -m "docs: update project documentation"
git push
