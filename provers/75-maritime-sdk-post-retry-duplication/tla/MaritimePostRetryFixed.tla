---- MODULE MaritimePostRetryFixed ----
EXTENDS Integers

VARIABLES attempt, created, done, seenKey

Init ==
  /\ attempt = 0
  /\ created = 0
  /\ done = FALSE
  /\ seenKey = FALSE

SendIdempotentPost ==
  /\ ~done
  /\ attempt < 2
  /\ IF ~seenKey
       THEN /\ created' = created + 1
            /\ seenKey' = TRUE
       ELSE UNCHANGED <<created, seenKey>>
  /\ attempt' = attempt + 1
  /\ IF attempt = 1 THEN done' = TRUE ELSE UNCHANGED done

Done ==
  /\ done
  /\ UNCHANGED <<attempt, created, done, seenKey>>

Next == SendIdempotentPost \/ Done

AtMostOneCreated == created <= 1
====
