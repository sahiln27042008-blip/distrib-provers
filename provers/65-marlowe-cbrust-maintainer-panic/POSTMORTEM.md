# Marlowe (`kuttas/cbrust`) — Maintainer Panic, Unbounded Stall & Unfenced Recovery

- **Target:** `cbserver/src/maintainer.rs` (lines 9–57, 72–80) & `cbserver/src/service.rs` (lines 22–25)
- **Fault Classes:** `RESPONSE`, `LEASE`

## Live Reproduction (`cbserver.exe` + `cbcli.exe` + MariaDB 11)
1. **MySQL `TCP RST` Panics `cbserver`:** Injecting `TCP RST` (`os error 10054`) on MySQL port `3306` panicked `tokio-rt-worker` at `cbserver\src\maintainer.rs:29:10` (`expected connection: CodecError`), killing the reconciliation loop.
2. **84.06s Stall:** Blocking `std::sync::Mutex<Box<mysql::Pool>>` + synchronous MySQL I/O inside Tokio `async fn`s with no gRPC timeout hung `cbcli list-hosts` for `84,058 ms`.
3. **Unfenced Startup Recovery:** `reconciliation_loop` (`maintainer.rs` lines 72–80) resumes all `InMaintenance` hosts with no lease/owner fence.

## Fix
- Replace `.expect(...)` in `maintainer.rs` with `Result` + retry/backoff, use an async SQL pool (`sqlx`) or `spawn_blocking` with bounded timeouts, and add a lease/owner fence on `InMaintenance` transitions.
