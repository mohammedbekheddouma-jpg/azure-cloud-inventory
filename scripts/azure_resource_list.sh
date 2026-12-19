#!/usr/bin/env bash

###############################################################################
# Project: Azure Cloud Resource Inventory
# Version: v0.3.0
# Description: List Azure resources by region and service
###############################################################################

# Function 1: Display usage information
usage() {
    echo "Usage: $0 <azure_region> <azure_service>"
    echo "Example: $0 eastus vm"
}

# Function 2: Display error messages
error() {
    echo "Error: $1" >&2
}

# Function 3: Check required dependencies
check_dependencies() {

    if ! command -v az >/dev/null 2>&1; then
        error "Azure CLI is not installed."
        echo "Please install Azure CLI before running this script."
        return 1
    fi

    echo "Azure CLI is installed."
}

# Function 4: Check Azure authentication
check_azure_login() {

    if ! az account show --output none >/dev/null 2>&1; then
        error "You are not logged in to Azure."
        echo "Please run: az login"
        return 1
    fi

    echo "Azure authentication verified."
}

# Step 1: Validate arguments
if [[ $# -ne 2 ]]; then
    error "Exactly 2 arguments are required."
    usage
    exit 2
fi

# Step 2: Store arguments
azure_region="$1"
azure_service="${2,,}"

# Step 3: Validate empty values
if [[ -z "$azure_region" || -z "$azure_service" ]]; then
    error "Region and service cannot be empty."
    exit 2
fi

# Step 4: Select Azure resource type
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
        echo "Supported services: vm, storage, sql, network"
        usage
        exit 3
        ;;
esac

# Step 5: Check dependencies
if ! check_dependencies; then
    exit 4
fi

# Step 6: Check Azure authentication
if ! check_azure_login; then
    exit 5
fi

# Step 7: List Azure resources
echo "Listing $azure_service resources in $azure_region..."

if ! az resource list \
    --location "$azure_region" \
    --resource-type "$resource_type" \
    --output table; then

    error "Failed to retrieve Azure resources."
    exit 6
fi

echo "Resource inventory completed successfully."

