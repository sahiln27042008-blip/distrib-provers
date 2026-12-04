---- MODULE ThermosphrHandbackFixed ----
EXTENDS Naturals
VARIABLES handedBack, mpcWroteAfterHandback, epoch
vars == <<handedBack, mpcWroteAfterHandback, epoch>>
Init == /\ handedBack = FALSE /\ mpcWroteAfterHandback = FALSE /\ epoch = 1
HandBack == /\ ~handedBack /\ handedBack' = TRUE /\ epoch' = epoch + 1 /\ UNCHANGED mpcWroteAfterHandback
Next == HandBack \/ (handedBack /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoWriteAfterHandback == ~mpcWroteAfterHandback
====
