# Testing plan — test case catalog and release gates
Test data synthetic; no real CCCD, bank secrets, room resident identities. Execute tests on actual PostgreSQL for locking/exclusion/idempotency, not only mocks. Unit business calc, API integration, contract tests, Playwright web e2e, Flutter widget/integration, a11y, load, restore. Screenshots only synthetic. See FR/BR/NFR in docs. “Pass” only after executed; this package defines cases, not completed test runs.

## Fixtures
Seed 8×100 rooms; rent 1.500.000 demo; electricity old 1250/new1360, rate3500 → 385.000; water 120→125, 20000 →100.000; garbage 30.000; shop 85.000 partially paid 35.000 →50.000; prior debt 100.000 distinct. Current charge gross rent+electric+water+garbage =2.015.000; with unbilled shop charge outstanding 50.000, new total due current 2.065.000 and prior 100.000 => 2.165.000. If invoice presents shop gross snapshot 85.000 and paid 35.000, same remaining. Numbers are illustrative, not production rates.
Owner, Manager scoped A/B, Reader A only, Cashier A/B, Shop Clerk A only; former tenant A012, new tenant in same room; pending attachment; active/reserved/empty/repair; versioned rate; foreign scope H; demo accounts cash/bank. Use deterministic dates including leap year/end month, Asia/Ho_Chi_Minh.

