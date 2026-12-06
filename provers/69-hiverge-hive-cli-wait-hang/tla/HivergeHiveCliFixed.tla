---- MODULE HivergeHiveCliFixed ----
EXTENDS Naturals
VARIABLES hungPastBudget, attempts

Init == hungPastBudget = FALSE /\ attempts = 0

BoundedAttempt ==
  /\ attempts < 2
  /\ attempts' = attempts + 1
  /\ UNCHANGED hungPastBudget

Done ==
  /\ attempts = 2
  /\ UNCHANGED <<hungPastBudget, attempts>>

Next == BoundedAttempt \/ Done
Spec == Init /\ [][Next]_<<hungPastBudget, attempts>>
BoundedWait == hungPastBudget = FALSE
====
