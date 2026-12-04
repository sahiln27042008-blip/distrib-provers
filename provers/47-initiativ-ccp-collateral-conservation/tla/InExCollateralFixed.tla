---- MODULE InExCollateralFixed ----
EXTENDS Integers
VARIABLES ledgerBalance, ccpSettled, settledKey, attempt
vars == <<ledgerBalance, ccpSettled, settledKey, attempt>>
Init == /\ ledgerBalance = 100 /\ ccpSettled = 0 /\ settledKey = FALSE /\ attempt = 0
SettleIdempotent ==
  /\ attempt < 2 /\ attempt' = attempt + 1
  /\ IF ~settledKey /\ ledgerBalance >= 100
       THEN /\ settledKey' = TRUE /\ ccpSettled' = ccpSettled + 100 /\ ledgerBalance' = ledgerBalance - 100
       ELSE UNCHANGED <<settledKey, ccpSettled, ledgerBalance>>
Next == SettleIdempotent \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoNegativeCollateral == ledgerBalance >= 0
====
