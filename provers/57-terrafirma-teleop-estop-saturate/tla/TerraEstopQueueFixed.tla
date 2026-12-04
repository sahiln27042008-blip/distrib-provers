---- MODULE TerraEstopQueueFixed ----
EXTENDS Naturals

VARIABLES lidarQueued, estopSent, estopDelivered

vars == <<lidarQueued, estopSent, estopDelivered>>

Init ==
  /\ lidarQueued = 10
  /\ estopSent = FALSE
  /\ estopDelivered = FALSE

SendEstopPriorityLane ==
  /\ ~estopSent
  /\ estopSent' = TRUE
  /\ estopDelivered' = TRUE
  /\ UNCHANGED lidarQueued

Next == SendEstopPriorityLane \/ (estopSent /\ UNCHANGED vars)

Spec == Init /\ [][Next]_vars

EstopNotStarved == estopSent => estopDelivered
====
