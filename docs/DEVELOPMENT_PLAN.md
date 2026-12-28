# Development plan — gates and deliverables
PO approval before gate involving real data/cash/production; no automatic deployment. Gates vertical slices, estimates not guaranteed. Existing file Figma page 17 maps target frames. User chooses development pace. P0 pilot focuses on reliable daily operation before P1/P2 extras.

| Gate | Work & output | FR | Acceptance/test |
|---|---|---|---|
| G0 discovery | Inspect runtime (Mac M1/Win), existing repo (none expected), Figma tokens/node screenshots, confirm DECISIONS, ADR, scope, target devices | all baseline | No code production; PO approves architecture/pilot rules |
| G1 foundation | Git monorepo, local compose, PostgreSQL, migration, health, auth basic user/roles, CI, fake seed A–H | 01,02,17 | TC01–04, TC39; 800 rows count and unique, no public sign-up |
| G2 room/tenant | Visual room selection + fallback list, QR, search, scoped list, resident/history | 02,03,18 | TC02–06, TC35–38; Figma A03–06/W01–06/W18/W21 |
| G3 tenancy & rates | Reservation, contract check-in, cọc, renewal/transfer/checkout, configurable prices, periods, rate snapshot | 04,05,06 | TC07–12, TC24–26, TC32; explicit end-to-end settlement |
| G4 utilities/evidence | Meter baseline/replacement, photos secure, verify/lock, progress, offline draft, missing/anomaly | 07,16 | TC13–16, TC33–34; A13–18/W04/W07/W09 |
| G5 shop | Quick shelf/catalog or amount; tenant confirmation; charge + immediate partial payment with common payment kernel & cash movement; shop ledger | 08,10,11 | TC17–20, TC23, TC30; A07–12/W03; voice optional, no fake |
| G6 billing & collections | Charges, batch preview/issue, summary prior debt, allocations + refunds + cọc apply, receipts, history & reversal | 09,10,11 | TC19–29, TC31–32; A19–23, W08/W15/W16/W20 |
| G7 reconciliation/dashboard | Cash accounts, expense, bank import/match, daily close, reports, period close, audit | 11,13,17 | TC28–32, TC40; W08–10/W17 |
| G8 offline/mobile & UX | Complete Flutter Simple Mode, QR/camera, sync outbox, conflict, a11y, all 36 Mobile frames as applicable; missing frames design signoff | 16,18 | TC33–38; device/UAT evidence |
| G9 cutover/DR | Import paper ledger opening balances with dry run, proof & approval, backup/restore, permissions/security, staging | 15,17,NFR | TC39–44; W11–14, no real data without approval |
| G10 pilot & release | 100 rooms one row, parallel paper check one cycle, ba mẹ UAT, go/no-go; scale 7 remaining groups after reconciliation | P0 | UAT01–06, no Sev1/2, closure of D05–D24 relevant decisions |
| G11 P1/P2 | Repair/tasks, advanced Excel/report, OCR, voice, bank/Zalo integrations, stock if approved; complete pending screens | 12,14,13 plus advanced | TC45–47 and new acceptance; external integrations explicitly authorized |

## Dependencies
Charge/payment/cash movement kernel part of G5 before shop posting; G6 reuses same kernel, no duplicate ledger. G3 checkout preview/settlement may be draft until G6 financial kernel; do not allow actual financial checkout until full atomic implementation and tests. G4 offline draft before full sync; no false posted. G7 reporting only from committed ledgers, no fabricated trends. G8 no new parallel data source. G9 migration uses already validated financial invariants. Figma actual simple mode navigation prioritized over PRD proposal. No forced permanent implementation of optional P2 by mock.

## Estimation and tracking
Solo developer with AI: tentative 12–20+ weeks depending scope, available hours, Figma completeness, Flutter builds, financial/QA; update after G0. Divide gate into PR sized ≤1–3 days, tests included. Suggested branches feature/gate-ID-task, PR template requirement IDs, screenshots, API changes, migration, verification, rollback. Git commits small; no public push. Acceptance evidence stored under docs/evidence/ with synthetic data only.

## Launch checklist
- Confirm 8×100 inventory codes, true prices/rules, proof policies, owner/account setup; compare paper balances per room/tenant/type and sums.
- Dry-run imports, explicit approval, backup pre-cutover, hash artifacts; lock old data, cutover date no duplicate revenue. Run one row first; use family training and guide for large UI.
- UAT on actual devices; check photo storage, print receipt, network/airplane mode, reconciliation and correction; no Sev1/2.
- Production private access + TLS, least privilege, secret rotation, backup restore verified, monitoring alerts, migration backup/rollback, tested app distribution. Owner separately approves actual deploy and data migration.
- Post pilot daily reconcile and discrepancies log, expand batches only after sign-off.
