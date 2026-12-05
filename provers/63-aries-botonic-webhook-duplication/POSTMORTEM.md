# Aries Global (`hubtype/botonic` · `packages/botonic-core`) — Webhook Duplication & Unbounded Timeouts

- **Target:** `packages/botonic-core/src/hubtype-service.ts` (lines 239–257) & `handoff.ts` (lines 319, 334, 350)
- **Fault Classes:** `IDEMPOTENCY`, `RESPONSE`

## Live Wiretrap Reproduction (`http://127.0.0.1:8080/trap/aries`)
1. **Post-Commit `TCP RST` on `HubtypeService.postMessage`:** Wiretrap injected `rst` on `RESPONSE` (`frame-66`) after backend commit. `handleUnsentInput` emitted `ack: 0`, and client retry produced `messagesCount: 2` (`idempotencyKey: null`).
2. **21s Stall on `getAvailableAgentsByQueue`:** Missing `timeout` in `axios(...)` hung for `21,167 ms` (`frame-73`).

## Fix
- Pass `timeout: contextDefaults(context).timeoutMs` on all `axios` calls in `handoff.ts` and `hubtype-service.ts`.
- Send `Idempotency-Key: message.id` on `postMessage` and deduplicate server-side.
