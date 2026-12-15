# Postmortem: Hatchet Go SDK `RestDoer` Bypasses Timeout on `POST` / Mutating Requests

## Target
- **Repo:** `https://github.com/hatchet-dev/hatchet`
- **Files:**
  - `pkg/client/client.go:400` (`retry.NewRestDoer(&http.Client{})`)
  - `pkg/client/retry/rest.go:80-82` (`RestDoer.Do`)

## Root Cause
`pkg/client/client.go:400` initializes `NewRestDoer(&http.Client{})` with `Timeout: 0`. Inside `RestDoer.Do` (`pkg/client/retry/rest.go:80-82`):
```go
if !isRequestEligibleForRetry(req) {
    return d.inner.Do(req)
}
```
While retryable `GET`/`HEAD` requests use `d.headerTimeoutInner` (`restPerAttemptTimeout`), all `POST`/`PUT`/`PATCH`/`DELETE` requests bypass `headerTimeoutInner` and execute directly on `d.inner` (`Timeout: 0`), hanging indefinitely on a silent packet drop when `context.Background()` is used.

## Fix
Set a bounded timeout on the underlying `http.Client` (e.g. `&http.Client{Timeout: 30 * time.Second}`) or route non-retryable calls through `d.headerTimeoutInner.Do(req)`.
