---- MODULE AmadeusCallBridgeFixed ----
EXTENDS Naturals

VARIABLES
  orderQueued,
  txFinalized,
  rpcError,
  receiptSuccess

vars == << orderQueued, txFinalized, rpcError, receiptSuccess >>

Init ==
  /\ orderQueued = TRUE
  /\ txFinalized = FALSE
  /\ rpcError = "none"
  /\ receiptSuccess = "none"

SubmitOk ==
  /\ orderQueued = TRUE
  /\ rpcError = "none"
  /\ txFinalized' = TRUE
  /\ rpcError' = "ok"
  /\ receiptSuccess' = "true"
  /\ UNCHANGED orderQueued

SubmitTimeout ==
  /\ orderQueued = TRUE
  /\ rpcError = "none"
  /\ txFinalized' = FALSE
  /\ rpcError' = "timeout"
  /\ receiptSuccess' = "none"
  /\ UNCHANGED orderQueued

\* Fixed bridge/relayer/src/amadeus.js: throws whenever rpcError /= "ok" \/ receiptSuccess /= "true"
RelayerHandleResponse ==
  /\ orderQueued = TRUE
  /\ rpcError /= "none"
  /\ IF rpcError /= "ok" \/ receiptSuccess /= "true"
     THEN UNCHANGED orderQueued
     ELSE orderQueued' = FALSE
  /\ rpcError' = "none"
  /\ receiptSuccess' = "none"
  /\ UNCHANGED txFinalized

Done ==
  /\ orderQueued = FALSE
  /\ UNCHANGED vars

Next == SubmitOk \/ SubmitTimeout \/ RelayerHandleResponse \/ Done

NoSilentOrderDrop == (orderQueued = FALSE) => (txFinalized = TRUE)

====
