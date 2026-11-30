# Raft Ready Loop and HardState Persistence Race in etcd-io/raft

In etcd-io/raft (rawnode.go, lines 131-208), RawNode.Ready() emits HardState, Entries, and Messages to the caller and requires MustSync(HardState) (lines 191-198) to be persisted to stable storage before outgoing RPCs are sent (lines 176-178). If a caller sends vote messages before persisting HardState and crashes, the restarted node can vote twice in the same term and violate ElectionSafety.

## TLA+ and TLC Verification

We modeled a 3-node cluster in tla/RaftHardState.tla with invariant ElectionSafety == \A s1, s2 \in Servers : (state[s1] = "Leader" /\ state[s2] = "Leader" /\ term[s1] = term[s2]) => s1 = s2 and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant ElectionSafety is violated.
6514 states generated, 2058 distinct states found, depth 8, finished in 00s
```

In tla/RaftHardStateFixed.tla, persisting HardState atomically before sending vote messages preserves ElectionSafety across all reachable states:

```text
Model checking completed. No error has been found.
544 states generated, 94 distinct states found, 0 states left on queue, depth 5, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (volatile HardState cell under WIPE) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold returned APPROVED.

## Verification Boundary

RaftHardState.tla models single-term voting and crash recovery across three servers. DISTRIB verifies the abstract volatile-wipe and fencing topology rather than full Raft log replication.

## Reproducibility

```powershell
npm run test:etcd-raft
java -cp tla2tools.jar tlc2.TLC tla/RaftHardState.tla -config tla/RaftHardState.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/RaftHardStateFixed.tla -config tla/RaftHardStateFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
