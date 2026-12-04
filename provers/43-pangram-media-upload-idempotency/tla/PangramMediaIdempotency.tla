---- MODULE PangramMediaIdempotency ----
EXTENDS Naturals

VARIABLES creditsCharged, tasksCreated, clientKnowsTaskId, attempt

vars == <<creditsCharged, tasksCreated, clientKnowsTaskId, attempt>>

Init ==
  /\ creditsCharged = 0
  /\ tasksCreated = 0
  /\ clientKnowsTaskId = FALSE
  /\ attempt = 0

\* _media_submit (media.py:117-129): POST without Idempotency-Key.
\* Server accepts upload (creditsCharged + 1), but response is dropped before client gets task_id.
\* Caller retries -> server charges credits a second time!
SubmitAndDropAck ==
  /\ attempt < 2
  /\ attempt' = attempt + 1
  /\ creditsCharged' = creditsCharged + 1
  /\ tasksCreated' = tasksCreated + 1
  /\ UNCHANGED clientKnowsTaskId

Next == SubmitAndDropAck

Spec == Init /\ [][Next]_vars

\* IDEMPOTENCY & CONSERVATION: one logical media upload charges at most 1 credit
NoDoubleCharge == creditsCharged <= 1
====
