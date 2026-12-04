---- MODULE SonesVaultWebhookFixed ----
EXTENDS Naturals
VARIABLES charges, seenMsg, attempt
vars == <<charges, seenMsg, attempt>>
Init == /\ charges = 0 /\ seenMsg = FALSE /\ attempt = 0
DedupYes ==
  /\ attempt < 2 /\ attempt' = attempt + 1
  /\ IF ~seenMsg THEN /\ seenMsg' = TRUE /\ charges' = charges + 1 ELSE UNCHANGED <<seenMsg, charges>>
Next == DedupYes \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleCharge == charges <= 1
====
