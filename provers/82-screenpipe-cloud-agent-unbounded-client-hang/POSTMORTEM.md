# Postmortem: Screenpipe `CloudAgentExecutor` Unbounded HTTP Client Hang

## Target
- **Repository:** `screenpipe/screenpipe`
- **Files:**
  - `crates/screenpipe-core/src/agents/cloud.rs:160` (`CloudAgentExecutor::new`)
  - `crates/screenpipe-core/src/agents/cloud_context.rs:17-28, 116-142` (`fetch`, `local_get`)

## Root Cause
`CloudAgentExecutor::new` initializes `client: reqwest::Client::new()`, which sets `timeout: None` (infinite wait). `cloud_context::local_get` calls `request.send().await` without a per-request `.timeout(...)`. When `GET /activity-summary` stalls on an unanswered local socket or slow SQLite query, `fetch_activity_capsule` hangs indefinitely and never falls back to `fetch_search_snapshot`.

## Fix
Build the `reqwest::Client` with explicit `.connect_timeout(Duration::from_secs(5))` and `.timeout(Duration::from_secs(15))` (and/or `.timeout(...)` on `local_get` requests) so stalled requests fail fast and trigger the `/search` fallback or bounded error path.
