---- MODULE LeaderElectionFenced ----
EXTENDS Integers, Sequences, FiniteSets

CONSTANTS Clients, LeaseDuration, RenewDeadline, MaxTime

VARIABLES
  holder,          \* Server-side Lease.HolderIdentity
  rv,              \* Server-side Lease.resourceVersion (monotonic fencing token)
  isLeading,       \* [Clients -> BOOLEAN]
  observedHolder,  \* [Clients -> Clients \cup {"none"}]
  observedRv,      \* [Clients -> Nat]
  observedTime,    \* [Clients -> Nat]
  localClock,      \* [Clients -> Nat]
  clientToken,     \* [Clients -> Nat] fencing token held by client
  storeToken,      \* Server-side downstream store's highest accepted fencing token
  acceptedWrites   \* Sequence of [client |-> c, token |-> t]

vars == <<holder, rv, isLeading, observedHolder, observedRv, observedTime, localClock, clientToken, storeToken, acceptedWrites>>

Init ==
  /\ holder = "none"
  /\ rv = 0
  /\ isLeading = [c \in Clients |-> FALSE]
  /\ observedHolder = [c \in Clients |-> "none"]
  /\ observedRv = [c \in Clients |-> 0]
  /\ observedTime = [c \in Clients |-> 0]
  /\ localClock = [c \in Clients |-> 1]
  /\ clientToken = [c \in Clients |-> 0]
  /\ storeToken = 0
  /\ acceptedWrites = << >>

ClientGet(c) ==
  /\ observedHolder' = [observedHolder EXCEPT ![c] = holder]
  /\ observedRv' = [observedRv EXCEPT ![c] = rv]
  /\ observedTime' = [observedTime EXCEPT ![c] = localClock[c]]
  /\ UNCHANGED <<holder, rv, isLeading, localClock, clientToken, storeToken, acceptedWrites>>

TryAcquireOrRenew(c) ==
  /\ rv < 4
  /\ \/ observedHolder[c] = "none"
     \/ observedHolder[c] = c
     \/ localClock[c] >= observedTime[c] + LeaseDuration
  /\ rv = observedRv[c]
  /\ holder' = c
  /\ rv' = rv + 1
  /\ observedHolder' = [observedHolder EXCEPT ![c] = c]
  /\ observedRv' = [observedRv EXCEPT ![c] = rv + 1]
  /\ observedTime' = [observedTime EXCEPT ![c] = localClock[c]]
  /\ isLeading' = [isLeading EXCEPT ![c] = TRUE]
  /\ clientToken' = [clientToken EXCEPT ![c] = rv + 1]
  /\ UNCHANGED <<localClock, storeToken, acceptedWrites>>

TickClient(c) ==
  /\ localClock[c] < MaxTime
  /\ localClock' = [localClock EXCEPT ![c] = @ + 1]
  /\ UNCHANGED <<holder, rv, isLeading, observedHolder, observedRv, observedTime, clientToken, storeToken, acceptedWrites>>

StopLeadingOnDeadline(c) ==
  /\ isLeading[c] = TRUE
  /\ localClock[c] >= observedTime[c] + RenewDeadline
  /\ isLeading' = [isLeading EXCEPT ![c] = FALSE]
  /\ UNCHANGED <<holder, rv, observedHolder, observedRv, observedTime, localClock, clientToken, storeToken, acceptedWrites>>

\* Downstream fenced write: store ONLY accepts if clientToken[c] >= storeToken
FencedWrite(c) ==
  /\ isLeading[c] = TRUE
  /\ clientToken[c] >= storeToken
  /\ Len(acceptedWrites) < 4
  /\ storeToken' = clientToken[c]
  /\ acceptedWrites' = Append(acceptedWrites, [client |-> c, token |-> clientToken[c]])
  /\ UNCHANGED <<holder, rv, isLeading, observedHolder, observedRv, observedTime, localClock, clientToken>>

Next ==
  \E c \in Clients :
    \/ ClientGet(c)
    \/ TryAcquireOrRenew(c)
    \/ TickClient(c)
    \/ StopLeadingOnDeadline(c)
    \/ FencedWrite(c)

Spec == Init /\ [][Next]_vars

\* Safety property: once a higher fencing token is accepted, no stale (lower-token) write can ever succeed
NoStaleWrites ==
  \A i, j \in 1..Len(acceptedWrites) :
    i < j => acceptedWrites[i].token <= acceptedWrites[j].token

\* No interleaved split-brain writes from an older epoch after a newer epoch has written
NoInterleavedSplitBrain ==
  \A i, j \in 1..Len(acceptedWrites) :
    (i < j /\ acceptedWrites[i].client /= acceptedWrites[j].client) =>
      acceptedWrites[i].token < acceptedWrites[j].token

====
