# User flow catalog — 24 nhóm
Sitemap bám Figma (DESIGN_HANDOFF). Flow below defines behavior, not new visual design; frame gaps need approval. Common UX: route scope persists, back keeps draft, confirm irreversible, successful server response then update counts, local-only distinct. Every route checks RBAC + object scope.

| ID | Actor / entry | Happy path | Exception / success | FR / Figma |
|---|---|---|---|---|
| UF01 | User sign in | Owner invites → secure login → device unlock setup → role landing | Wrong PIN lock local, expired token reauth, account blocked deny; switch user clear previous cache | FR-01,18 / A01,A33,W22 |
| UF02 | Owner setup / W01 | Create rows A–H → bulk 100 per row preview → confirm → QR labels | Duplicates detect, no partial accidental overwrite; exact 800 rooms | FR-02 / W01,W18 |
| UF03 | Owner settings | Choose rate scope + period + effective date → preview affected contracts → confirm | conflict versions, closed period; old invoice unchanged | FR-06 / W19 |
| UF04 | Manager visual room | Tap row image → room → search/fallback → choose context action | No tenant on empty, inaccessible scope, room status refresh; show name/code | FR-02 / A03–06,A24–25,W01–06 |
| UF05 | Manager hold/check-in | Empty room → tenant or existing → reserve optional → cọc → terms & start/end → readings/evidence → review → activate | Reservation cancel/expiry with deposit settlement; overlap conflict; mid-month pricing; short paid deposit visible | FR-03,04 / A29–32 |
| UF06 | Manager resident/vehicle | Open contract → primary/cohabitants → dates/details, optional paper proof → save | Duplicate identity warning, no public government submission, historical changes | FR-03 / W06 |
| UF07 | Reader mobile | Choose period/dãy → next unrecorded room → photograph electric and water → enter/read suggestion → validate → save & next → verify/lock | QR fail manual; missing photo reason, reset/replacement flow; abnormal read review; offline queued; skip w/reason | FR-07,16 / A13–18,W04,W07 |
| UF08 | Shop clerk | Home → select room + tenant → choose items on shelf OR type total → paid amount 0/full/part → confirm → receipt/pending | Tenant changed conflict; duplicate operation return same ID; voice candidate confirmation; no inventory required | FR-08 / A07–12,W03 |
| UF09 | Clerk/Cashier debt | Room history/tenant ledger → view shop charges → choose separate payment or attach unpaid charge to invoice → confirm | Already paid/billed excluded; previous tenant debt not included; reference IDs retained | FR-08–10 / A26,W03,W16 |
| UF10 | Manager billing | Choose period/row → preview recurring charge & unpaid shop → eligible/missing/duplicate → issue batch → job results | Partial success, errors individually retriable; no duplicate after retry, stale preview recheck | FR-09 / W15 |
| UF11 | Manager send statement | Open invoice → see breakdown/current/prior → preview PDF/share | No automatic external send; no contact invent, label internal statement; canceled/replaced status | FR-09,14 / W15,A23 |
| UF12 | Cashier collect | Choose room/tenant → see debt by type → select invoice/charges → amount & account → review allocation → confirm → receipt | Under/overpay; bank proof pending verification as configured; concurrency 409, offline pending, duplicate key same result | FR-10 / A19–23,W20 |
| UF13 | Owner reconcile | Cashier/account/day expected → count cash or import bank CSV → match payment → verify → discrepancy/review | Duplicate import skip, unmatched stays review, proof not confirmation, no duplicate cash entry | FR-11 / W08 |
| UF14 | Manager renew | Select active contract → new dates/effective rate → preview → amendment | Past due remains, overlap prohibited, rate old unchanged, not automatic checkout | FR-05,06 / extra state |
| UF15 | Manager transfer | Choose current and new empty room → cutoff old meter/bill → move deposit held → new tenancy/meter baseline → review | Room race conflict; nợ remains tenant old contract; atomic transfer, no double cash | FR-05 / extra state |
| UF16 | Manager checkout | Notice → final readings/evidence → unpaid charges + final bill → proposed deposit apply/refund/extra → approval → close contract + room READY/REPAIR | Guest leaves unpaid → retain nợ; refund payout separate; no new renter inherits old debt | FR-05,10 / extra state |
| UF17 | Owner deposit | Contract/reservation ledger → receive/apply/transfer/refund → approval and cash proof → receipt | Insufficient held reject; transfer no cash; credit/deposit distinct | FR-04,05,11 |
| UF18 | Cashier/Owner expenses | Select dãy/account/category → amount & proof → post → view ledger | Correction/reversal, closed period, transfer two legs, repair link duplicate reject | FR-11 |
| UF19 | Manager repair | Room/issue photo → classify/assignee → status → cost linked expense → resolve | Occupancy unaffected while rented, canceled/blocked, expense duplicate prevention | FR-12 |
| UF20 | User tasks | Dashboard alerts → missing meter/debt/contract/repair → act → update progress | Tasks deduped, status from true underlying data; external reminder manual | FR-14 / W09 |
| UF21 | Owner reports/close | Select range/scope → detail/export → reconcile checklist → close | Pending/variance blocks until approved; remaining debt flagged; reopen owner reason | FR-13,17 / W17 |
| UF22 | Owner management | Add scoped user → choose role(s), dãy, simple mode → approve → revoke/modify | No account shared, scope enforced server, revoked device no sync; logs | FR-01,17 / W12,W19 |
| UF23 | Owner cutover | Inventory + scan papers → import staging → validate → reconcile balances/reading/cọc → approve → backup | Errors per row, duplicate idempotent, no posting before approve; restore fresh staging | FR-15 / W11,W13,W14 |
| UF24 | Mobile sync/correction | Use offline approved device → local queue+image → reconnect → server validate & post → receipt → audit | PENDING != posted; retries/permission/tenant change conflict, manual resolution; no silent overwrite | FR-16,17 / A27–28,A34–36,W10–11 |

