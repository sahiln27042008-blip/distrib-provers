---- MODULE InngestStepMemoRst ----
EXTENDS Integers

VARIABLES attempt, charges, memoized

Init ==
  /\ attempt = 0
  /\ charges = 0
  /\ memoized = FALSE

ExecuteAndDrop206 ==
  /\ ~memoized
  /\ attempt = 0
  /\ charges' = charges + 1
  /\ attempt' = 1
  /\ UNCHANGED memoized

RetryAndMemoize ==
  /\ ~memoized
  /\ attempt = 1
  /\ charges' = charges + 1
  /\ memoized' = TRUE
  /\ UNCHANGED attempt

Done ==
  /\ memoized
  /\ UNCHANGED <<attempt, charges, memoized>>

Next == ExecuteAndDrop206 \/ RetryAndMemoize \/ Done

AtMostOneCharge == charges <= 1
====
