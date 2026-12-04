---- MODULE VuonRetryBound ----
EXTENDS Naturals
VARIABLES retries
Init == retries = 0
RetryLoop == retries < 5 /\ retries' = retries + 1
Next == RetryLoop \/ (retries = 5 /\ UNCHANGED retries)
Spec == Init /\ [][Next]_retries
WithinRetryBudget == retries <= 3
====
