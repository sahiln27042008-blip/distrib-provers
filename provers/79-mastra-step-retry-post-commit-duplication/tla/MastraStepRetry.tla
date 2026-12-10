---- MODULE MastraStepRetry ----
EXTENDS Integers

VARIABLES attempt, refunds, done

Init ==
  /\ attempt = 0
  /\ refunds = 0
  /\ done = FALSE

CommitAndRst ==
  /\ ~done
  /\ attempt = 0
  /\ refunds' = refunds + 1
  /\ attempt' = 1
  /\ UNCHANGED done

RetryAndSuccess ==
  /\ ~done
  /\ attempt = 1
  /\ refunds' = refunds + 1
  /\ done' = TRUE
  /\ UNCHANGED attempt

Done ==
  /\ done
  /\ UNCHANGED <<attempt, refunds, done>>

Next == CommitAndRst \/ RetryAndSuccess \/ Done

AtMostOneRefund == refunds <= 1
====
