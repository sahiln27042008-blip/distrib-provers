# Stale Lease Revocation After fdatasync Step-Down in etcd Lessor

In etcd-io/etcd (server/lease/lessor.go), Renew() (lines 396-479) updates lease expiry in memory on the primary lessor, while Checkpoint() (lines 367-383) and Promote()/Demote() (lines 480-550) coordinate expiry windows across leader transitions. If a primary lessor stalls during fdatasync while revoking an expired lease and another member promotes to term 2 and renews that lease, an unfenced revocation from the demoted leader can revoke a lease that is valid in the higher term.

## TLA+ and TLC Verification

We modeled the failover interleaving in tla/LessorFailover.tla with invariant NoStaleRevokeAfterRenew == staleRevoked = FALSE and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant NoStaleRevokeAfterRenew is violated.
7 states generated, 6 distinct states found, depth 4, finished in 00s
```

In tla/LessorFailoverFixed.tla, gating OldLeaderFinishRevokeFenced on raftTerm = 1 (demotec/term fencing) eliminates stale revocations:

```text
Model checking completed. No error has been found.
11 states generated, 6 distinct states found, 0 states left on queue, depth 4, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (heldDuringExternalChannel: true, fencingTokenEnforced: false, idempotencyEnabled: false) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold returned APPROVED.

## Verification Boundary

LessorFailover.tla models a single lease across raftTerm 1 and 2. DISTRIB verifies the abstract channel and lease-hold topology rather than Go goroutine scheduling in revokeExpiredLeases().

## Reproducibility

```powershell
npm run test:etcd-lessor
java -cp tla2tools.jar tlc2.TLC tla/LessorFailover.tla -config tla/LessorFailover.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/LessorFailoverFixed.tla -config tla/LessorFailoverFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
