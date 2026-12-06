---- MODULE HivergeHiveCli ----
EXTENDS Naturals
VARIABLES hungPastBudget

Init == hungPastBudget = FALSE

UnboundedRequestsGet == hungPastBudget' = TRUE

Next == UnboundedRequestsGet
Spec == Init /\ [][Next]_hungPastBudget
BoundedWait == hungPastBudget = FALSE
====
