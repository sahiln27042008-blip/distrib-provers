# Soket AI (soketlabs/loop): Unfenced EventLog Appends Allowing Dual-Writer Replay

- **Target:** soketlabs/loop (commit 9eb790b, crates/core/loop-store/src/lease.rs:1-4,30-40)
- **DISTRIB Invariants:** EXCLUSION, MONOTONIC, IDEMPOTENCY

Run `npm test` for the deterministic prover, and `tla/SoketLoopFence.tla` / `tla/SoketLoopFenceFixed.tla` with TLC.
