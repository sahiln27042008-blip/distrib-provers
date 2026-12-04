---- MODULE OutpostLeaseSkew ----
EXTENDS Integers

VARIABLES leaderA, leaderB, leaseHolder, renewWallTime, clockSkew

vars == <<leaderA, leaderB, leaseHolder, renewWallTime, clockSkew>>

Init ==
  /\ leaderA = TRUE
  /\ leaderB = FALSE
  /\ leaseHolder = "A"
  /\ renewWallTime = 100
  /\ clockSkew = 0

\* Pod B's wall clock drifts >= 15s ahead of Pod A (LEASE_DURATION = 15s)
ClockDrift ==
  /\ clockSkew = 0
  /\ clockSkew' = 16
  /\ UNCHANGED <<leaderA, leaderB, leaseHolder, renewWallTime>>

\* Pod B checks Timestamp::now() - renew_time >= 15s (elector.rs:117-120)
\* Because of wall-clock skew, B sees lease expired even though A just renewed!
PodBStealsLease ==
  /\ leaderB = FALSE
  /\ (100 + clockSkew) - renewWallTime >= 15
  /\ leaseHolder' = "B"
  /\ leaderB' = TRUE
  /\ renewWallTime' = 100 + clockSkew
  /\ UNCHANGED <<leaderA, clockSkew>>

\* Pod A only notices on its next RENEW_INTERVAL (5s) and exits (elector.rs:70-75)
PodAStepDown ==
  /\ leaderA = TRUE
  /\ leaseHolder # "A"
  /\ leaderA' = FALSE
  /\ UNCHANGED <<leaderB, leaseHolder, renewWallTime, clockSkew>>

Next ==
  \/ ClockDrift
  \/ PodBStealsLease
  \/ PodAStepDown

Spec == Init /\ [][Next]_vars

\* EXCLUSION invariant: at most one replica acts as active leader at any time
AtMostOneLeader == ~(leaderA /\ leaderB)
====
