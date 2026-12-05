# Aeon / PipeOps (`PipeOpsHQ/pipeops-mcp`) — Drained-Body Retry & Duplicate Deploy

- **Target:** `internal/mcp/tools.go` (`deployProjectTool`, line 4968) & `pipeops-go-sdk@v0.18.5/pipeops/client.go` (`Do`, lines 389–466)
- **Fault Classes:** `IDEMPOTENCY`, `RESPONSE`

## Live Wiretrap Reproduction (`http://127.0.0.1:8080/trap/pipeops`)
1. `deployProjectTool` sent `POST /project/redeploy/proj-1` (58-byte JSON body).
2. Wiretrap paused the post-commit `RESPONSE` (`frame-2`) and injected `TCP RST`.
3. `Client.Do` retried 3 more times via `defaultRetryPolicy`, failing with:
   `request failed after 4 attempts: ... http: ContentLength=58 with Body length 0`
   because `NewRequest` does not set `req.GetBody`.
4. The server already committed attempt 1 (`deployCalls=1`, `Idempotency-Key=""`), so an AI caller retrying on the error triggers a duplicate production deploy.

## Fix
- Set `req.GetBody` in `Client.NewRequest` (or disable automatic retries on non-idempotent `POST`s without an `Idempotency-Key`).
- Pass an `Idempotency-Key` from `deploy_project` / `deploy_project_from_image` / `redeploy_project_group_apps`.
