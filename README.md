# Azure Cloud Resource Inventory & Automation

A Bash-based command-line tool for discovering and inventorying Azure resources through the Azure CLI.

The tool supports filtering by Azure region, resource type, resource group, and subscription. Results can be displayed as a table or JSON.

## Features

- Discover Azure resources by region and service.
- Filter results by resource group.
- Select an Azure subscription.
- Display results in table or JSON format.
- Validate command-line arguments.
- Check Azure CLI availability and Azure authentication.
- Check for an enabled Azure subscription.
- Return meaningful exit codes for common failures.
- Run local tests with a mock Azure CLI without an active subscription.
- Validate scripts with ShellCheck and GitHub Actions.

## Supported Resource Types

| Service option | Azure resource type |
|---|---|
| `vm` | `Microsoft.Compute/virtualMachines` |
| `storage` | `Microsoft.Storage/storageAccounts` |
| `sql` | `Microsoft.Sql/servers` |
| `network` | `Microsoft.Network/virtualNetworks` |

## Technologies

- Bash and Linux
- Microsoft Azure CLI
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
```

## Requirements

For local mock-based testing:

- Bash 4+
- Python 3
- ShellCheck (for static analysis)

For live Azure resource discovery:

- Azure CLI
- An authenticated Azure account
- An enabled Azure subscription with permission to read resource metadata

## Installation

```bash
git clone https://github.com/mohammedbekheddouma-jpg/azure-cloud-inventory.git
cd azure-cloud-inventory

chmod +x scripts/azure_resource_list.sh
chmod +x tests/mocks/az
chmod +x tests/test_azure_resource_list.sh
chmod +x tests/test_cli_options.sh
```

## Usage

The command-line interface accepts the following options:

| Option | Description |
|---|---|
| `--region` | Azure region (required) |
| `--service` | `vm`, `storage`, `sql`, or `network` (required) |
| `--resource-group` | Optional resource group filter |
| `--subscription` | Optional subscription ID |
| `--output` | `table` or `json` (default: `table`) |
| `--help` | Display usage information |

Example:

```bash
./scripts/azure_resource_list.sh \
  --region eastus \
  --service vm \
  --resource-group dev-rg \
  --output json
```

The previous positional syntax is also supported:

```bash
./scripts/azure_resource_list.sh eastus vm
```

## Azure Authentication

Sign in with the Azure CLI and inspect the available subscriptions:

```bash
az login
az account list --all --output table
```

Live resource discovery requires an enabled Azure subscription. A tenant-level sign-in by itself is not a subscription.

## Local Testing Without an Azure Subscription

The repository includes a mock Azure CLI that returns synthetic resource data. Put the mock directory first in `PATH` to run the script without making live Azure requests:

```bash
PATH="$PWD/tests/mocks:$PATH" \
./scripts/azure_resource_list.sh \
  --region eastus \
  --service vm \
  --resource-group dev-rg \
  --output json
```

The returned resource data is simulated and does not represent resources in a real Azure subscription.

## Automated Tests

Run both test suites:

```bash
./tests/test_azure_resource_list.sh
./tests/test_cli_options.sh
```

Latest local test results:

- Original test suite: 10 passed.
- CLI options test suite: 6 passed.
- Total: 16 passed, 0 failed.

These tests use the local mock Azure CLI; they do not validate live Azure resource discovery.

## Static Analysis

```bash
bash -n scripts/azure_resource_list.sh
bash -n tests/mocks/az
bash -n tests/test_azure_resource_list.sh
bash -n tests/test_cli_options.sh

shellcheck scripts/azure_resource_list.sh tests/mocks/az \
  tests/test_azure_resource_list.sh tests/test_cli_options.sh
```

## Continuous Integration

GitHub Actions runs the following checks on pushes and pull requests:

- Bash syntax validation.
- ShellCheck static analysis.
- Automated test suites.

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | Successful execution |
| `2` | Invalid arguments |
| `3` | Unsupported service |
| `4` | Azure CLI unavailable |
| `5` | Azure authentication failure |
| `6` | Resource retrieval failure |
| `7` | No enabled subscription found |
| `8` | Subscription verification failure |

## Security Notes

- The script does not contain hardcoded credentials or access tokens.
- Use Azure RBAC permissions appropriate for read-only inventory operations.
- Do not expose authentication information in logs.

## Project Status

The CLI, mock-based test suites, ShellCheck checks, and GitHub Actions workflow have been validated.

**Live Azure resource discovery has not yet been tested.** The current development account has no accessible Azure subscription. The local mock is used for demonstration and automated testing.

## Author

**Mohammed Ibrahim Bekheddouma Abdi**

Computer Science Engineering Student — USTO-MB, Algeria

GitHub: [mohammedbekheddouma-jpg](https://github.com/mohammedbekheddouma-jpg)
