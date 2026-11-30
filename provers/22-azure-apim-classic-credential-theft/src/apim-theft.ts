/**
 * Azure APIM Classic Credential Theft: Unpatched Simulation
 * 
 * Recreates the Nov 18-24, 2026 disclosure:
 * 1. Misconfigured APIM Classic exposes management-plane access from public/untrusted paths.
 * 2. Attackers extract Named Values, OIDC client secrets, subscription keys, and mgmt tokens.
 * 3. Non-expiring static secrets allow direct replay against downstream energy backends
 *    (Equinor / Skagerak Energi).
 */

export interface ApimTenant {
  tenantName: string
  namedValuesSecret: string
  oidcClientSecret: string
  subscriptionKey: string
  tokenTtlSeconds: number
}

export interface UnpatchedApimResult {
  exposedTenants: number
  stolenStaticSecrets: number
  unauthorizedDownstreamReplays: number
  status: 'COMPROMISED' | 'SECURED'
}

export class AzureApimClassicUnpatched {
  private tenants: ApimTenant[] = [
    {
      tenantName: 'Equinor-Energy-Gateway',
      namedValuesSecret: 'nv_prod_db_conn_static_991a',
      oidcClientSecret: 'oidc_sec_static_882b',
      subscriptionKey: 'sub_key_static_773c',
      tokenTtlSeconds: 31536000 // Static / non-expiring
    },
    {
      tenantName: 'Skagerak-Energi-Gateway',
      namedValuesSecret: 'nv_grid_ops_static_441d',
      oidcClientSecret: 'oidc_sec_static_552e',
      subscriptionKey: 'sub_key_static_663f',
      tokenTtlSeconds: 31536000
    }
  ]

  public runExploit(): UnpatchedApimResult {
    let stolen = 0
    let replays = 0

    // Flaw 1: Management-plane secrets readable via misconfigured Classic tier
    for (const t of this.tenants) {
      if (t.namedValuesSecret && t.oidcClientSecret && t.subscriptionKey) {
        stolen += 3
        // Flaw 2: Static secrets do not expire or bind to mTLS/ephemeral leases
        replays += 1
      }
    }

    return {
      exposedTenants: this.tenants.length,
      stolenStaticSecrets: stolen,
      unauthorizedDownstreamReplays: replays,
      status: stolen > 0 ? 'COMPROMISED' : 'SECURED'
    }
  }
}
