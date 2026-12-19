#!/usr/bin/env bash

###############################################################################
# Project: Azure Cloud Resource Inventory
# File: Automated Tests
###############################################################################

set -uo pipefail

# Project paths
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"

APP="$PROJECT_ROOT/scripts/azure_resource_list.sh"
MOCK_DIR="$PROJECT_ROOT/tests/mocks"

# Temporary directory for dependency tests
TMP_DIR="$(mktemp -d)"
trap 'rm -rf -- "$TMP_DIR"' EXIT

# Test counters
PASS_COUNT=0
FAIL_COUNT=0

###############################################################################
# Function: Assert test result
###############################################################################

assert_case() {

    local test_name="$1"
    local expected_status="$2"
    local expected_text="$3"

    shift 3

    local output
    local actual_status

    output=$("$@" 2>&1)
    actual_status=$?

    if [[ "$actual_status" -eq "$expected_status" ]] &&
       [[ "$output" == *"$expected_text"* ]]; then

        printf '[PASS] %s\n' "$test_name"
        PASS_COUNT=$((PASS_COUNT + 1))

    else

        printf '[FAIL] %s\n' "$test_name"

        printf 'Expected Exit Code: %s\n' "$expected_status"
        printf 'Actual Exit Code: %s\n' "$actual_status"
        printf 'Expected Output: %s\n' "$expected_text"

        printf 'Actual Output:\n%s\n' "$output"

        FAIL_COUNT=$((FAIL_COUNT + 1))

    fi
}

###############################################################################
# Test 1: Successful resource listing
###############################################################################

assert_case \
    "Successful VM inventory" \
    0 \
    "demo-resource" \
    env "PATH=$MOCK_DIR:$PATH" "$APP" eastus vm

###############################################################################
# Test 2: Uppercase service
###############################################################################

assert_case \
    "Uppercase service validation" \
    0 \
    "demo-resource" \
    env "PATH=$MOCK_DIR:$PATH" "$APP" eastus VM

###############################################################################
# Test 3: Authentication failure
###############################################################################

assert_case \
    "Authentication failure" \
    5 \
    "You are not logged in to Azure." \
    env "PATH=$MOCK_DIR:$PATH" MOCK_AZ_NOT_LOGGED_IN=1 \
    "$APP" eastus vm

###############################################################################
# Test 4: Resource listing failure
###############################################################################

assert_case \
    "Resource listing failure" \
    6 \
    "Failed to retrieve Azure resources." \
    env "PATH=$MOCK_DIR:$PATH" MOCK_AZ_RESOURCE_FAIL=1 \
    "$APP" eastus vm

###############################################################################
# Test 5: Invalid service
###############################################################################

assert_case \
    "Invalid service validation" \
    3 \
    "Invalid Azure service: docker" \
    env "PATH=$MOCK_DIR:$PATH" "$APP" eastus docker

###############################################################################
# Test 6: Missing arguments
###############################################################################

assert_case \
    "Missing arguments validation" \
    2 \
    "Error: Region and service cannot be empty." \
    env "PATH=$MOCK_DIR:$PATH" "$APP"

###############################################################################
# Test 7: Empty region
###############################################################################

assert_case \
    "Empty region validation" \
    2 \
    "Region and service cannot be empty." \
    env "PATH=$MOCK_DIR:$PATH" "$APP" "" vm

###############################################################################
# Test 8: Azure CLI not installed
###############################################################################

assert_case \
    "Missing Azure CLI dependency" \
    4 \
    "Azure CLI is not installed." \
    env "PATH=$TMP_DIR" /usr/bin/bash "$APP" eastus vm

###############################################################################
###############################################################################
# Test 9: No enabled Azure subscription
###############################################################################

assert_case \
    "No enabled Azure subscription" \
    7 \
    "No enabled Azure subscription found." \
    env "PATH=$MOCK_DIR:$PATH" MOCK_AZ_NO_SUBSCRIPTION=1 \
    "$APP" eastus vm

###############################################################################
# Test 10: Subscription verification failure
###############################################################################

assert_case \
    "Subscription verification failure" \
    8 \
    "Unable to verify Azure subscriptions." \
    env "PATH=$MOCK_DIR:$PATH" MOCK_AZ_SUBSCRIPTION_CHECK_FAIL=1 \
    "$APP" eastus vm

# Test summary
###############################################################################

echo
echo "======================================"
echo "          TEST SUMMARY"
echo "======================================"

echo "Passed: $PASS_COUNT"
echo "Failed: $FAIL_COUNT"

echo "======================================"

if [[ "$FAIL_COUNT" -gt 0 ]]; then
    exit 1
fi

exit 0
