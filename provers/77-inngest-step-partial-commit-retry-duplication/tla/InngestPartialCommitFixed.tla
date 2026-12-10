---- MODULE InngestPartialCommitFixed ----
EXTENDS Integers

VARIABLES chargeMemoized, logMemoized, charges, logs, logAttempt

Init ==
  /\ chargeMemoized = FALSE
  /\ logMemoized = FALSE
  /\ charges = 0
  /\ logs = 0
  /\ logAttempt = 0

RunChargeStep ==
  /\ ~chargeMemoized
  /\ charges' = charges + 1
  /\ chargeMemoized' = TRUE
  /\ UNCHANGED <<logMemoized, logs, logAttempt>>

LogFailOnce ==
  /\ chargeMemoized
  /\ ~logMemoized
  /\ logAttempt = 0
  /\ logAttempt' = 1
  /\ UNCHANGED <<chargeMemoized, logMemoized, charges, logs>>

LogSucceed ==
  /\ chargeMemoized
  /\ ~logMemoized
  /\ logAttempt = 1
  /\ logs' = logs + 1
  /\ logMemoized' = TRUE
  /\ UNCHANGED <<chargeMemoized, charges, logAttempt>>

Done ==
  /\ chargeMemoized
  /\ logMemoized
  /\ UNCHANGED <<chargeMemoized, logMemoized, charges, logs, logAttempt>>

Next == RunChargeStep \/ LogFailOnce \/ LogSucceed \/ Done

AtMostOneCharge == charges <= 1
====
