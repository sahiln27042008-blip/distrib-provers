/**
 * Rackspace Spot Multi-Tenant Kubernetes Breach & Forced Shutdown: Unpatched Simulation
 * 
 * Recreates the Nov 17-24, 2026 incident chain:
 * 1. Attacker authenticates to Spot Kubernetes management plane via compromised creds (T1078).
 * 2. Missing east-west tenant isolation lets attacker deploy rogue pods and read Secrets
 *    (kubeconfigs, TLS certs, DB creds, OAuth tokens) across all customer tenants.
 * 3. 24h detection gap (Nov 17 -> Nov 18 customer report) leads to permanent Dec 8 shutdown.
 */

export interface TenantCluster {
  tenantId: string
  secretsExposed: string[]
  roguePodsDeployed: number
  evacuationReady: boolean
}

export interface UnpatchedRackspaceResult {
  totalTenants: number
  compromisedTenants: number
  stolenSecretsCount: number
  roguePodsCount: number
  detectionDelayHours: number
  platformShutdownTriggered: boolean
  status: 'COMPROMISED_SHUTDOWN' | 'ISOLATED_SECURED'
}

export class RackspaceSpotUnpatched {
  private tenants: TenantCluster[] = []

  constructor(tenantCount = 40) {
    for (let i = 1; i <= tenantCount; i++) {
      this.tenants.push({
        tenantId: `spot-tenant-${i.toString().padStart(3, '0')}`,
        secretsExposed: [],
        roguePodsDeployed: 0,
        evacuationReady: false
      })
    }
  }

  public executeBreach(compromisedAdminLeaseValid: boolean): UnpatchedRackspaceResult {
    if (!compromisedAdminLeaseValid) {
      return {
        totalTenants: this.tenants.length,
        compromisedTenants: 0,
        stolenSecretsCount: 0,
        roguePodsCount: 0,
        detectionDelayHours: 0,
        platformShutdownTriggered: false,
        status: 'ISOLATED_SECURED'
      }
    }

    let stolenSecrets = 0
    let roguePods = 0

    // Flaw: Single compromised management-plane credential traverses all tenant namespaces
    for (const tenant of this.tenants) {
      tenant.roguePodsDeployed = 1
      roguePods++
      tenant.secretsExposed.push('kubeconfig', 'tls-cert', 'db-creds', 'oauth-refresh-token')
      stolenSecrets += 4
    }

    return {
      totalTenants: this.tenants.length,
      compromisedTenants: this.tenants.length,
      stolenSecretsCount: stolenSecrets,
      roguePodsCount: roguePods,
      detectionDelayHours: 24, // Nov 17 breach -> Nov 18 customer report
      platformShutdownTriggered: true, // Dec 8 permanent shutdown
      status: 'COMPROMISED_SHUTDOWN'
    }
  }
}
