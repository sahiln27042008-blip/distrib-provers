---- MODULE ClaudeCodeAuthCascade ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES authUp, localLeaseValid, meshCompatible, meshCrashed

vars == <<authUp, localLeaseValid, meshCompatible, meshCrashed>>

TypeOK ==
    /\ authUp \in BOOLEAN
    /\ localLeaseValid \in BOOLEAN
    /\ meshCompatible \in BOOLEAN
    /\ meshCrashed \in BOOLEAN

Init ==
    /\ authUp = TRUE
    /\ localLeaseValid = Hardened
    /\ meshCompatible = TRUE
    /\ meshCrashed = FALSE

UpstreamAuthTimeout ==
    /\ authUp = TRUE
    /\ authUp' = FALSE
    /\ IF ~Hardened THEN meshCrashed' = TRUE ELSE UNCHANGED meshCrashed
    /\ UNCHANGED <<localLeaseValid, meshCompatible>>

AgentSimultaneousPush ==
    /\ ~Hardened
    /\ meshCompatible' = FALSE
    /\ meshCrashed' = TRUE
    /\ UNCHANGED <<authUp, localLeaseValid>>

Next ==
    \/ UpstreamAuthTimeout
    \/ AgentSimultaneousPush

Spec == Init /\ [][Next]_vars

\* Safety: Upstream auth timeout or agent rollout must never crash the entire execution mesh.
NoUnstagedMeshCrash ==
    ~meshCrashed

====
