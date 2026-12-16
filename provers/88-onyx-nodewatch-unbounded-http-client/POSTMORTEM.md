# Postmortem: Onyx `nodewatch.go` Unbounded `http.Client` Hang

## Target
- **Repository:** `onyx-dot-app/onyx`
- **File:** `microvm/internal/nodewatch/nodewatch.go:151`

## Root Cause
`InCluster` constructs `&http.Client{Transport: &http.Transport{...}}` without setting `Timeout`, defaulting to `0` (infinite wait). On a stalled node or kubelet socket, health/watch calls hang indefinitely.

## Fix
Set `Timeout: 15 * time.Second` on `http.Client` (and `DialContext` timeout on `http.Transport`) so stalled nodewatch requests fail fast.
