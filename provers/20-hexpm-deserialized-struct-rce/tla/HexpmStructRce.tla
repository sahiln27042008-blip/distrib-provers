---- MODULE HexpmStructRce ----
EXTENDS Naturals

CONSTANTS Hardened, Nodes
VARIABLES nodePatched, payloadDecoded, loggerExecutedRce

vars == <<nodePatched, payloadDecoded, loggerExecutedRce>>

TypeOK ==
    /\ nodePatched \in [Nodes -> BOOLEAN]
    /\ payloadDecoded \in BOOLEAN
    /\ loggerExecutedRce \in BOOLEAN

Init ==
    /\ nodePatched = [n \in Nodes |-> Hardened]
    /\ payloadDecoded = FALSE
    /\ loggerExecutedRce = FALSE

DecodeStructPayload(n) ==
    /\ ~nodePatched[n]
    /\ payloadDecoded' = TRUE
    /\ loggerExecutedRce' = TRUE
    /\ UNCHANGED nodePatched

Next ==
    \E n \in Nodes : DecodeStructPayload(n)

Spec == Init /\ [][Next]_vars

\* Safety: Untrusted deserialized structs must never trigger RCE in error loggers on any node.
NoRceOrUnpatchedNode ==
    ~loggerExecutedRce

====
