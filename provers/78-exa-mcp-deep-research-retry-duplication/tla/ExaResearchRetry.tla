---- MODULE ExaResearchRetry ----
EXTENDS Integers

VARIABLES attempt, jobs, done

Init ==
  /\ attempt = 0
  /\ jobs = 0
  /\ done = FALSE

StartAnd503 ==
  /\ ~done
  /\ attempt = 0
  /\ jobs' = jobs + 1
  /\ attempt' = 1
  /\ UNCHANGED done

RetryAndSuccess ==
  /\ ~done
  /\ attempt = 1
  /\ jobs' = jobs + 1
  /\ done' = TRUE
  /\ UNCHANGED attempt

Done ==
  /\ done
  /\ UNCHANGED <<attempt, jobs, done>>

Next == StartAnd503 \/ RetryAndSuccess \/ Done

AtMostOneJob == jobs <= 1
====
