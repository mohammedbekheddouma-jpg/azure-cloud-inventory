#!/usr/bin/env bash

###############################################################################
# Project: Azure Cloud Resource Inventory
# Version: v0.5.0
###############################################################################

set -uo pipefail

usage() {
    cat <<EOF
Usage:
  $0 --region REGION --service SERVICE [OPTIONS]

Options:
  --region REGION          Azure region (required)
  --service SERVICE        vm, storage, sql, network (required)
  --resource-group NAME    Filter by resource group
  --subscription ID        Select subscription by ID
  --output FORMAT          table or json (default: table)
  --help                   Display help

Example:
  $0 --region eastus --service vm
  $0 --region eastus --service vm --resource-group dev-rg
  $0 --region eastus --service vm --output json
EOF
}

error() {
    echo "Error: $1" >&2
}

info() {
    echo "$1" >&2
}

check_dependencies() {
    if ! command -v az >/dev/null 2>&1; then
        error "Azure CLI is not installed."
        return 1
    fi
    info "Azure CLI is installed."
}

check_azure_login() {
    if ! az account show --output none >/dev/null 2>&1; then
        error "You are not logged in to Azure."
        return 1
    fi
    info "Azure authentication verified."
}

check_subscription() {
    local query
    local count

    if [[ -n "$subscription_id" ]]; then
        query="[?id == '$subscription_id' && id != tenantId && state == 'Enabled'] | length(@)"
    else
        query="[?id != tenantId && state == 'Enabled'] | length(@)"
    fi

    if ! count=$(az account list --all \
        --query "$query" --output tsv 2>/dev/null); then
        error "Unable to verify Azure subscriptions."
        return 2
    fi

    if [[ ! "$count" =~ ^[0-9]+$ ]]; then
        error "Invalid subscription information."
        return 2
    fi

    if (( count == 0 )); then
        error "No enabled Azure subscription found."
        return 1
    fi

    info "Azure subscription verified."
    return 0
}

###############################################################################
# Parse command-line arguments
###############################################################################

azure_region=""
azure_service=""
resource_group=""
subscription_id=""
output_format="table"

# Backward compatibility with the previous positional syntax
if [[ $# -eq 2 && "$1" != -* ]]; then
    azure_region="$1"
    azure_service="${2,,}"
else
    while (($#)); do
        case "$1" in
            --region)
                [[ $# -ge 2 ]] || { error "Missing region value."; exit 2; }
                azure_region="$2"
                shift 2
                ;;
            --service)
                [[ $# -ge 2 ]] || { error "Missing service value."; exit 2; }
                azure_service="${2,,}"
                shift 2
                ;;
            --resource-group)
                [[ $# -ge 2 ]] || { error "Missing resource group value."; exit 2; }
                resource_group="$2"
                shift 2
                ;;
            --subscription)
                [[ $# -ge 2 ]] || { error "Missing subscription ID."; exit 2; }
                subscription_id="$2"
                shift 2
                ;;
            --output)
                [[ $# -ge 2 ]] || { error "Missing output format."; exit 2; }
                output_format="$2"
                shift 2
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                error "Unknown argument: $1"
                usage
                exit 2
                ;;
        esac
    done
fi

###############################################################################
# Validate inputs
###############################################################################

if [[ -z "$azure_region" || -z "$azure_service" ]]; then
    error "Region and service cannot be empty."
    usage
    exit 2
fi

if [[ -n "$resource_group" && "$resource_group" =~ ^[[:space:]]*$ ]]; then
    error "Resource group cannot be empty."
    exit 2
fi

case "$output_format" in
    table|json) ;;
    *)
        error "Output format must be table or json."
        exit 2
        ;;
esac

if [[ -n "$subscription_id" ]] &&
   [[ ! "$subscription_id" =~ ^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$ ]]; then
    error "Invalid subscription ID format."
    exit 2
fi

###############################################################################
# Map services to Azure resource types
###############################################################################

case "$azure_service" in
    vm)
        resource_type="Microsoft.Compute/virtualMachines"
        ;;
    storage)
        resource_type="Microsoft.Storage/storageAccounts"
        ;;
    sql)
        resource_type="Microsoft.Sql/servers"
        ;;
    network)
        resource_type="Microsoft.Network/virtualNetworks"
        ;;
    *)
        error "Invalid Azure service: $azure_service"
        exit 3
        ;;
esac

###############################################################################
# Validate Azure environment
###############################################################################

check_dependencies || exit 4
check_azure_login || exit 5

check_subscription
subscription_status=$?

if [[ "$subscription_status" -eq 1 ]]; then
    exit 7
elif [[ "$subscription_status" -ne 0 ]]; then
    exit 8
fi

###############################################################################
# Build and execute Azure CLI command
###############################################################################

az_args=(
    resource list
    --location "$azure_region"
    --resource-type "$resource_type"
    --output "$output_format"
)

if [[ -n "$resource_group" ]]; then
    az_args+=(--resource-group "$resource_group")
fi

if [[ -n "$subscription_id" ]]; then
    az_args+=(--subscription "$subscription_id")
fi

info "Retrieving $azure_service resources in $azure_region..."

if ! az "${az_args[@]}"; then
    error "Failed to retrieve Azure resources."
    exit 6
fi

info "Resource inventory completed successfully."

