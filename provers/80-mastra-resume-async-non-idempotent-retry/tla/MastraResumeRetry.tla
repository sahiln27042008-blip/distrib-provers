---- MODULE MastraResumeRetry ----
EXTENDS Integers

VARIABLES runStatus, retryStatus

Init ==
  /\ runStatus = "SUSPENDED"
  /\ retryStatus = 0

ResumeAndRst ==
  /\ runStatus = "SUSPENDED"
  /\ runStatus' = "SUCCESS"
  /\ UNCHANGED retryStatus

RetryResume ==
  /\ runStatus = "SUCCESS"
  /\ retryStatus = 0
  /\ retryStatus' = 500
  /\ UNCHANGED runStatus

Done ==
  /\ retryStatus # 0
  /\ UNCHANGED <<runStatus, retryStatus>>

Next == ResumeAndRst \/ RetryResume \/ Done

IdempotentResumeSuccess == retryStatus # 500
====
