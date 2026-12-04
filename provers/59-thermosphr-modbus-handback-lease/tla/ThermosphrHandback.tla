---- MODULE ThermosphrHandback ----
EXTENDS Naturals
VARIABLES handedBack, mpcWroteAfterHandback
vars == <<handedBack, mpcWroteAfterHandback>>
Init == /\ handedBack = FALSE /\ mpcWroteAfterHandback = FALSE
HandBack == /\ ~handedBack /\ handedBack' = TRUE /\ UNCHANGED mpcWroteAfterHandback
StaleMpcWrite == /\ handedBack /\ ~mpcWroteAfterHandback /\ mpcWroteAfterHandback' = TRUE /\ UNCHANGED handedBack
Next == HandBack \/ StaleMpcWrite \/ (mpcWroteAfterHandback /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoWriteAfterHandback == ~mpcWroteAfterHandback
====
