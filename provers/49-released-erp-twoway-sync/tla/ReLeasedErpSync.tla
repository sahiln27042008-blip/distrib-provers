---- MODULE ReLeasedErpSync ----
EXTENDS Naturals
VARIABLES erpPostings, attempt
vars == <<erpPostings, attempt>>
Init == /\ erpPostings = 0 /\ attempt = 0
RetryOn429 == /\ attempt < 2 /\ attempt' = attempt + 1 /\ erpPostings' = erpPostings + 1
Next == RetryOn429 \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SinglePosting == erpPostings <= 1
====
