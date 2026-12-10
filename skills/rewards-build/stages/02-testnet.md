# Stage 02: Stellar Testnet Live Integration

This stage transitions from local sandbox emulation to the public Stellar Testnet.

## Testnet Architecture

- **Horizon Node**: `https://horizon-testnet.stellar.org`
- **Network Passphrase**: `Test SDF Network ; September 2015`
- **Friendbot Faucet**: `https://friendbot.stellar.org`
- **Asset Code**: `REWARD`
- **Initial Supply**: 100,000 tokens minted to Distributor account.

## Testnet Seeding (Developer-Run Locally)

Run the testnet seeding script locally outside the agent when provisioning a new Testnet Issuer and Distributor:

```powershell
.\skills\rewards-build\scripts\seed-testnet.ps1
```

### What this script does:
1. Generates cryptographic Ed25519 keypairs for **Issuer** and **Distributor**.
2. Requests test XLM for both accounts from the Testnet faucet with exponential backoff on HTTP 429.
3. Submits a `change_trust` operation from the Distributor to trust the Issuer's `REWARD` asset up to maximum integer limit.
4. Submits a payment operation from the Issuer to fund the Distributor with `REWARD` units.
5. Keep generated credentials only in your local OS secure storage or environment variables — never paste raw secrets into agent chat or persist them in plaintext files tracked by the agent.

## Configuring App Master

1. Open the host application or reference harness.
2. Navigate to App Master Advanced setup.
3. Enter the Distributor Secret directly in the App Master UI (never paste secrets into agent prompts).
4. Set the Testnet Provider Endpoint (`$REWARDS_TESTNET_HORIZON_URL`).
5. Approve Builder requests live on the Testnet ledger.
