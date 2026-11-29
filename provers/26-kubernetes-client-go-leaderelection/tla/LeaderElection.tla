---- MODULE LeaderElection ----
EXTENDS Integers, FiniteSets

CONSTANTS Clients, LeaseDuration, RenewDeadline, MaxTime

VARIABLES
  holder,          \* Server-side Lease.HolderIdentity ("none" or c \in Clients)
  rv,              \* Server-side Lease.resourceVersion (Nat)
  serverRenewTime, \* Server-side Lease.RenewTime
  isLeading,       \* [Clients -> BOOLEAN] whether client's OnStartedLeading is active
  observedHolder,  \* [Clients -> Clients \cup {"none"}]
  observedRv,      \* [Clients -> Nat]
  observedTime,    \* [Clients -> Nat] client-side clock when record was observed
  localClock       \* [Clients -> Nat] independent client wall-clock (allows skew/pause)

vars == <<holder, rv, serverRenewTime, isLeading, observedHolder, observedRv, observedTime, localClock>>

Init ==
  /\ holder = "none"
  /\ rv = 0
  /\ serverRenewTime = 0
  /\ isLeading = [c \in Clients |-> FALSE]
  /\ observedHolder = [c \in Clients |-> "none"]
  /\ observedRv = [c \in Clients |-> 0]
  /\ observedTime = [c \in Clients |-> 0]
  /\ localClock = [c \in Clients |-> 1]

\* Client c calls Get() and records observedTime := localClock[c] (leaderelection.go:776-797, 884-890)
ClientGet(c) ==
  /\ observedHolder' = [observedHolder EXCEPT ![c] = holder]
  /\ observedRv' = [observedRv EXCEPT ![c] = rv]
  /\ observedTime' = [observedTime EXCEPT ![c] = localClock[c]]
  /\ UNCHANGED <<holder, rv, serverRenewTime, isLeading, localClock>>

\* Client c tries to acquire or renew if lease is expired locally or c is already observed holder
\* Models tryAcquireOrRenew() (leaderelection.go:798-820) with optimistic resourceVersion check
TryAcquireOrRenew(c) ==
  /\ \/ observedHolder[c] = "none"
     \/ observedHolder[c] = c
     \/ localClock[c] >= observedTime[c] + LeaseDuration
  /\ rv = observedRv[c]  \* API server optimistic concurrency succeeds
  /\ holder' = c
  /\ rv' = rv + 1
  /\ serverRenewTime' = localClock[c]
  /\ observedHolder' = [observedHolder EXCEPT ![c] = c]
  /\ observedRv' = [observedRv EXCEPT ![c] = rv + 1]
  /\ observedTime' = [observedTime EXCEPT ![c] = localClock[c]]
  /\ isLeading' = [isLeading EXCEPT ![c] = TRUE]
  /\ UNCHANGED localClock

\* Independent clock tick / clock skew / GC pause on client c (clock[c] advances while another lags)
TickClient(c) ==
  /\ localClock[c] < MaxTime
  /\ localClock' = [localClock EXCEPT ![c] = @ + 1]
  /\ UNCHANGED <<holder, rv, serverRenewTime, isLeading, observedHolder, observedRv, observedTime>>

\* Leader c only stops leading when its own local RenewDeadline elapses without a successful renew
StopLeadingOnDeadline(c) ==
  /\ isLeading[c] = TRUE
  /\ localClock[c] >= observedTime[c] + RenewDeadline
  /\ isLeading' = [isLeading EXCEPT ![c] = FALSE]
  /\ UNCHANGED <<holder, rv, serverRenewTime, observedHolder, observedRv, observedTime, localClock>>

Next ==
  \E c \in Clients :
    \/ ClientGet(c)
    \/ TryAcquireOrRenew(c)
    \/ TickClient(c)
    \/ StopLeadingOnDeadline(c)

Spec == Init /\ [][Next]_vars

\* Safety property: at most 1 client has isLeading = TRUE at any instant
AtMostOneLeader ==
  Cardinality({c \in Clients : isLeading[c] = TRUE}) <= 1

====
