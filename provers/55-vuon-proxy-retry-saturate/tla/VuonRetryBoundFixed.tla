---- MODULE VuonRetryBoundFixed ----
EXTENDS Naturals
VARIABLES retries, circuitOpen
vars == <<retries, circuitOpen>>
Init == /\ retries = 0 /\ circuitOpen = FALSE
RetryBounded == /\ retries < 3 /\ retries' = retries + 1 /\ circuitOpen' = (retries + 1 = 3)
Next == RetryBounded \/ (retries = 3 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
WithinRetryBudget == retries <= 3
====
