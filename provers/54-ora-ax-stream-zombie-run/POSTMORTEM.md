# Ora (ora/ax): Dropped SSE Stream Leaving Journey Runs Stuck 'running' Forever

- **Target:** ora/ax (commit aae7da9, src/api/deep-journey.ts:41-46)
- **DISTRIB Invariants:** RESPONSE, RECOVERY, BOUNDED

Run `npm test` for the deterministic prover, and `tla/OraStreamZombie.tla` / `tla/OraStreamZombieFixed.tla` with TLC.
