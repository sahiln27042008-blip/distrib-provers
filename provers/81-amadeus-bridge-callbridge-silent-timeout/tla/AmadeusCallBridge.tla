---- MODULE AmadeusCallBridge ----
EXTENDS Naturals

VARIABLES
  orderQueued,       \* TRUE while order is in Durable Object queue q:<chain>:<n>
  txFinalized,       \* TRUE if Bridge.call('receive', ...) actually finalized on Amadeus
  rpcError,          \* "none" | "ok" | "timeout" | "rejected"
  receiptSuccess     \* "none" | "true" | "false"

vars == << orderQueued, txFinalized, rpcError, receiptSuccess >>

Init ==
  /\ orderQueued = TRUE
  /\ txFinalized = FALSE
  /\ rpcError = "none"
  /\ receiptSuccess = "none"

\* Node finalizes tx within 6s window
SubmitOk ==
  /\ orderQueued = TRUE
  /\ rpcError = "none"
  /\ txFinalized' = TRUE
  /\ rpcError' = "ok"
  /\ receiptSuccess' = "true"
  /\ UNCHANGED orderQueued

\* Node hits 6s submit_and_wait timeout (api_tx.ex:127) and tx is not finalized
SubmitTimeout ==
  /\ orderQueued = TRUE
  /\ rpcError = "none"
  /\ txFinalized' = FALSE
  /\ rpcError' = "timeout"
  /\ receiptSuccess' = "none"
  /\ UNCHANGED orderQueued

\* Buggy bridge/relayer/src/amadeus.js:96-97: only throws if receiptSuccess = "false"
RelayerHandleResponse ==
  /\ orderQueued = TRUE
  /\ rpcError /= "none"
  /\ IF receiptSuccess = "false"
     THEN UNCHANGED orderQueued   \* throws -> stays in queue for retry
     ELSE orderQueued' = FALSE    \* deletes q:<chain>:<n> in worker/index.js:187!
  /\ rpcError' = "none"
  /\ receiptSuccess' = "none"
  /\ UNCHANGED txFinalized

Next == SubmitOk \/ SubmitTimeout \/ RelayerHandleResponse

\* Safety invariant: an order must NEVER be removed from the retry queue unless finalized
NoSilentOrderDrop == (orderQueued = FALSE) => (txFinalized = TRUE)

====
