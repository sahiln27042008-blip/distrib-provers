# Prover 72: Tuner `tuner-pipecat-sdk-python` Silent Call & Recording Loss on Transient 503

- **Target:** `usetuner/tuner-pipecat-sdk-python` (`src/tuner_pipecat_sdk/client.py` lines 53–95, `src/tuner_pipecat_sdk/_base.py` lines 772–795)
- **DISTRIB Invariants:** `RESPONSE`, `IDEMPOTENCY`, `RECOVERY`

## What Goes Wrong
1. `post_call` (`client.py` lines 53–95) sends a single `httpx.AsyncClient(timeout=15).post(...)` request with zero retries on transient `502`/`503`/`504`/`429` or `httpx.RequestError`, even though the API already deduplicates by `call_id` (`409` handling at line 57). A single `503` drops the entire call transcript and returns `None` to `_emit_recording_upload`, permanently skipping the `recording_upload` S3 upload callback.
2. Lines 60, 68, 77, 85, and 92 log `config.call_id` (`None` when unset) instead of `payload.call_id` (line 42).

## Live Wiretrap + AI Agent Reproduction
- **Baseline (`tuner-base-1`):** `200`, `recording_upload` returned (`https://s3.example/upload`), `sdk_log: "[tuner] POST -> 200 call_id=None"`.
- **Fault (`frame-6` `inject_503` on `/api/v1/public/call`):** `502`, `recording_upload: null`, `sdk_log: "[tuner] failed to deliver call None: HTTP Error 503: Service Unavailable"`, `attempts: 1` (zero retries).

## Verification
- **TypeScript Harness (`node src/test-harness.ts`):** `PASS`
- **TLA+ TLC (`tla/TunerCallDrop.tla`):** Violates `SurvivesTransient503` in 2 states.
- **TLA+ TLC Fixed (`tla/TunerCallDropFixed.tla`):** `Model checking completed. No error has been found.`
