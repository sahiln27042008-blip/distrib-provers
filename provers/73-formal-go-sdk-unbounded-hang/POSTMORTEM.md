# 73 — Formal (`formalco/go-sdk`) Unbounded HTTP Hang

- **Target:** `formalco/go-sdk` — `client.go:76-78` (`New`)
- **Bug:** When callers construct `formal.New(formal.WithAPIKey(...))` without `WithHTTPClient(...)`, `client.go:78` allocates `httpClient = &http.Client{}` with `Timeout: 0` (no request timeout).
- **Live Wiretrap Proof:** Pointed unmodified `formal.New(...)` at `http://127.0.0.1:8080/trap/formal` and injected `drop` (`C2_OMISSION`) on `POST /core.v1.UserService/CreateBlockedUser`. The RPC remained blocked past `10029ms` (`FORMAL_SDK_HUNG: still blocked after 10029ms with Timeout=0 under Wiretrap drop`).
- **Fix:** Default `httpClient` to a bounded timeout (e.g., `&http.Client{Timeout: 30 * time.Second}`) in `client.go:78`.
