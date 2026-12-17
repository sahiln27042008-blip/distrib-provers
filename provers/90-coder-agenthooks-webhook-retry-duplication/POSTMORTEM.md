# Postmortem: Coder `agenthooks/dispatch/dispatcher.go` Unkeyed Retry & Unbounded `http.Client`

## Target
- **Repository:** `coder/coder`
- **Files:** `coderd/x/agenthooks/dispatch/dispatcher.go:171, 384`, `coderd/notifications/dispatch/webhook.go:57`

## Root Cause
`dispatcher.go:384` retries `POST d.hookURL` (`for attempt := range 2`) without attaching an `Idempotency-Key` header, so a post-commit `TCP RST` or gateway timeout delivers the webhook twice (`actualDeliveries: 2`, `expectedDeliveries: 1`). Additionally, `dispatcher.go:171` (`&http.Client{}`) and `webhook.go:57` (`&http.Client{Transport: rt}`) omit a default `Timeout`.

## Fix
Generate a deterministic `Idempotency-Key` before the retry loop in `dispatcher.go:384` and set a bounded `Timeout` on both default `http.Client` instances.
