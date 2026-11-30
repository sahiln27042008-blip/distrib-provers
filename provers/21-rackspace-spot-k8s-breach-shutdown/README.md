# Prover 21: Rackspace Spot Multi-Tenant Kubernetes Breach & Permanent Shutdown

> **Deterministic Reproduction & Formal Invariant Proof**  
> *Target Architecture*: Multi-Tenant Kubernetes Management Planes, Shared etcd Secrets, Cross-Tenant Pod Scheduling  
> *Incident Impact*: On Nov 17, 2026, attackers authenticated to the Rackspace Spot Kubernetes management plane using compromised credentials (`T1078`), deployed rogue pods, and read multi-tenant Secrets (kubeconfigs, TLS certs, DB credentials, OAuth tokens) across customer clusters. Discovered Nov 18 via customer report; Rackspace elected to permanently shut down the Spot platform on Dec 8, 2026, giving customers 2 weeks to evacuate.

## Quickstart
```bash
npm test
# Or from root: npm run test:rackspace
```

## Verification Receipts (Seed: 42817)
- **Phase 1 (Unpatched):** 40 of 40 tenants compromised, 160 cross-tenant secrets exposed, 40 rogue pods deployed, 24h detection gap. Status: `COMPROMISED_SHUTDOWN`.
- **Phase 2 (Patched):** 160 cross-tenant secret reads blocked by tenant-isolated KMS + RBAC; 40 of 40 workloads evacuated cleanly within 14-day SLA. Status: `ISOLATED_SECURED`.
- **Phase 3 (DISTRIB Formal Proof):** Baseline `BLOCKED` (4 evaluations, ~25.04ms) $\rightarrow$ Hardened `APPROVED` (1,807 evaluations, ~939.87ms, `NO_FAILURE_WITHIN_BOUND`).
