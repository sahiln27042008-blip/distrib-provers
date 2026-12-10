---- MODULE MastraStepRetryFixed ----
EXTENDS Integers

VARIABLES attempt, refunds, done, seenKey

Init ==
  /\ attempt = 0
  /\ refunds = 0
  /\ done = FALSE
  /\ seenKey = FALSE

ExecuteIdempotent ==
  /\ ~done
  /\ attempt < 2
  /\ IF ~seenKey
       THEN /\ refunds' = refunds + 1
            /\ seenKey' = TRUE
       ELSE UNCHANGED <<refunds, seenKey>>
  /\ attempt' = attempt + 1
  /\ IF attempt = 1 THEN done' = TRUE ELSE UNCHANGED done

Done ==
  /\ done
  /\ UNCHANGED <<attempt, refunds, done, seenKey>>

Next == ExecuteIdempotent \/ Done

AtMostOneRefund == refunds <= 1
====
