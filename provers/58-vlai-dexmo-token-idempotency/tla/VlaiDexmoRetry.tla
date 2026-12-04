---- MODULE VlaiDexmoRetry ----
EXTENDS Naturals
VARIABLES executions, attempt
vars == <<executions, attempt>>
Init == /\ executions = 0 /\ attempt = 0
RetryNoKey == /\ attempt < 2 /\ attempt' = attempt + 1 /\ executions' = executions + 1
Next == RetryNoKey \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleExecution == executions <= 1
====
