#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT/scripts/azure_resource_list.sh"
MOCK="$ROOT/tests/mocks"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PASS=0
FAIL=0

run_test() {
    local name="$1"
    local expected="$2"
    shift 2

    if "$@" >"$TMP/output" 2>"$TMP/error"; then
        actual=0
    else
        actual=$?
    fi

    if [[ "$actual" -eq "$expected" ]]; then
        echo "[PASS] $name"
        ((PASS+=1))
    else
        echo "[FAIL] $name (expected $expected, got $actual)"
        ((FAIL+=1))
    fi
}

run_test "JSON output" 0 env PATH="$MOCK:$PATH" \
    "$SCRIPT" --region eastus --service vm --output json

if python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d[0]["name"]=="demo-resource"' "$TMP/output"; then
    echo "[PASS] Valid JSON structure"
    ((PASS+=1))
else
    echo "[FAIL] Valid JSON structure"
    ((FAIL+=1))
fi

run_test "Resource group and subscription filters" 0 env \
    MOCK_AZ_LOG="$TMP/log" PATH="$MOCK:$PATH" \
    "$SCRIPT" --region eastus --service vm \
    --resource-group dev-rg \
    --subscription 12345678-1234-1234-1234-123456789abc

if grep -qF 'resource_group=dev-rg' "$TMP/log" &&
   grep -qF 'subscription=12345678-1234-1234-1234-123456789abc' "$TMP/log"; then
    echo "[PASS] Filters passed to Azure CLI"
    ((PASS+=1))
else
    echo "[FAIL] Filters passed to Azure CLI"
    ((FAIL+=1))
fi

run_test "Reject unsupported output format" 2 \
    "$SCRIPT" --region eastus --service vm --output yaml

run_test "Reject invalid subscription ID" 2 \
    "$SCRIPT" --region eastus --service vm --subscription invalid-id

echo "=============================="
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "=============================="

[[ "$FAIL" -eq 0 ]]
