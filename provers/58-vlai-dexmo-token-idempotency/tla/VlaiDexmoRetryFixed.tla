---- MODULE VlaiDexmoRetryFixed ----
EXTENDS Naturals
VARIABLES executions, seenKey, attempt
vars == <<executions, seenKey, attempt>>
Init == /\ executions = 0 /\ seenKey = FALSE /\ attempt = 0
RetryWithKey ==
  /\ attempt < 2 /\ attempt' = attempt + 1
  /\ IF ~seenKey THEN /\ seenKey' = TRUE /\ executions' = executions + 1 ELSE UNCHANGED <<seenKey, executions>>
Next == RetryWithKey \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleExecution == executions <= 1
====
