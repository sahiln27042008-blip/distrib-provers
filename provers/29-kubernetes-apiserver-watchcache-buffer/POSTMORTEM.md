# WatchCache Cyclic Buffer Eviction and Re-List Fallback

Under a burst of etcd writes, the Kubernetes API server WatchCache can overwrite older entries in its fixed-size cyclic ring buffer before slow watchers read them. When a watcher reconnects or polls at an evicted resourceVersion, the cache cannot serve the interval and forces a full re-list.

## Mechanism and Code Trace

In staging/src/k8s.io/apiserver/pkg/storage/cacher/watch_cache.go, processEvent() (lines 201-269) acquires w.Lock(), updates the backing store via UpdateStore() (line 237), appends wcEvent to the cyclic ring buffer via w.history.updateCache(wcEvent) (line 247), advances w.resourceVersion (line 248), and compacts older snapshots via CompactSnapshotsLocked(oldestRV) when isCacheFullLocked() is true (lines 251-254).

When a watcher requests events since resourceVersion > 0, getAllEventsSinceLocked() (lines 641-657) delegates to w.history.GetIntervalLocked(resourceVersion, ...) at line 656. If consecutive writes have already advanced oldestRV past the watcher's resourceVersion, GetIntervalLocked() fails with a too-old error, forcing the client into a full list fallback.

## TLA+ and TLC Verification

We modeled the cyclic buffer and watcher cursor in tla/WatchCache.tla (BufferCap = 2, MaxRV = 5) with invariant NoBufferEvictionMiss == missedEvents = FALSE and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant NoBufferEvictionMiss is violated.
7 states generated, 6 distinct states found, depth 4, finished in 00s
```

Two consecutive WriteEvent steps advance headRV to 3 and oldestRV to 2 while watcherRV is still 1. The subsequent WatcherPoll observes watcherRV < oldestRV, sets missedEvents = TRUE, and increments relistCount.

In tla/WatchCacheFixed.tla, retaining or backpressuring writes while (headRV + 1 - watcherRV) >= BufferCap prevents buffer overwrite:

```text
Model checking completed. No error has been found.
15 states generated, 9 distinct states found, 0 states left on queue, depth 9, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (volatile WatchCache cell, unkeyed re-list channel, DUPLICATE count 4) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, and shed_at_threshold returned APPROVED.

## Verification Boundary

WatchCache.tla bounds BufferCap = 2 and MaxRV = 5 for finite state-space checking. DISTRIB checks the abstract channel and cache saturation model rather than etcd watch framing internals.

## Reproducibility

```powershell
npm run test:k8s-watchcache
java -cp tla2tools.jar tlc2.TLC tla/WatchCache.tla -config tla/WatchCache.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/WatchCacheFixed.tla -config tla/WatchCacheFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
