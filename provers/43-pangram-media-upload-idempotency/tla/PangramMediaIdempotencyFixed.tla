---- MODULE PangramMediaIdempotencyFixed ----
EXTENDS Naturals

VARIABLES creditsCharged, tasksCreated, seenKey, attempt

vars == <<creditsCharged, tasksCreated, seenKey, attempt>>

Init ==
  /\ creditsCharged = 0
  /\ tasksCreated = 0
  /\ seenKey = FALSE
  /\ attempt = 0

\* Fixed: submit_image / submit_video pass a stable Idempotency-Key (like submit_bulk).
\* Retries deduplicate on the server and return the existing task_id without charging again.
SubmitWithKey ==
  /\ attempt < 2
  /\ attempt' = attempt + 1
  /\ IF ~seenKey THEN
       /\ seenKey' = TRUE
       /\ creditsCharged' = creditsCharged + 1
       /\ tasksCreated' = tasksCreated + 1
     ELSE
       UNCHANGED <<seenKey, creditsCharged, tasksCreated>>

Done == attempt = 2 /\ UNCHANGED vars

Next == SubmitWithKey \/ Done

Spec == Init /\ [][Next]_vars

NoDoubleCharge == creditsCharged <= 1
====
