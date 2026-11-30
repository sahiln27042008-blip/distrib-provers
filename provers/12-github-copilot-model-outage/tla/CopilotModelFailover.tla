---- MODULE CopilotModelFailover ----
EXTENDS Naturals

CONSTANTS Hardened, Agents
VARIABLES primaryHealthy, fallbackHealthy, agentState, breakerOpen

vars == <<primaryHealthy, fallbackHealthy, agentState, breakerOpen>>

TypeOK ==
    /\ primaryHealthy \in BOOLEAN
    /\ fallbackHealthy \in BOOLEAN
    /\ agentState \in [Agents -> {"RUNNING", "FROZEN", "FAILED_OVER"}]
    /\ breakerOpen \in BOOLEAN

Init ==
    /\ primaryHealthy = TRUE
    /\ fallbackHealthy = TRUE
    /\ agentState = [a \in Agents |-> "RUNNING"]
    /\ breakerOpen = FALSE

PrimarySlowHang ==
    /\ primaryHealthy = TRUE
    /\ primaryHealthy' = FALSE
    /\ UNCHANGED <<fallbackHealthy, agentState, breakerOpen>>

AgentCallModel(a) ==
    /\ agentState[a] = "RUNNING"
    /\ IF ~primaryHealthy
       THEN IF Hardened /\ fallbackHealthy
            THEN /\ breakerOpen' = TRUE
                 /\ agentState' = [agentState EXCEPT ![a] = "FAILED_OVER"]
            ELSE /\ agentState' = [agentState EXCEPT ![a] = "FROZEN"]
                 /\ UNCHANGED breakerOpen
       ELSE UNCHANGED <<agentState, breakerOpen>>
    /\ UNCHANGED <<primaryHealthy, fallbackHealthy>>

Next ==
    \/ PrimarySlowHang
    \/ \E a \in Agents : AgentCallModel(a)

Spec == Init /\ [][Next]_vars

\* Safety: Autonomous background agents must never freeze when a healthy fallback model exists.
NoTotalAgentFreeze ==
    ~(~primaryHealthy /\ fallbackHealthy /\ \E a \in Agents : agentState[a] = "FROZEN")

====