| TC | Requirement / rule | Steps & expected |
|---|---|---|
| TC01 | FR01/BR19/NFR01 | Login valid; invalid/locked/rate limit; refresh rotate, logout/revoke; no public signup; revoked token denied. |
| TC02 | FR02/BR01 | Seed run twice → exactly 8 rows, 800 unique A001–H100. 100 each; filter count same drilldown. Duplicate code bulk preview reject. |
| TC03 | FR02/BR19 | Scan QR A012 with user A -> room; anonymous/foreign scope denied; QR contains no PII; malformed QR fallback. |
| TC04 | FR01/17/NFR01/02 | Direct ID H room, tenant, invoice, report, export, attachment using role A → denied. Shop clerk cannot read rent debt/CCCD; user cannot self promote; audit redacts. |
| TC05 | FR03/BR03 | Duplicate name/phone produces warning not merge; add cohabitants effective dates; new room tenant receives only own ledger. |
| TC06 | FR02/12/BR01 | Occupied room repair issue stays occupied; empty repair not selectable for check-in; archive historical room blocked/soft. |
| TC07 | FR04/BR02/04 | Hold + deposit 500k, convert checkin cọc 1.5m; cash total 1.5m (not 2m); concurrent overlapping checkin reject one. |
| TC08 | FR04/BR02 | Reservation expired/cancelled keeps deposit liability until approved disposition; no auto loss. |
| TC09 | FR05/BR05 | Extend active contract, old rate snapshot unchanged; end-date warning but room stays occupied; overlap blocked. |
| TC10 | FR05/BR03/05 | Transfer A012→B005, charges retain original contract/tenant, deposit moved without cash duplicate; target race conflict atomic. |
| TC11 | FR05/BR05/15 | Checkout example 1.5m deposit, 650k charges; apply noncash 650k, refund 850k; new tenant not inherits debt; if insufficient deposit preserve 350k debt. |
| TC12 | FR06/BR06 | Rate effective change midway/prorate 1.5m×10/30 =500k; old invoice same; date edge leap day and full month; config water/person/room only calculates allowed mode. |
| TC13 | FR07/BR07 | 1250→1360 =110kWh; correct rounding; negative reading rejected; equal allowed zero; empty room utility no tenant charge. |
| TC14 | FR07/BR07 | Replace meter old baseline1250→final1300, new baseline0→20 =>70 kWh; retain both proofs/serial, no double use; rollover only approved. |
| TC15 | FR07/BR08/24 | Required photo missing/pending blocks verify/charge; approved reason allowed; invalid MIME/oversize/checksum rejected; unauthorized photo denied; expired signed link denied. |
| TC16 | FR07/BR08 | Anomaly warning/verify; lock, issue invoice; correction after issuance routes signed adjustment, original proof and invoice intact. Missing room not block whole batch. |
| TC17 | FR08/BR10 | Shop 85k, pay35k; creates one charge, one payment/cash record35k, allocation35k, nợ50k. Full cash nợ0, no payment when amount0. |
| TC18 | FR08/BR20 | Double tap/retry same UUID concurrent returns same order/charge/payment, same IDs; changed payload same key 409; interrupted response retry safe. |
| TC19 | FR08/09/BR11 | Add shop debt 50k to invoice: link order charge once; no new shop receivable; separate payment before/after issue reduces same balance and no double count. |
| TC20 | FR08/BR03/10 | Tenant changed after room selection or queued order -> conflict; preserve draft; old debt remains former tenant; cannot reassign silently. |
| TC21 | FR09/BR09/11 | Generate batch for 100 rooms incl 1 missing reading, 1 existing invoice; eligible issue once, skipped reasons; retry failed item only; source unique across two concurrent jobs. |
| TC22 | FR09/BR12 | Fixture current 2.065m incl shop remaining + prior100k -> total2.165m; prior debt not new revenue; snapshot gross and remaining distinct; invoice replacement refs historical. |
| TC23 | FR10/BR14/15 | Payment 1.7m split 1.5m rent + 200k other; sums ≤ receipt; one cash movement. Pay partial updates only affected charges; several payments for one charge. |
| TC24 | FR10/BR15 | Overpay 500k against 300k charge → 200k unused credit after explicit confirmation; allocate later no new cash; unused refund cash out once; over-allocation reject. |
| TC25 | FR10/BR14/20 | Two devices preview same 300k due, both post simultaneously; one succeeds other PAYMENT_STALE 409, no silent advance. Confirm changed allocation explicitly. |
| TC26 | FR11/BR15 | Deposit receive, transfer, apply, refund, reverse, insufficient held reject; total liability and cash tie; no deposit counted revenue. |
| TC27 | FR09/10/BR13/15 | Charge correction below allocated fails pending deallocate/refund; reversal append only, old invoice no overwrite; canceled invoice not auto erase debt. |
| TC28 | FR11/BR16 | Expense + repair link, duplicate prevention; fund transfer two opposite movements net zero; opening balance not revenue. |
| TC29 | FR11/BR16 | Bank proof screenshot alone not settled; duplicate external txn import skip; partial matching cap; mismatch unmatched with review. |
| TC30 | FR08/11/BR16 | Shop cash + separate debt collection both counted once; report cash vs accrual; no double income from manual receipt. |
| TC31 | FR13/BR17 | Cohort allocated and actual cash distinct; exclude inactive denom label; totals drilldowns same scope/as_of; debtor moved room history intact; export matches authorized report. |
| TC32 | FR11/17/BR18 | Close checks unresolved issues, blocks backdated posting; remaining debt approved, subsequent correction new period or owner reopen with reason/audit. |
| TC33 | FR16/BR21 | Airplane mode record shop/meter draft, kill/relaunch, queue preserved, clear local vs synced; reconnect sends one operation no dup. Offline payment shows pending, no official receipt. |
| TC34 | FR16/BR20/21 | Upload failed/expired URL, retry/finalize checksum; reading not verified until proof; revoked actor sync reject/lifecycle conflict; draft kept safely, no leaked scope. |
| TC35 | FR18/NFR06 | Simple home Figma A02: 6 shortcuts 96px cards, icon+text, 3-step debt flow, numeric input 85k -> confirmation; no fake success. Actual 200% font scale layout. |
| TC36 | FR18 | A03–06 visual tap dãy/room targets and list fallback; QR invalid and camera denied → manual; focus/labels and readable state. |
| TC37 | FR07/18 | A13–18 next unread in row, skip with reason, anomaly confirmation; photo preview associated correct room, no stale image carryover. |
| TC38 | FR10/18 | A19–23 partial & bank/cash, confirm name/amount; double tap disabled + server dedupe, receipt only posted; error retains form. |
| TC39 | FR15/BR23 | CSV dry run duplicate codes/errors with line numbers, valid 800; opening nợ/cọc/readings reconcile paper signed-off; rerun import no duplicate revenue or balance; corrupted input rejects. |
| TC40 | FR17/BR22 | Audit created/adjusted/reversed who/when/reason; attempt direct DELETE posted forbidden. Sensitive data redacted. |
| TC41 | NFR04 | Seed 800 rooms + multi-period charges and images metadata; 10 concurrent scoped users list/search, p95 target 500ms; batch 800 issue no duplicate, job progress. Capture throughput and errors. |
| TC42 | NFR05 | Encrypted DB/object backup, simulate failure, restore isolated staging; counts/ledger sums, proof hashes, access, measure RPO/RTO; never restore over live for test. |
| TC43 | NFR08 | CI migrations fresh and upgrade, health/readiness, web build/typecheck, Flutter analyze/test, API contract, no secret scanning hits; rollback documented. |
| TC44 | NFR01/02/09 | CSRF/cookie auth, CORS, injection inputs, uploads, token rotation, sensitive local storage/cache clear; PII access/export logs; no public object. |
| TC45 | FR12/14 | Repair assign/state/expense; overdue task dedupe; canceled closed, no external send without explicit integration; dashboard counters. |
| TC46 | P2 OCR/voice | Recognition candidate incorrect -> edit & confirm; permission denied or engine unavailable -> manual, no fake OCR claims. |
| TC47 | P2 stock/bank/Zalo | Only if approved: connector sandbox tests, unique external transaction IDs, message recipient/contents confirm, failure retry no duplicate. |

