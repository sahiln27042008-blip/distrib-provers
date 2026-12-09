---- MODULE MaritimePostRetry ----
EXTENDS Integers

VARIABLES attempt, created, done

Init ==
  /\ attempt = 0
  /\ created = 0
  /\ done = FALSE

SendPostAndRst ==
  /\ ~done
  /\ attempt < 2
  /\ created' = created + 1
  /\ attempt' = attempt + 1
  /\ UNCHANGED done

RetryAndSuccess ==
  /\ ~done
  /\ attempt = 1
  /\ created' = created + 1
  /\ done' = TRUE
  /\ UNCHANGED attempt

Next == SendPostAndRst \/ RetryAndSuccess

AtMostOneCreated == created <= 1
====
