# Postmortem: Laminar DataPlane `HTTP_CLIENT` Has No Request or Connect Timeout

## Target
- **Repo:** `https://github.com/lmnr-ai/lmnr`
- **Files:**
  - `app-server/src/data_plane/egress.rs:24-33` (`HTTP_CLIENT`)
  - `app-server/src/data_plane/client.rs:48-61` (`DataPlaneClient::post`)
  - `app-server/src/ch/data_plane.rs:78` (`DataPlaneClickhouse::insert_batch`)

## Root Cause
`HTTP_CLIENT` in `app-server/src/data_plane/egress.rs:24-33` builds `reqwest::Client::builder().https_only(true)...no_proxy().build()` without `.timeout(...)` or `.connect_timeout(...)`. When `DataPlaneClickhouse::insert_batch` posts to a customer's remote data plane (`v1/ingest`) and a silent packet drop occurs, the worker awaits `HTTP_CLIENT.post(url).send().await` indefinitely.

## Fix
Set `.connect_timeout(Duration::from_secs(10)).timeout(Duration::from_secs(30))` on `reqwest::Client::builder()` in `egress.rs:25-32`.
