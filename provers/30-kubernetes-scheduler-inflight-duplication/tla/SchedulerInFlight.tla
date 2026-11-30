---- MODULE SchedulerInFlight ----
EXTENDS Integers

VARIABLES
  inActiveQ,     \* TRUE if Pod is in scheduling activeQ
  inBinding,     \* TRUE if async runBindingCycle (schedule_one.go:142) is in flight
  bindingCount   \* Number of concurrent or duplicate bind attempts for the same Pod UID

vars == <<inActiveQ, inBinding, bindingCount>>

Init ==
  /\ inActiveQ = TRUE
  /\ inBinding = FALSE
  /\ bindingCount = 0

\* ScheduleOne pops Pod from activeQ, assumes it, and spawns go runBindingCycle (L142)
StartBinding ==
  /\ inActiveQ = TRUE
  /\ inBinding = FALSE
  /\ inActiveQ' = FALSE
  /\ inBinding' = TRUE
  /\ bindingCount' = bindingCount + 1

\* Concurrent Pod update event re-adds Pod to activeQ while runBindingCycle hasn't called Done()
ConcurrentRequeue ==
  /\ inBinding = TRUE
  /\ inActiveQ = FALSE
  /\ inActiveQ' = TRUE
  /\ UNCHANGED <<inBinding, bindingCount>>

\* Second scheduler pass pops the duplicated Pod from activeQ while first binding is still in flight
DuplicateSchedule ==
  /\ inActiveQ = TRUE
  /\ inBinding = TRUE
  /\ inActiveQ' = FALSE
  /\ bindingCount' = bindingCount + 1
  /\ UNCHANGED inBinding

FinishBinding ==
  /\ inBinding = TRUE
  /\ inBinding' = FALSE
  /\ UNCHANGED <<inActiveQ, bindingCount>>

Idle ==
  /\ inActiveQ = FALSE
  /\ inBinding = FALSE
  /\ UNCHANGED vars

Next ==
  \/ StartBinding
  \/ ConcurrentRequeue
  \/ DuplicateSchedule
  \/ FinishBinding
  \/ Idle

Spec == Init /\ [][Next]_vars

\* EXCLUSION + IDEMPOTENCY: a Pod must never have > 1 active/duplicate bind cycle
AtMostOneBind == bindingCount <= 1

====
