---- MODULE ScreenpipeCloudAgentHang ----
EXTENDS Naturals

VARIABLES state, clientHasTimeout, socketStalled

vars == <<state, clientHasTimeout, socketStalled>>

Init ==
  /\ state = "idle"
  /\ clientHasTimeout = FALSE
  /\ socketStalled = TRUE

SendActivityGet ==
  /\ state = "idle"
  /\ state' = "waiting_activity"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

HangForever ==
  /\ state = "waiting_activity"
  /\ socketStalled = TRUE
  /\ clientHasTimeout = FALSE
  /\ state' = "hung"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

Next == SendActivityGet \/ HangForever

Spec == Init /\ [][Next]_vars

BoundedContextFetch == state # "hung"
====
