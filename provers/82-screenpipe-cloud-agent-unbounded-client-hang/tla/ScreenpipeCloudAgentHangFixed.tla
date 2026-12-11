---- MODULE ScreenpipeCloudAgentHangFixed ----
EXTENDS Naturals

VARIABLES state, clientHasTimeout, socketStalled

vars == <<state, clientHasTimeout, socketStalled>>

Init ==
  /\ state = "idle"
  /\ clientHasTimeout = TRUE
  /\ socketStalled = TRUE

SendActivityGet ==
  /\ state = "idle"
  /\ state' = "waiting_activity"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

TimeoutAndFallback ==
  /\ state = "waiting_activity"
  /\ clientHasTimeout = TRUE
  /\ state' = "fallback_done"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

Done ==
  /\ state = "fallback_done"
  /\ UNCHANGED vars

Next == SendActivityGet \/ TimeoutAndFallback \/ Done

Spec == Init /\ [][Next]_vars

BoundedContextFetch == state # "hung"
====
