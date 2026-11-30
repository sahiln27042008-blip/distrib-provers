# Linearizable ReadIndex and Process-Pause Stale Reads in etcd

In etcd-io/etcd (server/etcdserver/v3_server.go), linearizable reads call s.read.LinearizableReadNotify(ctx) (lines 140, 176, 347, 839) to obtain a quorum-confirmed readIndex and wait until local appliedIndex reaches readIndex. If a paused or lagging member serves local state without enforcing the appliedIndex >= readIndex barrier, clients observe stale revisions after a newer write has committed.

## TLA+ and TLC Verification

We modeled the read barrier in tla/ReadIndexPause.tla with invariant LinearizableRead == (servedRev > 0) => (servedRev >= minCommitAtStart) and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant LinearizableRead is violated.
8 states generated, 8 distinct states found, depth 4, finished in 00s
```

In tla/ReadIndexPauseFixed.tla, gating ServeLinearizableRead on appliedIndex >= readIndex eliminates stale reads:

```text
Model checking completed. No error has been found.
20 states generated, 13 distinct states found, 0 states left on queue, depth 5, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, and shed_at_threshold returned APPROVED.

## Verification Boundary

ReadIndexPause.tla models revisions 1 and 2 across a single read request. DISTRIB checks the abstract channel and storage consistency model rather than Raft heartbeat quorum framing.

## Reproducibility

```powershell
npm run test:etcd-readindex
java -cp tla2tools.jar tlc2.TLC tla/ReadIndexPause.tla -config tla/ReadIndexPause.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/ReadIndexPauseFixed.tla -config tla/ReadIndexPauseFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
