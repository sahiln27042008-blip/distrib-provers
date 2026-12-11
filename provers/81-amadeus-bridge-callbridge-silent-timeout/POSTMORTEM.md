# Postmortem: Amadeus Bridge Relayer Silently Drops Orders on `submit_and_wait` Timeout

## Target
- **Repo:** `https://github.com/amadeusprotocol/node`
- **Files:**
  - `bridge/relayer/src/amadeus.js:89-99` (`Amadeus.callBridge`)
  - `bridge/relayer/src/evm.js:200,210-217` (`deliverToAmadeus`)
  - `bridge/relayer/worker/index.js:185-188` (`Relay.work`)
  - `ex/lib/api/api_tx.ex:122-131` (`API.TX.submit_and_wait`)

## Root Cause
`API.TX.submit_and_wait` returns **HTTP 200** with `{ error: "timeout", hash, metadata: null, receipt: null }` when a transaction is not finalized within 6 seconds (60 x 100ms), or `{ error: "<txpool_error>" }` if `TXPool.insert_and_broadcast` rejects it.

In `bridge/relayer/src/amadeus.js:95-98`:
```js
const res = await this.sdk.transaction.submitAndWait(txPacked, { finalized: true })
const ok = res?.receipt?.success ?? res?.result?.success ?? res?.success
if (ok === false) throw new Error(`Bridge.call ${op} ${txHash}: ...`)
return { txHash, res }
```
When `res` is `{ error: "timeout", receipt: null }`, `ok` evaluates to `undefined` (not `false`), so `callBridge()` **does not throw**. `evm.js:210` treats the delivery as successful and `worker/index.js:187` deletes `q:<chain>:<n>` from Durable Object storage even though the transaction never finalized on Amadeus.

## Fix
Check `res?.error !== 'ok'` and `ok !== true` in `callBridge()`:
```js
if (res?.error !== 'ok' || ok !== true) {
  throw new Error(`Bridge.call ${op} ${txHash}: ${JSON.stringify(res)}`)
}
```
