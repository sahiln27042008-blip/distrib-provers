# Postmortem: LlamaIndex `lease_domains.py` & `stripe_docs/base.py` Unbounded HTTP Hang

## Target
- **Repository:** `run-llama/llama_index`
- **Files:**
  - `llama-index-integrations/readers/llama-index-readers-dashscope/llama_index/readers/dashscope/domain/lease_domains.py:50-52`
  - `llama-index-integrations/readers/llama-index-readers-stripe-docs/llama_index/readers/stripe_docs/base.py:33`

## Root Cause
`lease_domains.py:50-52` calls `requests.put(...)` and `requests.post(...)` with no `timeout=` argument (`timeout=None`), and `stripe_docs/base.py:33` calls `urllib.request.urlopen(url)` with no `timeout=`. On a stalled socket or half-open proxy, document ingestion hangs indefinitely.

## Fix
Pass an explicit `timeout=30` to `requests.put`, `requests.post`, and `urllib.request.urlopen` so stalled ingestion requests fail fast.
