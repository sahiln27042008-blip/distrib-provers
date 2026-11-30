/**
 * Hex.pm Deserialized Struct RCE & Rolling Restart Skew: Unpatched Simulation
 * 
 * Recreates the exact Nov 23, 2026 (18:16-18:29 UTC) incident chain:
 * 1. Pre-auth ETF parser (non_executable_binary_to_term [:safe]) allows __struct__ maps.
 * 2. Plug.MethodOverride calls fetch/2 on fake struct -> UndefinedFunctionError.
 * 3. Sentry / JSON logger invokes Inspect -> Ecto.Query.DynamicExpr -> DBConnection.Stream.
 * 4. Error path executes attacker-supplied :log {m, f, a} MFA tuple (RCE as BEAM user).
 * 5. Rolling restart at 18:28 UTC boots 3 nodes still on the vulnerable build.
 */

export interface ErlangTermRequest {
  requestId: string
  contentType: 'application/vnd.hex+erlang' | 'application/json'
  authenticated: boolean
  payload: {
    _method?: {
      __struct__: string
      binding?: {
        __struct__: string
        logMfa?: [string, string, string[]]
      }
    }
  }
}

export interface WebNode {
  nodeId: string
  buildCommit: string
  restartedAt1828Utc: boolean
  compromisedRceCount: number
}

export interface UnpatchedHexpmResult {
  totalRequests: number
  vulnerableNodesCount: number
  restartedStaleNodes: number
  rceExecutions: number
  potentialDbSecretReads: number
  status: 'COMPROMISED' | 'SECURED'
}

export class HexpmClusterUnpatched {
  private nodes: WebNode[] = []

  constructor() {
    // 6 web servers; 3 restarted at 18:28 UTC still on vulnerable pre-379b0a2 build
    for (let i = 1; i <= 6; i++) {
      this.nodes.push({
        nodeId: `hex-web-${i}`,
        buildCommit: 'pre-379b0a2-2016-latent',
        restartedAt1828Utc: i > 3,
        compromisedRceCount: 0
      })
    }
  }

  private decodePreAuthErlangTerm(req: ErlangTermRequest): unknown {
    // Flaw 1: [:safe] blocks new atoms/functions, but permits maps with __struct__ keys
    return req.payload
  }

  private invokeInspectErrorLogger(stackArg: unknown, node: WebNode): boolean {
    const structArg = stackArg as ErlangTermRequest['payload']['_method']
    if (
      structArg?.__struct__ === 'Elixir.Ecto.Query.DynamicExpr' &&
      structArg.binding?.__struct__ === 'Elixir.DBConnection.Stream' &&
      Array.isArray(structArg.binding.logMfa)
    ) {
      // Flaw 3 & 4: DynamicExpr enumerates binding without is_list/1 check;
      // DBConnection.Stream error path invokes attacker :log {m, f, a} MFA tuple
      node.compromisedRceCount++
      return true
    }
    return false
  }

  public runAttack(requests: ErlangTermRequest[]): UnpatchedHexpmResult {
    let rceCount = 0

    requests.forEach((req, idx) => {
      const node = this.nodes[idx % this.nodes.length]
      const decoded = this.decodePreAuthErlangTerm(req) as ErlangTermRequest['payload']

      // Flaw 2: Plug.MethodOverride calls fetch/2 on fake struct -> raises UndefinedFunctionError
      if (decoded._method && decoded._method.__struct__) {
        // Error handler (Sentry / JSON logger) inspects stack frame arguments
        if (this.invokeInspectErrorLogger(decoded._method, node)) {
          rceCount++
        }
      }
    })

    return {
      totalRequests: requests.length,
      vulnerableNodesCount: this.nodes.filter(n => n.buildCommit.startsWith('pre-379b0a2')).length,
      restartedStaleNodes: this.nodes.filter(n => n.restartedAt1828Utc && n.compromisedRceCount > 0).length,
      rceExecutions: rceCount,
      potentialDbSecretReads: rceCount > 0 ? 1 : 0, // Emails, bcrypt hashes, API keys, 2FA secrets
      status: rceCount > 0 ? 'COMPROMISED' : 'SECURED'
    }
  }
}
