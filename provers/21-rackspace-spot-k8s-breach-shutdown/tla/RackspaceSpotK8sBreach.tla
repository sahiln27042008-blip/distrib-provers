---- MODULE RackspaceSpotK8sBreach ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES credCompromised, roguePodDeployed, crossTenantLeak, detectedBlocked

vars == <<credCompromised, roguePodDeployed, crossTenantLeak, detectedBlocked>>

TypeOK ==
    /\ credCompromised \in BOOLEAN
    /\ roguePodDeployed \in BOOLEAN
    /\ crossTenantLeak \in BOOLEAN
    /\ detectedBlocked \in BOOLEAN

Init ==
    /\ credCompromised = TRUE
    /\ roguePodDeployed = FALSE
    /\ crossTenantLeak = FALSE
    /\ detectedBlocked = Hardened

DeployRoguePod ==
    /\ credCompromised = TRUE
    /\ ~detectedBlocked
    /\ roguePodDeployed' = TRUE
    /\ UNCHANGED <<credCompromised, crossTenantLeak, detectedBlocked>>

ReadCrossTenantSecrets ==
    /\ roguePodDeployed = TRUE
    /\ ~Hardened
    /\ crossTenantLeak' = TRUE
    /\ UNCHANGED <<credCompromised, roguePodDeployed, detectedBlocked>>

Next ==
    \/ DeployRoguePod
    \/ ReadCrossTenantSecrets

Spec == Init /\ [][Next]_vars

\* Safety: A compromised credential must never allow reading another tenant's Kubernetes Secrets.
NoCrossTenantSecretAccess ==
    ~crossTenantLeak

====
