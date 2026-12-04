---- MODULE InExCollateral ----
EXTENDS Integers
VARIABLES ledgerBalance, ccpSettled, attempt
vars == <<ledgerBalance, ccpSettled, attempt>>
Init == /\ ledgerBalance = 100 /\ ccpSettled = 0 /\ attempt = 0
SettleRetry == /\ attempt < 2 /\ attempt' = attempt + 1 /\ ccpSettled' = ccpSettled + 100 /\ ledgerBalance' = ledgerBalance - 100
Next == SettleRetry \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoNegativeCollateral == ledgerBalance >= 0
====
