# Postmortem: Dagger `cloud_exporters.go` Unbounded `http.Client` Hang

## Target
- **Repository:** `dagger/dagger`
- **Files:** `engine/telemetry/cloud_export_sequence.go:62`, `engine/telemetry/cloud_exporters.go:170`

## Root Cause
`exportSequencer.httpClient()` (`cloud_export_sequence.go:62`) and `cloud_exporters.go:170` construct `&http.Client{Transport: ...}` with no `Timeout` field (`Timeout: 0`). On a stalled socket or half-open proxy, cloud telemetry export hangs indefinitely.

## Fix
Set `Timeout: 15 * time.Second` on both `http.Client` instances so stalled export calls fail fast.
