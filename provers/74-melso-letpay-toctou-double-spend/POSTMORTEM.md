# 74 — Melso (`albertsalgueda/letpay`) TOCTOU Wallet Double-Spend

- **Target:** `albertsalgueda/letpay` — `apps/api/src/routes/agent.ts:18-97` (`POST /v1/agent/pay`)
- **Bug:** Reads `wallet.balanceCents` and `monthlySpent` outside any DB transaction or row lock (`SELECT ... FOR UPDATE`), runs `evaluateTransaction` in memory, performs async `cardService.getCardDetails`, and writes `transactionService.record` without an `Idempotency-Key`.
- **Live Wiretrap Proof:** Under `duplicate_concurrent(2x)` (`C3_DUPLICATION`) on a `10000`-cent wallet with `7000`-cent payment via `:8080/trap/letpay`, both concurrent requests passed balance evaluation (`tx_count: 2`, `final_wallet.balanceCents: -4000`, `overdrawn: true`).
- **Fix:** Wrap wallet balance check + transaction insert in a serializable DB transaction (`SELECT ... FOR UPDATE` or atomic conditional debit) keyed by `Idempotency-Key`.
