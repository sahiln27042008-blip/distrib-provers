# SatSure (`datakaveri/Forest-Stack`) — NDVI Band Omission, Stall & 0-Byte Commit

- **Target:** `forest-stack/gis-models/ndvi/ndvi.py` (lines 347–376) & `forest-stack/modules/groundwater_trend/groundwater_trend.py` (lines 248–250)
- **Fault Classes:** `OMISSION`, `RESPONSE`, `BYZANTINE`

## Live Wiretrap Reproduction (`http://127.0.0.1:8080/trap/satsure`)
1. **Transient `503` on `/bands/nir.tif`:** `download_file` returned `False` with 0 retries (`nir.tif exists on disk? False`).
2. **21s Stall on `/bands/scl.tif`:** `aiohttp.ClientSession()` has no `ClientTimeout`, hanging for `21,071 ms`.
3. **0-Byte `200 OK` Commit:** `temp_path.rename(output_path)` committed `empty.tif` (`size: 0`) without verifying `downloaded > 0` or `downloaded == total_size`.

## Fix
- Configure `aiohttp.ClientTimeout(sock_read=30, total=120)`, retry `5xx`/payload errors with backoff, and verify `downloaded == total_size` (`> 0`) before renaming `.tmp` -> `.tif`.
