# Client-Side Distributed Mutex and Session Lease Loss in etcd

In etcd-io/etcd (client/v3/concurrency/mutex.go), Mutex.Lock() (lines 75-109) and TryLock() (lines 52-71) implement locking on the client using a session Lease, a prefixed key put via tryAcquire() (lines 111-132), and revision ordering. If Client A pauses past its session lease TTL, the server deletes A's key and allows Client B to acquire the mutex while Client A is still executing its critical section.

## TLA+ and TLC Verification

We modeled two competing clients in tla/EtcdMutex.tla with invariant MutualExclusion == Cardinality({c \in Clients : inCriticalSection[c] = TRUE}) <= 1 and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant MutualExclusion is violated.
10 states generated, 8 distinct states found, depth 4, finished in 00s
```

In tla/EtcdMutexFixed.tla, gating downstream writes on the monotonic CreateRevision token (mirroring m.IsOwner() at line 152 inside an etcd Txn) prevents stale writes after lease expiry:

```text
Model checking completed. No error has been found.
3957 states generated, 1351 distinct states found, depth 11, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (heldDuringExternalChannel: true, fencingTokenEnforced: false) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold returned APPROVED.

## Verification Boundary

EtcdMutex.tla models two clients and up to three lock acquisitions. DISTRIB verifies the abstract lease-hold and fencing topology rather than gRPC KeepAlive stream timing.

## Reproducibility

```powershell
npm run test:etcd-mutex
java -cp tla2tools.jar tlc2.TLC tla/EtcdMutex.tla -config tla/EtcdMutex.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/EtcdMutexFixed.tla -config tla/EtcdMutexFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
