---- MODULE SiglakeBulkHang ----
EXTENDS Naturals

VARIABLES state, clientHasTimeout, socketStalled

vars == <<state, clientHasTimeout, socketStalled>>

Init ==
  /\ state = "idle"
  /\ clientHasTimeout = FALSE
  /\ socketStalled = TRUE

SendBulkPost ==
  /\ state = "idle"
  /\ state' = "uploading"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

HangForever ==
  /\ state = "uploading"
  /\ socketStalled = TRUE
  /\ clientHasTimeout = FALSE
  /\ state' = "hung"
  /\ UNCHANGED <<clientHasTimeout, socketStalled>>

Next == SendBulkPost \/ HangForever

Spec == Init /\ [][Next]_vars

BoundedBulkUpload == state # "hung"
====
