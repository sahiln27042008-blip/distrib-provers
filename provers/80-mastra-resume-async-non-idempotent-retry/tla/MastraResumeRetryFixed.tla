---- MODULE MastraResumeRetryFixed ----
EXTENDS Integers

VARIABLES runStatus, retryStatus

Init ==
  /\ runStatus = "SUSPENDED"
  /\ retryStatus = 0

ResumeAndRst ==
  /\ runStatus = "SUSPENDED"
  /\ runStatus' = "SUCCESS"
  /\ UNCHANGED retryStatus

RetryResumeIdempotent ==
  /\ runStatus = "SUCCESS"
  /\ retryStatus = 0
  /\ retryStatus' = 200
  /\ UNCHANGED runStatus

Done ==
  /\ retryStatus # 0
  /\ UNCHANGED <<runStatus, retryStatus>>

Next == ResumeAndRst \/ RetryResumeIdempotent \/ Done

IdempotentResumeSuccess == retryStatus # 500
====
