# API Specification — /api/v1
OpenAPI 3 contract baseline. Generate actual specs from FastAPI + typed DTOs and client types after implementation; this is human-readable design, not a live API. JSON UTF-8, dates ISO YYYY-MM-DD, time offset ISO 8601 UTC, VND JSON integer (bound to safe integer max and business max approved), decimal quantities/rates as strings. All protected endpoints authenticated. No public signup.

## Common conventions
- Access token short-lived bearer (native) or secure HttpOnly SameSite cookie/BFF for Web, CSRF protection for cookie mutations. Never store long-lived tokens in localStorage. Refresh rotate/revoke. Reject 401 expired, 403 insufficient access; avoid leaking cross-scope object existence (404). Server resolves workspace + scope; scope query narrows only.
- List GET: row_id, room_id, tenant_id, period_id, status, q, page=1, page_size=20 (max100), sort, from/to, as_of as appropriate. Response {items: [], page:1, page_size:20,total:800, filter_summary:{...}}. Counts use same authorized filter. Search scoped, indexed & case normalization Vietnamese, mask identity.
- Mutable draft PATCH requires version or If-Match; conflict 409. Every financial or state-changing POST requires Idempotency-Key UUID, body client_operation_id where offline. Actor comes from session, not body. Same key & same hash returns previous response; different hash 409. 202 async job; 201 created; 200 read/action; 204 delete draft if allowed. posted resources no DELETE; reverse/correct only.
- Error shape: {error:{code:"ROOM_OCCUPIED",message:"Phòng đã có khách",fields:[{path:"room_id",message:"..."}],request_id:"uuid",retryable:false,details:{...}}}. 400 invalid request/transition, 401 auth, 403 permission, 404 missing, 409 collision/version/closed period, 422 validation, 429 retry after, 503 transient. Never include secrets/CCCD. Client treats accepted/queued differently from posted.
- Error codes: VALIDATION_ERROR, ROOM_OCCUPIED, ROOM_UNAVAILABLE, RESERVATION_CONFLICT, CONTRACT_OVERLAP, METER_REGRESSION, METER_MISSING, PHOTO_PENDING, RATE_MISSING, ANOMALY_REVIEW, ALREADY_BILLED, DUPLICATE_SOURCE, IDEMPOTENCY_MISMATCH, VERSION_CONFLICT, TENANT_CHANGED, PAYMENT_STALE, ALLOCATION_EXCEEDS_BALANCE, DEPOSIT_INSUFFICIENT, PERIOD_CLOSED, FORBIDDEN_SCOPE, UPLOAD_REJECTED, SYNC_CONFLICT.
- Permissions abbreviations O owner, M manager, R meter reader, C cashier, S shop clerk. Any role with corresponding explicit permission and allowed row qualifies; owner can delegate narrowly. Only O unlock/reopen, manage global roles and restore. Approval separate permission not implicitly role. Producer and approver can be distinct when enabled.

## Endpoint catalog
Base prefix /api/v1 omitted below. Payloads summarized; IDs uuid, version for draft updates. All responses resource DTO or common envelope; financial actions return generated linked IDs and authoritative balances/versions.

