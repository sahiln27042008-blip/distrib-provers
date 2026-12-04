# Augment: Concurrent Voice + Email Retries Double-Booking a loadNumber

- **Target:** Augment (documented Augie voice/email/TMS loadNumber control plane)
- **DISTRIB Invariants:** EXCLUSION, IDEMPOTENCY

Run `npm test` for the deterministic prover, and `tla/AugmentLoadLease.tla` / `tla/AugmentLoadLeaseFixed.tla` with TLC.