## Core lifecycle
```mermaid
flowchart TD
 R[Phòng READY và EMPTY] --> H{Giữ phòng?}
 H -->|Có| C[Giữ phòng + cọc nếu có]
 H -->|Không| I[Nhận phòng]
 C --> I
 C --> X[Hủy / hết hạn & xử lý cọc]
 X --> R
 I --> L[Hợp đồng ACTIVE]
 L --> M[Chỉ số điện nước + ảnh]
 L --> S[Quán - order + charge]
 L --> T[Trọ + rác theo kỳ]
 M --> B[Preview và phát hành]
 S --> B
 T --> B
 S --> P[Thu riêng]
 B --> P[Thu tiền và phân bổ]
 P --> D{Nợ còn?}
 D -->|Còn| N[Theo dõi công nợ]
 N --> P
 D -->|Hết| L
 L --> E[Gia hạn / chuyển / trả]
 E --> F[Quyết toán cuối kỳ]
 F --> G{Phòng cần sửa?}
 G -->|Có| RR[Sửa chữa rồi READY]
 RR --> R
 G -->|Không| R
```
## Shop flow và offline
```mermaid
flowchart TD
 A[Chọn phòng hoặc QR] --> U[Xác nhận người mua]
 U --> Q[Chọn món hoặc nhập nhanh]
 Q --> B[Nhập số đã trả]
 B --> C[Review số còn thiếu]
 C --> D{Online?}
 D -->|Không| E[Lưu nháp cục bộ & queue]
 E --> F[Đồng bộ lại]
 D -->|Có| F
 F --> G{Server validation}
 G -->|Conflict| H[Giữ draft / xem lại]
 H --> C
 G -->|OK| I[Post order + charge + payment nếu có]
 I --> J[Phiếu xác nhận + sổ nợ]
```
## Billing state
```mermaid
flowchart LR
 A[Chọn kỳ / dãy] --> B[Preview charge mới + link nợ quán]
 B --> C{Đủ dữ liệu?}
 C -->|Thiếu| D[Danh sách cần bổ sung]
 D --> B
 C -->|Đủ| E[Review]
 E --> F[Job issue theo từng room transaction]
 F --> G[Issued / skipped / failed]
 G --> H[Collect và allocate]
 H --> I[Outstanding / settled]
```
## Checkout computation example
Giá demo: cọc giữ 1.500.000, nợ rental 300.000, shop 100.000, cuối kỳ 250.000. Total distinct charges remaining 650.000, giả định PO đồng ý cấn 650.000; deposit apply 650.000 noncash, held còn 850.000; refund cash 850.000 sau xác nhận actual payout. Không tạo payment cash 650.000. Nếu cọc 300.000 thì còn nợ 350.000, tiếp tục theo tenant cũ dù phòng EMPTY.
