---- MODULE ReLeasedErpSyncFixed ----
EXTENDS Naturals
VARIABLES erpPostings, seenPayment, attempt
vars == <<erpPostings, seenPayment, attempt>>
Init == /\ erpPostings = 0 /\ seenPayment = FALSE /\ attempt = 0
RetryWithKey ==
  /\ attempt < 2 /\ attempt' = attempt + 1
  /\ IF ~seenPayment THEN /\ seenPayment' = TRUE /\ erpPostings' = erpPostings + 1 ELSE UNCHANGED <<seenPayment, erpPostings>>
Next == RetryWithKey \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SinglePosting == erpPostings <= 1
====
