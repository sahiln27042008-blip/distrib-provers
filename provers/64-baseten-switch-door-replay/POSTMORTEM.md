# Baseten (`basetenlabs/baseten-switch`) — Door Failover Replay & Unbounded Timeouts

- **Target:** `gateway/internal/door/door.go` (lines 245–247, 507–528, 555) & `gateway/internal/auth/oauth.go` (lines 68, 130)
- **Fault Classes:** `IDEMPOTENCY`, `RESPONSE`

## Live Wiretrap Reproduction (`http://127.0.0.1:8080/trap/baseten`)
1. **Post-Commit `TCP RST` on `Door.ServeHTTP`:** Wiretrap injected `rst` on `RESPONSE` (`frame-94`) after router commit. `Door` tripped and replayed `bodyBuf` to `serveFallback()`, returning `200 OK` (`msg_fallback_1`) with `Committed on router=1, Committed on fallback=1 (TOTAL=2)`.
2. **21s Stall on Fallback:** `d.client` (`Timeout: 0`, no `ResponseHeaderTimeout`) hung for `21.106s` (`frame-99`).

## Fix
- Add `ResponseHeaderTimeout` on `d.client` and a bounded `http.Client` in `oauth.go`.
- Propagate/enforce `Idempotency-Key` or restrict blind `POST` replay across failover.
