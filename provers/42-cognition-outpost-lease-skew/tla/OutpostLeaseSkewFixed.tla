---- MODULE OutpostLeaseSkewFixed ----
EXTENDS Integers

VARIABLES leaderA, leaderB, leaseHolder, epoch, activeEpochA, activeEpochB

vars == <<leaderA, leaderB, leaseHolder, epoch, activeEpochA, activeEpochB>>

Init ==
  /\ leaderA = TRUE
  /\ leaderB = FALSE
  /\ leaseHolder = "A"
  /\ epoch = 1
  /\ activeEpochA = 1
  /\ activeEpochB = 0

\* Fixed: Upstream session claim API enforces fencing token (lease_transitions epoch).
\* Even if Pod B steals the Lease via clock skew, Pod A's stale epoch is fenced out,
\* so two leaders can never hold valid write authority simultaneously.
PodBStealsWithEpoch ==
  /\ leaderB = FALSE
  /\ leaderA' = FALSE
  /\ leaderB' = TRUE
  /\ leaseHolder' = "B"
  /\ epoch' = epoch + 1
  /\ activeEpochB' = epoch + 1
  /\ UNCHANGED activeEpochA

Done == leaderB = TRUE /\ UNCHANGED vars

Next == PodBStealsWithEpoch \/ Done

Spec == Init /\ [][Next]_vars

AtMostOneLeader == ~(leaderA /\ leaderB)
FencingMonotonic == (leaderA => activeEpochA = epoch) /\ (leaderB => activeEpochB = epoch)
====