| Method/path | Roles | Purpose / body or query |
|---|---|---|
| POST /auth/login | internal user | username,password,device; session + short token |
| POST /auth/refresh | session | rotate refresh, revoke old |
| POST /auth/logout | authenticated | revoke session/device |
| GET /me | all | roles, allowed_row_ids, flags, simple_mode |
| PATCH /me/preferences | all | simple_mode, accessibility, locale |
| GET/POST /users | O | list/create account, initial setup/reset flow, no password in response |
| PATCH /users/{id} | O | status/roles/scope; revoke sessions on disable |
| POST /users/{id}/reset | O | reset enrollment token, expiry, one-time |
| GET /roles | O | roles and permission list |
| GET /rows | all scoped | inventory summary |
| POST /rows | O/M explicit | code,name,order |
| GET/PATCH /rows/{id} | scope/O/M | details/update version |
| GET /rooms | all scoped | status, occupancy, availability, row, q |
| GET /rooms/{id} | scope | room+current tenancy+balances appropriate permission |
| POST /rooms/bulk-preview | O/M | row_id,prefix,start,count,rent; collision preview |
| POST /rooms/bulk-create | O/M | preview_digest, expected version; atomically create |
| PATCH /rooms/{id} | O/M | availability, code, version; no direct occupancy toggle |
| POST /rooms/{id}/archive | O | no active tenancy; preserve references |
| GET /rooms/resolve-qr/{token} | all scoped | room ID/code, no PII beyond permission |
| GET /rooms/{id}/qr | O/M | print payload non-PII, no auth bypass |
| GET/POST /tenants | O/M | search/create, name/contact, optional private identity |
| GET/PATCH /tenants/{id} | scoped O/M | details, version; masked fields by permission |
| GET /tenants/{id}/ledger | O/M/C/S restricted | charge/payment history allowed rows/type only |
| POST /reservations | O/M | room,tenant,date,cọc intent |
| POST /reservations/{id}/cancel | O/M approval | reason, refund plan |
| GET /reservations | O/M | scope/status/expiry |
| GET/POST /contracts | O/M | list/create draft, terms, dates, members |
| GET/PATCH /contracts/{id} | O/M | draft editable; active amendment only |
| POST /contracts/{id}/check-in | O/M | baseline readings, reservation, deposit event refs, review version |
| POST /contracts/{id}/renew | O/M | effective date, new end/rate, reason |
| POST /contracts/{id}/transfer-preview | O/M | target, cutoff; debt & deposit plan |
| POST /contracts/{id}/transfer | O/M approval | target, readings, pricing, deposit transfer, digest |
| POST /contracts/{id}/checkout-preview | O/M | end date, readings, other charges, deposit options |
| POST /contracts/{id}/checkout | O/M approval | digest, resolution, apply/refund instructions, readiness |
| GET/POST /contracts/{id}/members | O/M | tenant, role, start/end |
| PATCH /contract-members/{id} | O/M | end date, residence status, version |
| GET/POST /rate-versions | O/M explicit | effective scope/method/rate, no overlap |
| POST /rate-versions/preview | O/M | impact and conflicts |
| GET/POST /periods | O/M | period & due / scope |
| POST /periods/{id}/close-preview | O | checklist |
| POST /periods/{id}/close | O | digest, reason, approve open debt |
| POST /periods/{id}/reopen | O | reason |
| GET/POST /meters | O/M/R read | use physical serial/type/baseline |
| GET /meter-readings | O/M/R | period/row/status, reading history |
| POST /meter-readings | O/M/R | meter_id, period, reading, captured_at, attachments or exception |
| POST /meter-readings/{id}/verify | O/M | approved exception/anomaly |
| POST /meter-readings/{id}/lock | O/M | lock verified reading |
| POST /meter-readings/{id}/correct | O/M approval | reason, replacement/adjustment plan |
| POST /meters/{id}/replace | O/M | old final, new serial/baseline/photo |
| GET /utility/progress | O/M/R | room/meter progress, missing vs verify |
| GET /utility/reconciliation | O/M | main meter/submeter variance |
| GET/POST /shop/catalog | O/S explicit | quick shelf labels/prices, optional |
| GET /shop/orders | O/M/S/C scoped | date/row/tenant, items/status |
| POST /shop/orders | O/M/S | tenant/contract, items, pay now, method/account; atomic |
| GET /shop/orders/{id} | scoped | details, proof, charge ID |
| POST /shop/orders/{id}/correct | O/M approval | reason + reversal/replacement |
| GET /charges | O/M/C/S restricted | type, balance, due, as_of, tenant/scope |
| GET /charges/{id} | scoped | source, adjustments, balance |
| POST /charges/{id}/adjust | O/M approval | signed delta, reason, period, version |
| GET /invoices | O/M/C | period, balance/overdue, q; no duplicate nợ |
| GET /invoices/{id} | O/M/C | snapshot + present balances |
| POST /invoices/batch-preview | O/M | period, row_ids, shop linkage options |
| POST /invoices/batch-issue | O/M | preview_id/digest, eligible IDs, idempotency |
| GET /jobs/{id} | owner/requester scoped | progress & per-row result |
| POST /jobs/{id}/retry-failed | O/M | retry failed only, revalidate |
| POST /invoices/{id}/cancel | O/M approval | explicit charge handling + reason |
| POST /invoices/{id}/replace | O/M approval | charge links, reason/reference |
| GET /invoices/{id}/document | O/M/C | internal PDF/print, short URL |
| POST /payments/preview | O/M/C/S limited shop | tenant, amount, allocation mode/targets, current versions |
| POST /payments | O/M/C/S limited shop | preview digest, account, method, proof, confirm credit |
| GET /payments | scope | filter account/date/status, permissions |
| GET /payments/{id}/receipt | scope | posted receipt, print/share |
| POST /payments/{id}/allocate | O/M/C | used unused credit to charge; no cash movement |
| POST /payments/{id}/reverse | O approval | reason, reversal |
| POST /payments/{id}/refund | O approval | unused credit amount/account/reason |
| GET /deposits | O/M | current held / history |
| POST /deposits/{id}/receive | O/M/C | amount/account/proof |
| POST /deposits/{id}/apply | O/M approval | charge allocations, reason |
| POST /deposits/{id}/refund | O approval | amount/account/reason |
| POST /deposits/transfer | O/M approval | source/target accounts, amount |
| GET/POST /cash-accounts | O | account metadata only |
| GET /cash-movements | O/M/C limited | date/account/category |
| POST /expenses | O/M/C explicit | row, amount/category/account/proof |
| POST /expenses/{id}/reverse | O approval | reason |
| POST /fund-transfers | O | from/to accounts, amount, reason; two legs |
| POST /reconciliation/bank-import-preview | O/M | staged csv asset |
| POST /reconciliation/bank-import | O/M | preview digest; dedupe external ref |
| POST /reconciliation/matches | O/M | bank txn/cash movement/amount |
| POST /reconciliation/matches/{id}/confirm | O/M approval | actual verified amount |
| POST /reconciliation/daily-close | O/M | account/collector/date, counted, discrepancy |
| GET/POST /repairs | O/M | list/create issue & photo/assignee |
| PATCH /repairs/{id} | O/M/assignee explicit | state, version |
| GET /tasks | scope | computed/assigned work |
| PATCH /tasks/{id} | scope | completion where allowed |
| GET /dashboard | scope | period/as_of/row, authoritative counts |
| GET /reports/{kind} | O/M | occupancy,charges,collections,cash,debt,deposit,utility,shop,expense |
| POST /reports/{kind}/export | O/M | async export, masked scope, private download |
| POST /attachments/init | scope | mime,size,sha256,purpose,target ref/draft |
| POST /attachments/{id}/complete | scope | server validates blob metadata/checksum |
| GET /attachments/{id}/url | scope | short-lived signed URL after authorization |
| POST /imports/preview | O | staged attachment, type, schema version |
| POST /imports/{id}/approve | O | totals & digest, explicit confirmation |
| GET /imports/{id} | O | result per line |
| POST /sync/push | scope | ops array (allowlisted op, UUID, base version, payload), per-item response |
| GET /sync/pull | scope | cursor, tombstone/version, minimal data |
| GET /audit-logs | O, authorized M | filters, redacted |
| GET/PATCH /settings | O, scoped read | versioned config; no secrets |
| GET /backups | O | status metadata |
| POST /backups | O | schedule manual backup if infrastructure ready |
| POST /restore-requests | O | request/approval; real restore executed by operator in maintenance window, no unrestricted live DB overwrite |
| GET /health, /ready | infrastructure private | minimal health (no secrets/db detail) |

