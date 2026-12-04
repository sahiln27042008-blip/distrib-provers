---- MODULE SonesVaultWebhook ----
EXTENDS Naturals
VARIABLES charges, attempt
vars == <<charges, attempt>>
Init == /\ charges = 0 /\ attempt = 0
RedeliverYes == /\ attempt < 2 /\ attempt' = attempt + 1 /\ charges' = charges + 1
Next == RedeliverYes \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleCharge == charges <= 1
====
