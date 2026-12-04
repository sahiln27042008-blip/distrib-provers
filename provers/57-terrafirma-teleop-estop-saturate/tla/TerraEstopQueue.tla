---- MODULE TerraEstopQueue ----
EXTENDS Naturals

VARIABLES lidarQueued, estopSent, estopDelivered

vars == <<lidarQueued, estopSent, estopDelivered>>

Init ==
  /\ lidarQueued = 10
  /\ estopSent = FALSE
  /\ estopDelivered = FALSE

SendEstopBlockedByLidar ==
  /\ ~estopSent
  /\ estopSent' = TRUE
  /\ UNCHANGED <<lidarQueued, estopDelivered>>

Next == SendEstopBlockedByLidar \/ (estopSent /\ UNCHANGED vars)

Spec == Init /\ [][Next]_vars

EstopNotStarved == estopSent => estopDelivered
====