## Example payloads (synthetic UUID shorthand omitted only in narrative; actual UUID type)
### POST /shop/orders
```json
{
 "client_operation_id":"7f4a70dd-3bf7-4fe0-92bd-9002e17c0e01",
 "tenant_id":"00000000-0000-4000-8000-000000000012",
 "contract_id":"00000000-0000-4000-8000-000000000112",
 "occurred_at":"2026-12-28T02:00:00Z",
 "items":[{"description":"Mì gói và nước uống","qty":"1.000","unit_price_vnd":85000}],
 "payment":{"amount_vnd":35000,"method":"CASH","account_id":"00000000-0000-4000-8000-000000000001"},
 "note":"Giao dịch mẫu"
}
```
Response 201 {order_id, charge_id, gross_vnd:85000, payment_id, allocated_vnd:35000, remaining_vnd:50000, state:"POSTED", audit_id}. If no money received send payment null; server derives totals, ignores client-calculated debt. Client checks active contract snapshot, mismatch TENANT_CHANGED.

### POST /meter-readings
```json
{
 "client_operation_id":"7f4a70dd-3bf7-4fe0-92bd-9002e17c0e02",
 "meter_id":"00000000-0000-4000-8000-000000000021",
 "period_id":"00000000-0000-4000-8000-000000000031",
 "kind":"REGULAR",
 "reading":"1360.000",
 "previous_reading_id":"00000000-0000-4000-8000-000000000041",
 "captured_at":"2026-12-28T02:00:00Z",
 "attachment_ids":["00000000-0000-4000-8000-000000000051"],
 "exception_reason":null
}
```
Response {id, previous_reading:"1250.000", delta:"110.000", status:"RECORDED", attachment_state:"VERIFIED", version:1, anomaly_flags:[]}. Pending proof stays unverified, cannot issue dependent invoice. Meter on server no longer same → VERSION_CONFLICT.

