# Prover 22: Azure APIM Classic Management-Plane Credential Theft

> **Deterministic Reproduction & Formal Invariant Proof**  
> *Target Architecture*: Legacy API Management Control Planes, Static Named Values, OIDC Client Secrets  
> *Incident Impact*: Disclosed and patched Nov 18–19, 2026. Misconfigured Azure API Management (APIM) Classic instances exposed management-plane secret stores, allowing attackers to extract Named Values, OIDC client secrets, subscription keys, and management tokens. Confirmed victims included Norwegian energy giants Equinor and Skagerak Energi, prompting national advisories from Norway's NSM.

## Quickstart
```bash
npm test
# Or from root: npm run test:apim
```

## Verification Receipts (Seed: 42817)
- **Phase 1 (Unpatched):** 2 energy gateways exposed, 6 static secrets extracted, 2 unauthorized downstream token replays. Status: `COMPROMISED`.
- **Phase 2 (Patched):** 6 management-plane enumeration attempts blocked by VNet isolation + RBAC; 0 static secrets, 0 external replays (15-min mTLS Managed Identity leases). Status: `SECURED`.
- **Phase 3 (DISTRIB Formal Proof):** Baseline `BLOCKED` (4 evaluations, ~24.76ms) $\rightarrow$ Hardened `APPROVED` (1,807 evaluations, ~875.52ms, `NO_FAILURE_WITHIN_BOUND`).
