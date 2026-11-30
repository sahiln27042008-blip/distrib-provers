---- MODULE EtcdMutexFixed ----
EXTENDS Integers, Sequences

CONSTANTS Clients

VARIABLES
  leaseHolder,
  rev,
  clientRev,
  inCriticalSection,
  storeRev,
  writes

vars == <<leaseHolder, rev, clientRev, inCriticalSection, storeRev, writes>>

Init ==
  /\ leaseHolder = "none"
  /\ rev = 0
  /\ clientRev = [c \in Clients |-> 0]
  /\ inCriticalSection = [c \in Clients |-> FALSE]
  /\ storeRev = 0
  /\ writes = << >>

AcquireMutex(c) ==
  /\ leaseHolder = "none"
  /\ rev < 3
  /\ leaseHolder' = c
  /\ rev' = rev + 1
  /\ clientRev' = [clientRev EXCEPT ![c] = rev + 1]
  /\ inCriticalSection' = [inCriticalSection EXCEPT ![c] = TRUE]
  /\ UNCHANGED <<storeRev, writes>>

SessionLeaseExpire(c) ==
  /\ leaseHolder = c
  /\ leaseHolder' = "none"
  /\ UNCHANGED <<rev, clientRev, inCriticalSection, storeRev, writes>>

\* Patched: downstream Txn checks CreateRevision = myRev (storeRev <= clientRev[c])
FencedWrite(c) ==
  /\ inCriticalSection[c] = TRUE
  /\ clientRev[c] >= storeRev
  /\ Len(writes) < 4
  /\ storeRev' = clientRev[c]
  /\ writes' = Append(writes, clientRev[c])
  /\ UNCHANGED <<leaseHolder, rev, clientRev, inCriticalSection>>

Unlock(c) ==
  /\ inCriticalSection[c] = TRUE
  /\ inCriticalSection' = [inCriticalSection EXCEPT ![c] = FALSE]
  /\ leaseHolder' = IF leaseHolder = c THEN "none" ELSE leaseHolder
  /\ UNCHANGED <<rev, clientRev, storeRev, writes>>

Idle ==
  /\ rev = 3
  /\ UNCHANGED vars

Next ==
  \/ \E c \in Clients : AcquireMutex(c) \/ SessionLeaseExpire(c) \/ FencedWrite(c) \/ Unlock(c)
  \/ Idle

Spec == Init /\ [][Next]_vars

NoStaleFencedWrites ==
  \A i, j \in 1..Len(writes) : i < j => writes[i] <= writes[j]

====
