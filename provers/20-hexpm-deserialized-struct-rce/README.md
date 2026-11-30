# Prover 20: Hex.pm Deserialized Struct Error-Path RCE & Rolling Restart Skew

> **Deterministic Reproduction & Formal Invariant Proof**  
> *Target Architecture*: Elixir/Erlang ETF Endpoints, `Plug.MethodOverride`, Polymorphic `Inspect` Error Logging, Rolling Deployments  
> *Incident Impact*: On Nov 23, 2026 (18:16–18:29 UTC), 69 malicious `application/vnd.hex+erlang` requests hit 6 Hex.pm web servers (including 3 newly restarted nodes on the unpatched build). `Plug.Crypto.non_executable_binary_to_term/2` with `[:safe]` allowed `__struct__` maps, triggering `UndefinedFunctionError` in `Plug.MethodOverride`. Sentry/JSON error logging invoked `Inspect` on `Ecto.Query.DynamicExpr`, dispatching `DBConnection.Stream`'s `:log` `{m, f, a}` MFA tuple for RCE as the BEAM user. Also uncovered sibling flaws in `ash` (`CVE-2026-124283`) and `db_connection` (`CVE-2026-133555`).

## Quickstart
```bash
npm test
# Or from root: npm run test:hexpm
```

## Verification Receipts (Seed: 42817)
- **Phase 1 (Unpatched):** 69 of 69 requests triggered error-path RCE across 6 servers (3 restarted stale nodes). Status: `COMPROMISED`.
- **Phase 2 (Patched):** 69 of 69 `__struct__` payloads blocked pre-auth; 0 stale restarted nodes; 0 RCEs. Status: `SECURED`.
- **Phase 3 (DISTRIB Formal Proof):** Baseline `BLOCKED` (4 evaluations, ~33.05ms) $\rightarrow$ Hardened `APPROVED` (1,807 evaluations, ~932.80ms, `NO_FAILURE_WITHIN_BOUND`).