## UAT pilot — ba mẹ and owner
| UAT | User action | Acceptance |
|---|---|---|
| UAT01 | Mở máy → PIN/biometric sau đăng nhập → chọn đúng phòng via hình/QR | Tự thao tác, không nhầm dãy, fallback khi QR fail |
| UAT02 | Ghi nợ 85k, khách trả 35k, xem sổ còn50k | Hiểu chữ "còn thiếu", xem đúng từng giao dịch, ≤3 steps sau entry target |
| UAT03 | Đi ghi 5 phòng, chụp 2 ảnh/phòng, 1 offline, reconnect | Đúng phòng, xem ảnh/chỉ số, trạng thái rõ, không trùng sau sync |
| UAT04 | Thu một phần tiền phòng hoặc quán, in/chia sẻ phiếu mẫu | Đúng số dư, biết tiền đã thu/chờ gửi; không ghi sai người |
| UAT05 | Owner đối chiếu sổ giấy, hóa đơn batch, tài chính cuối ngày | Per-room debt/cọc/utility, cash vs actual, discrepancies explained before close |
| UAT06 | Trả/chuyển phòng, tìm khách cũ, restore demo | Không nhầm nợ người mới, data còn, quyền đúng, restore pass |

Pilot signoff sheet: người thực hiện (vai trò, không cần PII trong test), device, ngày, case, actual, pass/fail, time/actions, lỗi & severity, remediation, retest evidence. ≥90% core tasks without help target, no incorrect posted transactions, no Sev1/2. Accessibility test text scale, contrast, physical device camera/QR and genuine network conditions. Review with PO before launch.

## Example execution gates
Backend unit/integration pytest against ephemeral Postgres + object storage; test cross-tenant/row denial, fixtures transaction rollback; Web lint/typecheck/test/build plus e2e at desktop 1440 and 393 responsive; Flutter analyze/test/integration_test on target physical or emulator; migration Alembic upgrade from clean and prior schema; smoke private staging; load & backup restore. Commands depend actual scaffold; record them in README, attach evidence to PR. No claim tests executed based on this document.

Severity: Sev1 lost/duplicate money, sensitive leak, data corruption; Sev2 blocked core flow or wrong financial report; Sev3 workaround UX; Sev4 cosmetic. Release blocked by Sev1/2; unresolved Sev3 documented/accepted.