### POST /invoices/batch-preview and issue
Preview body {period_id,row_ids,include_unbilled_shop:true}; response {preview_id,digest,eligible_count,skipped:[{room_id,code,reason}],predicted_charge_total_vnd,prior_debt_vnd,preview_expires_at}. Issue {preview_id,digest,selected_contract_ids}; 202 {job_id,status:"QUEUED"}. Worker retries safely per item; current state recheck. No charge duplicates; issued invoice references not new receivable if already existing.

### POST /payments/preview and /payments
Preview body {tenant_id,amount_vnd:1700000,mode:"SPECIFIC",targets:[{charge_id,amount_vnd:1500000,version:3},{charge_id,amount_vnd:200000,version:2}]}. Server returns {preview_id,digest,confirmed_allocations,credit_vnd,remaining_by_charge,expires_at}. Post body {preview_id,digest,method:"CASH",account_id,occurred_at,client_operation_id,proof_attachment_ids:[],allow_excess_credit:false}. Response {payment_id,allocated_vnd,credit_vnd,cash_movement_id,receipt_id,balances}. If target changed, 409 PAYMENT_STALE with safe current amounts; don't auto convert to advance unless user reconfirms. For receipt mixed funding (deposit) label noncash.

### POST /sync/push
{device_id,ops:[{client_operation_id,operation:"SHOP_POST",base_version:null,occurred_at,payload:{...},depends_on:[]}]} → {results:[{client_operation_id,state:"SYNCED"|"CONFLICT"|"FAILED"|"WAITING_DEPENDENCY",server_id?,error?}],next_cursor}. Do not use sync as arbitrary endpoint proxy; validate permission per operation. If offline upload first, resolve local attachment id to server id & checksum; pending op replay safe. Pull cursor scoped and opaque; tombstones for scope changes; no unnecessary tenant identity.

## Authorization matrix
| Permission | Owner | Manager | Meter reader | Cashier | Shop clerk |
|---|---|---|---|---|---|
| room lookup scoped | yes | yes | yes minimal | yes minimal | yes minimal |
| tenant detail incl PII | explicit | explicit | no | minimal | minimal |
| checkin, contract, rates | yes | scoped/explicit | no | no | no |
| record meter | yes | yes | yes scoped | no | no |
| verify meter / issue invoice | yes | delegated | no | no | no |
| shop sale/credit | yes | yes | no | delegated | yes scoped |
| collect debt | yes | yes | no | yes scoped | shop only |
| financial correction approval | yes | delegated | no | no | no |
| export finance | yes | delegated scoped | no | no | no |
| audit/read users/restore/reopen | owner | delegated audit | no | no | no |

Permissions additive if user multiple roles; row scope union per granted role must be defined (default user scope applies all nonowner roles, no expanding scope through tenant). Sensitive fields separately granted. Every endpoint integration tests direct ID access and scope.


## Hợp đồng đã triển khai cho tổng hợp dãy

GET /api/v1/rows trả danh sách dãy theo mã, với code, name, room_count,
occupancy_counts gồm OCCUPIED, EMPTY, RESERVED và available_count.
available_count chỉ đếm phòng đồng thời EMPTY và READY. Dãy không có phòng
trả các bộ đếm bằng 0. Các trường là tổng hợp từ database, không cần migration.
Đây là API demo local hiện tại. Phạm vi quyền theo dãy vẫn BLOCKED cùng Gate 1.


### Tra cứu phòng trên Web và Mobile

GET /api/v1/rooms nhận row, q (một phần mã phòng), occupancy, availability,
page và page_size tối đa 100. occupancy và availability độc lập. Kết quả
có items, total, page, page_size và filter_summary. Lọc tên hoặc điện thoại
chưa có vì chưa triển khai hồ sơ thuê. Không suy ra công nợ từ trạng thái phòng.
