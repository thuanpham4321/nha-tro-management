# Architecture — Proposed technical baseline
Greenfield; decision IDs D15/D19/D22 not approved for production. Modular Monolith, one DB, REST. No microservices/Kubernetes unnecessary for 800 rooms. Do not browse user data or create external services before approval.

```mermaid
flowchart LR
 W[Next.js Web] --> G[Private gateway HTTPS]
 M[Flutter Mobile / local Drift] --> G
 G --> A[FastAPI modular monolith]
 A --> P[(PostgreSQL)]
 A --> O[(Private object storage)]
 A --> J[DB-backed job worker]
 J --> P
 J --> O
 P --> B[Encrypted backup]
 O --> B
 B --> N[Synology NAS + offsite copy]
```
## Stack and rationale
- Web Next.js TypeScript strict, TanStack Query or equivalent, Tailwind/shadcn as base only if matches Figma; semantic HTML, responsive, typed API client; Web auth via BFF/cookie.
- Flutter Android/iOS, Riverpod, Drift SQLite, platform secure storage, camera/QR, local encrypted cache as appropriate; offline-first for drafts/outbox, server authoritative for balances/commit. Use native accessibility/text scale. Verify target devices and iOS distribution constraints before release.
- FastAPI Pydantic, SQLAlchemy, Alembic, PostgreSQL; OpenAPI generated; worker separate process same backend repo, DB-backed jobs with leases/heartbeat/skip locked; no Redis requirement at MVP. Scheduler run exactly one instance via lock. Use PostgreSQL actual integration tests; don't substitute SQLite for money constraints.
- Private S3-compatible store (local MinIO or compatible runtime in Docker dev, production provider chosen separately), pre-signed upload for target permission; complete validates MIME/magic bytes, size & checksum; thumbnail background job; no public URL. Limit max size e.g. 10MB/photo proposed; original preserved, previews compressed. retention approved. DB metadata relation.
- Docker Compose dev/staging, Nginx or equivalent HTTPS reverse proxy, private access VPN or authenticated gateway rather than open internet. Do not rely on frontend role flags; no anonymous API. NAS backup target, not automatically a public app or only copy.
- Version selection: choose installed supported LTS Node/Python/Flutter/PostgreSQL and lock dependencies after checking official release/docs and compatibility when coding. No pinned version asserted in this package. Dev on macOS M1 (arm64) or existing desktops; ensure amd64/arm64 images compatible.

## Repo layout
```
rental-management/
  AGENTS.md
  README.md
  docs/
  apps/
    web/              # Next.js
    mobile/           # Flutter
    backend/
      app/
        main.py
        core/         # auth, DB, config, errors, log
        modules/      # rooms, tenants, contracts, pricing, utilities,
                      # shop, receivables, billing, payments, deposits,
                      # finance, reports, repair, sync, imports, admin
      migrations/
      tests/
      workers/
  packages/
    api-contract/     # generated OpenAPI/types, no duplicate domain logic
  infrastructure/
    compose/
    nginx/
    backup/
  .env.example
  .gitignore
```
Module domain/application/repository/interface; cross-module orchestration in application service with shared UoW. Payment + allocation + cash movement + idempotency + audit same transaction. Attachment upload/object finalize two-phase compensate; not distributed transaction. Worker job idempotency per item.

## Security and privacy
- One household, explicit roles, row scopes, authorization middleware + per-object checks; user cannot self-promote. Strong initial credential enrollment, hashed passwords, short-lived access, rotate/revoke refresh, optional MFA for owner; PIN/biometric only local unlock with OS secure storage/attempt limit. Session/device list, remote revoke (offline cache remains risk until reconnect/device lock). HTTPS, CSP, CSRF for cookie, CORS exact allowlist, rate limiting, upload allowlist, safe content disposition, no executable files.
- Private app no public signup, no tenant portal. Private networking route chosen with owner. Mobile distribution internal Android APK or managed testing, iOS TestFlight/private distribution subject to Apple account and approved deployment path; never publish App Store without ask.
- Encryption transit/at rest; secrets via secret store/env not Git; backups encrypted, key separately protected. PII masked and scoped; no raw CCCD, proof images or real data in logs/test; retention & consent/access compliance confirm separately. Signed image URLs short duration, verify target scope on request, no public buckets. Audit append-only; privileged action approval; restore operator process with maintenance.
- Web and mobile both use server authorization; offline caches minimal data for assigned rows, device secured, local pending ops not financial final. Sync generation version, outbox retry with backoff, conflict manual; if role revoked filter pull/reject push, clear stale cached data on next auth. Client-origin timestamps informational, validate as-of/period.

## Environments & deployment
Dev: compose postgres/object store/backend/worker/web; Flutter emulator hits dev backend through appropriate host route (not raw prod). .env.example DB_URL placeholder, S3_ENDPOINT/BUCKET, auth signing key placeholder, APP_ORIGIN, timezone, no real creds; migrations explicit; test seed guard ENV=dev/test, flag. CI run lint, types, pytest unit+real PG integration, web tests, Flutter analyze/test; build artifacts, no auto prod deploy.
Staging: synthetic or specifically approved masked pilot data, private gateway, separate credentials/DB/bucket. UAT before promotion. Prod: one private VPS with initial 4 vCPU/8GB/100GB or home server per capacity benchmark; images separate store; actual disk retention estimates (800×2 photos×12 = 19,200 photos/year; at 1MB ≈19.2GB/year originals, plus thumbnails/contracts/backups; adjust per quality). DB separate volumes, health checks, migration window, rollback app image plus compatible schema or restore verified backup. No production deployment in package.
Monitoring: logs request/job/actor ID (no secret/PII), metrics latency/5xx/db connections/queue/disk/backup, alerts owner; daily backup encrypted pg_dump or appropriate DB backup, object version/copy and manifest, NAS copy + offsite, retention approved. Test restore on isolated environment monthly/quarterly as owner chooses; verify 800 rooms, charge balance, allocation sum, cọc held, cash movements, checksums and photo links. RPO/RTO targets in NFR-05. Runbook: incident isolate writes → capture logs → identify affected IDs → rollback/compensate vs restore; never delete real transactions to “fix” UI.
