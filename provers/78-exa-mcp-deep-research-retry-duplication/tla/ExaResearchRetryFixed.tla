---- MODULE ExaResearchRetryFixed ----
EXTENDS Integers

VARIABLES attempt, jobs, done, seenKey

Init ==
  /\ attempt = 0
  /\ jobs = 0
  /\ done = FALSE
  /\ seenKey = FALSE

StartIdempotent ==
  /\ ~done
  /\ attempt < 2
  /\ IF ~seenKey
       THEN /\ jobs' = jobs + 1
            /\ seenKey' = TRUE
       ELSE UNCHANGED <<jobs, seenKey>>
  /\ attempt' = attempt + 1
  /\ IF attempt = 1 THEN done' = TRUE ELSE UNCHANGED done

Done ==
  /\ done
  /\ UNCHANGED <<attempt, jobs, done, seenKey>>

Next == StartIdempotent \/ Done

AtMostOneJob == jobs <= 1
====
