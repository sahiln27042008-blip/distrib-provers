---- MODULE EtcdMutex ----
EXTENDS Integers, FiniteSets

CONSTANTS Clients

VARIABLES
  leaseHolder,       \* "none" or c \in Clients
  rev,               \* Monotonic CreateRevision
  inCriticalSection  \* [Clients -> BOOLEAN]

vars == <<leaseHolder, rev, inCriticalSection>>

Init ==
  /\ leaseHolder = "none"
  /\ rev = 0
  /\ inCriticalSection = [c \in Clients |-> FALSE]

AcquireMutex(c) ==
  /\ leaseHolder = "none"
  /\ rev < 3
  /\ leaseHolder' = c
  /\ rev' = rev + 1
  /\ inCriticalSection' = [inCriticalSection EXCEPT ![c] = TRUE]

\* Client c's session lease expires on server while client c is paused and still in critical section
SessionLeaseExpire(c) ==
  /\ leaseHolder = c
  /\ leaseHolder' = "none"
  /\ UNCHANGED <<rev, inCriticalSection>>

Unlock(c) ==
  /\ inCriticalSection[c] = TRUE
  /\ inCriticalSection' = [inCriticalSection EXCEPT ![c] = FALSE]
  /\ leaseHolder' = IF leaseHolder = c THEN "none" ELSE leaseHolder
  /\ UNCHANGED rev

Idle ==
  /\ rev = 3
  /\ UNCHANGED vars

Next ==
  \/ \E c \in Clients : AcquireMutex(c) \/ SessionLeaseExpire(c) \/ Unlock(c)
  \/ Idle

Spec == Init /\ [][Next]_vars

MutualExclusion == Cardinality({c \in Clients : inCriticalSection[c] = TRUE}) <= 1

====
