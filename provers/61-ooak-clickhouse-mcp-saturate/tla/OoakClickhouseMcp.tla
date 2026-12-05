---- MODULE OoakClickhouseMcp ----
EXTENDS Naturals
VARIABLES loopBlocked, listResourcesCrashed

Init == loopBlocked = FALSE /\ listResourcesCrashed = FALSE

SlowBlockingQuery == loopBlocked' = TRUE /\ UNCHANGED listResourcesCrashed
Upstream503 == listResourcesCrashed' = TRUE /\ UNCHANGED loopBlocked

Next == SlowBlockingQuery \/ Upstream503
Spec == Init /\ [][Next]_<<loopBlocked, listResourcesCrashed>>
EventLoopResponsive == loopBlocked = FALSE /\ listResourcesCrashed = FALSE
====
