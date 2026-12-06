# Eon (`eon-io/eon-sdk-go`) — Zero-Backoff POST Retry Duplication

- **Target:** `client.go` (`callAPI`, lines 329–352; `NewAPIClient`, lines 105–108) & `configuration.go` (`NewConfiguration`, lines 90–103)
- **Fault Classes:** `IDEMPOTENCY`, `RESPONSE`

## Live Wiretrap + Real AI Agent Reproduction (`http://127.0.0.1:8080/trap/eon`)
1. Real AI agent (`:3002`) called `POST /restore` once (`RestoreAzureDisk`).
2. Wiretrap paused post-commit `RESPONSE` (`frame-36` on `/v1/projects/proj-1/resources/res-1/snapshots/snap-1/restore-azure-disk`) and injected `503`.
3. `callAPI` retried immediately with zero backoff, no `resp.Body.Close()`, and no `Idempotency-Key`, causing `{"restoreCalls":2,"idemKeys":["",""]}` from a single AI request while returning `200 OK`.

## Fix
- Close `resp.Body` between retries, add exponential backoff, avoid blind retries on `POST`/`401` without `Idempotency-Key`, and set a default `http.Client{Timeout: ...}` in `NewConfiguration`.
