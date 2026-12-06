# Acutronic Group (`robotics/acutrol`) — Unbounded Socket Lock & ValueError Crash

- **Target:** `acutrol.py` (lines 15–18, 45–52)
- **Fault Classes:** `RESPONSE`, `CHANNEL`

## Live Wiretrap + Real AI Agent Reproduction (`http://127.0.0.1:8080/trap/acutrol`)
1. Baseline `POST /status` succeeded (`velocity: 0.02617993875, position: 0.02617993875`).
2. After `TCP RST` on the rate-table socket (`19888`), `send_command` returned `""` and `status()` crashed with:
   `ValueError: could not convert string to float: ''`
3. Because `self.sock` has no `settimeout()`, a stalled rate-table frame holds `self.L` indefinitely, blocking all concurrent callers.

## Fix
- Call `self.sock.settimeout(...)`, read until `\r\n` framing boundary, and raise a typed error/reconnect on empty/truncated responses before `float(...)`.
