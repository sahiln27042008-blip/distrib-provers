# Postmortem: Siglake `bulk.rs` Unbounded `reqwest::Client` Hang

## Target
- **Repository:** `siglake/siglake`
- **File:** `crates/siglake-cli/src/bulk.rs:191-211`

## Root Cause
`bulk.rs:191-193` builds its `reqwest::Client` with `.redirect(reqwest::redirect::Policy::none()).build()?` and omits `.connect_timeout(...)` and `.timeout(...)`. Lines 208 and 211 await `request.send().await?` and `response.chunk().await?` without a deadline. On a stalled TCP socket or half-open connection during Parquet-range upload, `siglake bulk` hangs indefinitely.

## Fix
Configure `.connect_timeout(Duration::from_secs(10))` and `.timeout(Duration::from_secs(60))` (or per-request `.timeout(...)` / `tokio::time::timeout` around `send()` and `chunk()`) so stalled uploads fail fast and can be safely retried or aborted.
