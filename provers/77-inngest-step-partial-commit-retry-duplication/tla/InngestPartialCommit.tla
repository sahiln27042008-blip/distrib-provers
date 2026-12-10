---- MODULE InngestPartialCommit ----
EXTENDS Integers

VARIABLES stepDone, charges, logs, attempt

Init ==
  /\ stepDone = FALSE
  /\ charges = 0
  /\ logs = 0
  /\ attempt = 0

Attempt1AuditFail ==
  /\ ~stepDone
  /\ attempt = 0
  /\ charges' = charges + 1
  /\ attempt' = 1
  /\ UNCHANGED <<stepDone, logs>>

Attempt2Success ==
  /\ ~stepDone
  /\ attempt = 1
  /\ charges' = charges + 1
  /\ logs' = logs + 1
  /\ stepDone' = TRUE
  /\ UNCHANGED attempt

Done ==
  /\ stepDone
  /\ UNCHANGED <<stepDone, charges, logs, attempt>>

Next == Attempt1AuditFail \/ Attempt2Success \/ Done

AtMostOneCharge == charges <= 1
====
