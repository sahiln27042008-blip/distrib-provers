# InSpace (`InSpace-GEO/NOVA-Bridge-Suite`) — Lost Update & Duplicate Page Creation

- **Target:** `modules/avada/includes/class-nab-rest-controller.php` (lines 303–350) & `class-nab-page-service.php` (lines 93–110)
- **Fault Classes:** `ISOLATION` (lost update), `IDEMPOTENCY` (duplicate creation)

## Live Wiretrap Reproduction (`php:8.3-cli-alpine` + `127.0.0.1:8080/trap/nova`)
1. **Concurrent `PATCH /pages/1`:** Both workers returned `200 OK` with layout count `2` (`['Initial hero', 'Section A (SEO FAQ)']`), dropping `Section B (Pricing CTA)`.
2. **Post-Commit `TCP RST` on `POST /pages` + Retry:** Wiretrap injected `rst` on `RESPONSE` (`frame-44`) after `wp_insert_post()` committed `id: 1`. Client retry returned `201 Created` (`id: 2`), leaving 2 live pages.

## Fix
- Enforce `If-Match` / `modified_gmt` optimistic concurrency in `update_item()` (return `409 Conflict` on mismatch).
- Key `create_page()` on an `Idempotency-Key` postmeta lookup before calling `wp_insert_post()`.
