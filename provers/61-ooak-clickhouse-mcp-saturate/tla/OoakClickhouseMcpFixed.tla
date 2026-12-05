---- MODULE OoakClickhouseMcpFixed ----
EXTENDS Naturals
VARIABLES loopBlocked, listResourcesCrashed, threadPoolBusy, handledError

Init ==
  /\ loopBlocked = FALSE
  /\ listResourcesCrashed = FALSE
  /\ threadPoolBusy = FALSE
  /\ handledError = FALSE

OffloadSlowQueryToThread ==
  /\ threadPoolBusy' = TRUE
  /\ UNCHANGED <<loopBlocked, listResourcesCrashed, handledError>>

ThreadCompletes ==
  /\ threadPoolBusy = TRUE
  /\ threadPoolBusy' = FALSE
  /\ UNCHANGED <<loopBlocked, listResourcesCrashed, handledError>>

CatchUpstream503 ==
  /\ handledError' = TRUE
  /\ UNCHANGED <<loopBlocked, listResourcesCrashed, threadPoolBusy>>

Next == OffloadSlowQueryToThread \/ ThreadCompletes \/ CatchUpstream503
Spec == Init /\ [][Next]_<<loopBlocked, listResourcesCrashed, threadPoolBusy, handledError>>
EventLoopResponsive == loopBlocked = FALSE /\ listResourcesCrashed = FALSE
====
