# Watch Sync Loop, Compaction, and Victim Backlog in etcd MVCC

In etcd-io/etcd (server/storage/mvcc/watchable_store.go), syncWatchers() (lines 347-416) replays missed revisions to unsynced watchers. When a watcher's channel is full (line 390-394) or its minRev falls behind compactionRev (lines 371-375), retrying across sync ticks without shedding slow consumers can grow victim backlog and trigger memory pressure.

## TLA+ and TLC Verification

We modeled the compacted slow-watcher loop in tla/WatchCompaction.tla with invariant BoundedVictimBacklog == victimBacklog <= 1 /\ silentGap = FALSE and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant BoundedVictimBacklog is violated.
4 states generated, 4 distinct states found, depth 4, finished in 00s
```

In tla/WatchCompactionFixed.tla, emitting ErrCompacted and advancing watcherMinRev to compactMainRev avoids unbounded victim accumulation:

```text
Model checking completed. No error has been found.
4 states generated, 3 distinct states found, 0 states left on queue, depth 3, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (DUPLICATE count 4 into volatile buffer) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, and shed_at_threshold returned APPROVED.

## Verification Boundary

WatchCompaction.tla abstracts a single slow watcher across revisions 1 and 3. DISTRIB verifies the abstract log and channel backpressure model rather than BoltDB page reads in rangeEvents().

## Reproducibility

```powershell
npm run test:etcd-watch
java -cp tla2tools.jar tlc2.TLC tla/WatchCompaction.tla -config tla/WatchCompaction.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/WatchCompactionFixed.tla -config tla/WatchCompactionFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
