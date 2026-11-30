---- MODULE SchedulerInFlightFixed ----
EXTENDS Integers

VARIABLES
  inActiveQ,
  inBinding,
  bindingCount,
  doneCalled

vars == <<inActiveQ, inBinding, bindingCount, doneCalled>>

Init ==
  /\ inActiveQ = TRUE
  /\ inBinding = FALSE
  /\ bindingCount = 0
  /\ doneCalled = FALSE

StartBinding ==
  /\ inActiveQ = TRUE
  /\ inBinding = FALSE
  /\ doneCalled = FALSE
  /\ inActiveQ' = FALSE
  /\ inBinding' = TRUE
  /\ bindingCount' = bindingCount + 1
  /\ UNCHANGED doneCalled

\* Patched queue: reject/defer re-add into activeQ while Pod is in inFlightPods (!doneCalled)
ConcurrentRequeueGuarded ==
  /\ inBinding = TRUE
  /\ doneCalled = FALSE
  /\ UNCHANGED vars

FinishBinding ==
  /\ inBinding = TRUE
  /\ inBinding' = FALSE
  /\ doneCalled' = TRUE
  /\ UNCHANGED <<inActiveQ, bindingCount>>

Idle ==
  /\ inActiveQ = FALSE
  /\ inBinding = FALSE
  /\ UNCHANGED vars

Next ==
  \/ StartBinding
  \/ ConcurrentRequeueGuarded
  \/ FinishBinding
  \/ Idle

Spec == Init /\ [][Next]_vars

AtMostOneBind == bindingCount <= 1

====
