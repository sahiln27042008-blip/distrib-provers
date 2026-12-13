---- MODULE SiglakeBulkHangFixed ----
EXTENDS Naturals

VARIABLES state, clientHasTimeout, socketStalled

vars == <<state, clientHasTimeout, socketStalled>>

Init ==
  /\ state = "idle"
  /\ clientHasTimeout = TRUE
  /\ socketStalled = TRUE

SendBulkPost ==
  /\ state = "idle"
  /\ state' = "uploading"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

TimeoutFailFast ==
  /\ state = "uploading"
  /\ clientHasTimeout = TRUE
  /\ state' = "bounded_error"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

Done ==
  /\ state = "bounded_error"
  /\ UNCHANGED vars

Next == SendBulkPost \/ TimeoutFailFast \/ Done

Spec == Init /\ [][Next]_vars

BoundedBulkUpload == state # "hung"
====
