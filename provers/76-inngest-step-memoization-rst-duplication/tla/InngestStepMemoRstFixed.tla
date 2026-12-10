---- MODULE InngestStepMemoRstFixed ----
EXTENDS Integers

VARIABLES attempt, charges, memoized, seenKey

Init ==
  /\ attempt = 0
  /\ charges = 0
  /\ memoized = FALSE
  /\ seenKey = FALSE

ExecuteIdempotent ==
  /\ ~memoized
  /\ attempt < 2
  /\ IF ~seenKey
       THEN /\ charges' = charges + 1
            /\ seenKey' = TRUE
       ELSE UNCHANGED <<charges, seenKey>>
  /\ IF attempt = 0
       THEN /\ attempt' = 1
            /\ UNCHANGED memoized
       ELSE /\ memoized' = TRUE
            /\ UNCHANGED attempt

Done ==
  /\ memoized
  /\ UNCHANGED <<attempt, charges, memoized, seenKey>>

Next == ExecuteIdempotent \/ Done

AtMostOneCharge == charges <= 1
====
