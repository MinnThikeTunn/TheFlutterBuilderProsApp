#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

echo "=== Stellar Testnet Seeding Automation ==="
echo "Repository root: $REPO_ROOT"

cd "$REPO_ROOT/packages/rewards_sdk"
dart run tool/seed_testnet.dart

echo -e "\n[COMPLETE] Store any generated testnet credentials in your local OS keychain or environment variables; never commit or share plaintext key files."
