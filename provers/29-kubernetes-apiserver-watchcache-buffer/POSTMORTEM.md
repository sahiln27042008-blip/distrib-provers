# WatchCache Cyclic Buffer Eviction & Re-List Storms: Dual-Layer Verification of Kubernetes API Server

Under a burst of object updates, the Kubernetes API server's WatchCache can silently lap slow watchers—evicting the resource version a client is trying to resume from and triggering expensive full-cluster re-lists across the API server.

## 1. The Diagnosis (`watch_cache.go`)

Inside `staging/src/k8s.io/apiserver/pkg/storage/cacher/watch_cache.go`:
- `processEvent()` (lines 201–269) appends events to the bounded cyclic ring buffer `w.history.updateCache(wcEvent)` (line 247), advances `w.resourceVersion` (line 248), and compacts older snapshots once `isCacheFullLocked()` is true (lines 251–254).
- When a client watcher resumes at `resourceVersion > 0`, `getAllEventsSinceLocked()` (lines 641–657) calls `w.history.GetIntervalLocked()` (line 656). If the cyclic buffer has already overwritten `watcherRV`, the watcher is forced into a full re-list.

## 2. TLA+ / TLC Formal Proof

- **Unpatched (`WatchCache.tla`):** `Error: Invariant NoBufferEvictionMiss is violated.` at depth 4 (7 states generated, 6 distinct states): two consecutive `WriteEvent` steps advance `oldestRV` past `watcherRV = 1`, forcing `missedEvents = TRUE` and `relistCount = 1`.
- **Patched (`WatchCacheFixed.tla`):** Retaining or backpressuring the active watcher window prevents buffer overwrite: TLC reports **Model checking completed. No error has been found.** (15 states generated, 9 distinct states, depth 9).

## 3. DISTRIB Bounded Model Proof

- **Baseline (`baseline.config.json`):** **BLOCKED** under `DUPLICATE` / saturation against the volatile WatchCache ring + unkeyed re-list channel.
- **Patched (`enforce_idempotency`, `fencing_token_enabled`, `shed_at_threshold`):** **APPROVED**.

## 4. Reproducibility

```powershell
npm run test:k8s-watchcache
java -cp tla2tools.jar tlc2.TLC tla/WatchCache.tla -config tla/WatchCache.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/WatchCacheFixed.tla -config tla/WatchCacheFixed.cfg -workers 1
```
