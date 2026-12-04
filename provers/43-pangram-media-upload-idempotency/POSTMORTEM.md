# Prover 43: Pangram SDK Media Upload Idempotency & Bulk Pagination Recovery

- **Target:** `pangramlabs/pangram-sdk` (commit `ea7b566`)
- **Files:** `pangram/media.py` (lines 107–140), `pangram/text_classifier.py` (lines 522–541)
- **DISTRIB Invariants:** `IDEMPOTENCY`, `CONSERVATION`, `RESPONSE`

## What Goes Wrong

1. In `pangram/media.py` (`_media_submit`, lines 107–129), `submit_image()` and `submit_video()` (up to 500 MiB uploads) send `requests.post(...)` **without an `Idempotency-Key` header** (unlike `submit_bulk` in `text_classifier.py:379`). If the network drops after the server accepts the upload, `_media_submit` raises `MediaRequestError` with `"It may have been accepted; the SDK has not retried the upload."` Any caller retry risks double-charging credits and creating a duplicate task.
2. In `pangram/text_classifier.py` (`get_bulk_results`, lines 528–535), pagination loops over `/bulk/{bulk_id}/results` with no per-page retry on 429/5xx and no partial-result preservation, so a transient error on page N discards pages 1..N-1.

## Verification

- **Deterministic Prover (`npm test`):** Reproduces double-charging on a dropped 202 response and proves `Idempotency-Key` deduplication preserves `creditsCharged == 1`.
- **TLA+ TLC (`tla/PangramMediaIdempotency.tla`):** Violates `NoDoubleCharge` in 3 states (`creditsCharged = 2`).
- **TLA+ TLC Fixed (`tla/PangramMediaIdempotencyFixed.tla`):** `No error has been found` across all reachable states.
- **DISTRIB Advanced:** `audit` returns `BLOCKED`; `verify` with ablations returns `APPROVED`.
