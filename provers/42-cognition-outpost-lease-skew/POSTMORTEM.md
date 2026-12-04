# Prover 42: CognitionAI `devin-outpost-k8s` LeaderElector Wall-Clock Split-Brain

- **Target:** `CognitionAI/devin-outpost-k8s` (commit `c5909d8`)
- **Files:** `src/elector.rs` (lines 67–84, 92, 117–141)
- **DISTRIB Invariants:** `EXCLUSION`, `MONOTONIC`

## What Goes Wrong

In `src/elector.rs`, `try_acquire` (line 117–120) checks lease expiry by comparing Pod B's wall clock (`Timestamp::now()`) against `spec.renew_time` written by Pod A's wall clock (line 92), while `Leadership::hold` (lines 67–83) tracks its own lease locally using monotonic `std::time::Instant::now()`.

If Pod B's node wall clock is >= 15 seconds (`LEASE_DURATION`) ahead of Pod A's, Pod B sees the lease as expired immediately after Pod A renews, steals `devin-outposts-k8s-leader`, and starts reconciling—while Pod A remains active for up to 15 seconds until its next `RENEW_INTERVAL` check fails. Because `lease_transitions` is incremented on line 128 but not passed as a fencing token to upstream claim renewals, both replicas can renew/claim sessions concurrently.

## Verification

- **Deterministic Prover (`npm test`):** Reproduces dual-leader overlap under 16s wall-clock skew and proves monotonic epoch fencing rejects stale Pod A writes.
- **TLA+ TLC (`tla/OutpostLeaseSkew.tla`):** Violates `AtMostOneLeader` in 3 states (`leaderA = TRUE /\ leaderB = TRUE`).
- **TLA+ TLC Fixed (`tla/OutpostLeaseSkewFixed.tla`):** `No error has been found` across all reachable states.
- **DISTRIB Advanced:** `audit` returns `BLOCKED`; `verify` with ablations returns `APPROVED`.
