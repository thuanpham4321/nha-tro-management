# Database — PostgreSQL logical schema
Baseline thiết kế, migration phải review/test; tên bảng nhất quán API. UUID PK default server, all timestamps timestamptz, created_at/updated_at, created_by (nullable for system), version integer for editable rows. Single household, one workspace id for future isolation (optional on immutable child inferred through authorized parent; never trust client row). Amount BIGINT VND nonnegative except signed entries; NUMERIC(14,3) meter/qty, NUMERIC(14,4) rate. Date local DATE; event timestamptz UTC. Sensitive fields encrypted as appropriate, search hashes normalized keyed hash if required. No real seed.

```mermaid
erDiagram
 ROWS ||--o{ ROOMS : contains
 ROOMS ||--o{ CONTRACTS : leased
 TENANTS ||--o{ CONTRACTS : liable
 CONTRACTS ||--o{ CONTRACT_MEMBERS : includes
 ROOMS ||--o{ METERS : assigned
 METERS ||--o{ METER_READINGS : records
 CONTRACTS ||--o{ CHARGES : incurs
 TENANTS ||--o{ CHARGES : owes
 SHOP_ORDERS ||--o{ SHOP_ORDER_ITEMS : includes
 SHOP_ORDERS ||--|| CHARGES : posted_as
 INVOICES ||--o{ INVOICE_ITEMS : presents
 CHARGES ||--o{ INVOICE_ITEMS : referenced
 CHARGES ||--o{ CHARGE_ADJUSTMENTS : corrected
 PAYMENTS ||--o{ PAYMENT_ALLOCATIONS : funds
 CHARGES ||--o{ PAYMENT_ALLOCATIONS : settled
 DEPOSIT_ACCOUNTS ||--o{ DEPOSIT_EVENTS : tracks
 DEPOSIT_EVENTS ||--o{ PAYMENT_ALLOCATIONS : applies
 CASH_ACCOUNTS ||--o{ CASH_MOVEMENTS : ledger
 USERS ||--o{ AUDIT_LOGS : performs
 ATTACHMENTS ||--o{ ATTACHMENT_LINKS : linked
```

## Tables & required fields
Notation ! required, ? nullable, FK references; version for mutable rows. Status enums enforced using CHECK or enum; source / event validity checked in service and DB constraints. Tables below logical, not executable SQL.

| Table | Fields (beyond common PK) | Constraints/index |
|---|---|---|
| workspaces | name!, timezone!, status! | single family seed, unique slug optional |
| users | workspace_id FK!, username!, display_name!, password_hash!, status!, simple_mode!, last_login_at? | unique workspace+username; password never API |
| roles | code!, name!, permissions jsonb! | unique code; owner seed only |
| user_roles | user_id!, role_id! | unique pair |
| user_row_scopes | user_id!, row_id! | unique pair; owner global explicit permission |
| sessions | user_id!, refresh_token_hash!, expires_at!, revoked_at?, device_id?, rotation_parent? | indexed user/expiry; no raw refresh |
| rows | workspace_id!, code!, name!, display_order!, active! | unique workspace+code |
| rooms | row_id!, code!, occupancy!, availability!, base_rent_vnd?, qr_token!, archived_at? | unique workspace code via row or materialized workspace_id; QR unique; index row/status, no overlapping active contract |
| tenants | workspace_id!, full_name!, phone?, identity_ciphertext?, identity_lookup_hash?, address?, status!, notes? | index name/phone authorized; archive not delete |
| contract_members | contract_id!, tenant_id!, member_role!, start_date!, end_date? | no overlap duplicate membership; primary matches contract |
| reservations | room_id!, tenant_id!, held_until!, expected_start!, status!, linked_contract_id? | active hold unique room; expiration review |
| contracts | room_id!, tenant_id!, reservation_id?, start_date!, end_date?, actual_checkout_date?, status!, rent_vnd!, billing_mode!, billing_day?, terms_snapshot jsonb!, prior_contract_id? | PostgreSQL exclusion on room + active/scheduled daterange [start,end); open-ended infinity; lock room for state transitions |
| contract_versions | contract_id!, effective_from!, effective_to?, rent_vnd!, billing_policy jsonb!, reason!, approved_by? | no overlap scope; immutable applied versions |
| resident_details | membership_id!, residence_status?, vehicle_plate?, notes? | data minimal & permission checked |
| rate_versions | service_type!, scope_type!, scope_id?, method!, rate!, effective_from!, effective_to?, rounding!, policy_json! | scope precedence BR06; no scope/service overlap; enforce scope ref via service or separate nullable FK CHECK |
| billing_periods | workspace_id!, start_date!, end_date!, due_date!, state!, closed_by?, closed_at? | unique range/key, CHECK start<end; row/contract custom schedule separately snapshot |
| meters | room_id? or row_id?, type!, serial!, unit!, installed_at!, retired_at?, baseline!, max_counter? | exactly one parent, no active duplicates per location/type unless explicit multiple meters; indexed by parent |
| meter_readings | meter_id!, period_id?, captured_at!, received_at!, kind!, reading!, previous_reading_id?, status!, actor_id!, exception_reason?, approved_by?, anomaly_flags JSONB!, client_operation_id? | nonnegative; unique meter+period+kind for regular active reading; replace/final segments separately; check predecessor; version |
| meter_replacements | old_meter_id!, new_meter_id!, final_reading_id!, baseline_reading_id!, effective_at!, approved_by! | unique old/new, transaction |
| utility_consumptions | contract_id?, room_id!, period_id!, type!, quantity!, segment_refs JSONB!, state!, price_snapshot JSONB? | one active aggregation source key; no tenant charge for empty |
| shop_orders | tenant_id!, contract_id?, room_snapshot!, occurred_at!, status!, gross_vnd!, note?, client_operation_id!, source_key! | unique source/client key; immutable posted; contract tenant consistency |
| shop_order_items | order_id!, description!, qty!, unit_price_vnd!, line_total_vnd!, catalog_id? | line sum gross; quick qty=1 |
| shop_catalog | label!, unit!, current_price_vnd!, active! | optional quick shelf catalog, not stock ledger |
| charges | workspace_id!, tenant_id!, contract_id?, source_type!, source_key!, charge_type!, period_id?, due_date!, amount_vnd!, occurred_at!, state!, rate_snapshot JSONB!, room_snapshot?, created_by! | unique workspace+source_key; index tenant/state/due, contract/period; posted immutable |
| charge_adjustments | charge_id!, delta_vnd signed!, reason!, occurred_at!, period_id!, approved_by!, reversal_of? | immutable; no net negative below allocated; unique reversal ref |
| invoices | contract_id!, tenant_id!, period_id?, kind!, status!, issued_at?, number?, snapshot JSONB!, replaced_invoice_id?, source_key!, preview_digest? | unique number; partial unique active periodic by contract/period/kind; no issued overwrite |
| invoice_items | invoice_id!, charge_id!, amount_snapshot_vnd!, label!, active_ref! | unique invoice+charge; partial unique charge_id WHERE active_ref; active_ref consistent invoice state; no duplicate charge |
| payments | tenant_id!, account_id!, method!, amount_vnd!, occurred_at!, status!, external_ref?, client_operation_id!, note?, actor_id! | unique workspace/operation id; posted immutable; index tenant/date; bank unique ext ref if provided+account |
| payment_allocations | charge_id!, payment_id? or deposit_event_id?, amount_vnd!, direction! (APPLY/REVERSE), reversal_of?, occurred_at!, actor_id! | exactly one source FK; positive amount; reverse one active allocation; aggregate cap with locks |
| payment_refunds | payment_id!, amount_vnd!, account_id!, occurred_at!, reason!, approved_by!, status!, client_operation_id! | only unused credit after unallocate; immutable, unique idempotency |
| deposit_accounts | tenant_id!, reservation_id? or contract_id!, currency! | one target FK; unique reservation/contract, tenant consistent |
| deposit_events | deposit_account_id!, event_type!, amount_vnd!, occurred_at!, cash_account_id?, related_event_id?, transfer_group_id?, reason?, approved_by? | event RECEIVE/TRANSFER_IN/TRANSFER_OUT/APPLY/REFUND/REVERSE; related reversal immutable; transfer paired same group; held ≥0 under lock |
| cash_accounts | workspace_id!, label!, kind!, opening_balance_vnd!, active! | access limited, opening not revenue; avoid bank credentials |
| cash_movements | account_id!, signed_amount_vnd!, category!, source_type!, source_id!, occurred_at!, collector_id?, transfer_group_id?, reversed_of? | unique source+account+leg; category RENT/SHOP/OTHER/DEPOSIT/EXPENSE/REFUND/TRANSFER/OPENING (payment split classify via allocations report, cash movement category PAYMENT_UNALLOCATED if mixed); immutable |
| expenses | row_id?, category!, amount_vnd!, account_id!, occurred_at!, status!, repair_id?, note!, actor_id! | unique active linked repair expense if policy one; source key idempotent; reverse not delete |
| bank_transactions | account_id!, external_txn_id!, amount_signed_vnd!, occurred_at!, reference?, import_batch_id!, state! | unique account+external_txn_id, no secret |
| reconciliation_matches | bank_transaction_id?, cash_movement_id!, matched_vnd!, status!, confirmed_by?, confirmed_at? | lock match amounts, confirmed totals ≤ both; manual cash closing scope via daily_closings |
| daily_closings | account_id!, collector_id?, local_date!, expected_vnd!, actual_vnd!, discrepancy_vnd!, state!, approved_by? | unique account/collector/date; close snapshots |
| repairs | room_id?, row_id!, title!, description?, priority!, status!, assignee_id?, completed_at? | no occupancy override, scope row; expenses link |
| tasks | source_type!, source_id!, row_id?, assignee_id?, due_at?, status!, title! | unique source+kind/due as applicable |
| attachments | workspace_id!, object_key!, mime!, size_bytes!, sha256!, status!, uploaded_by!, capture_at?, verified_at? | private key unique; PENDING/VERIFIED/REJECTED; hash; no external public url stored |
| attachment_links | attachment_id!, entity_type!, entity_id!, purpose! | unique link; service validates supported target/ref and scope; orphan cleanup only pending per policy |
| audit_logs | actor_id?, verb!, entity_type!, entity_id!, request_id!, occurred_at!, reason?, redacted_diff JSONB!, row_id? | append-only, index entity/date, redact PII/secret |
| idempotency_keys | workspace_id!, actor_id!, operation!, key!, payload_hash!, response JSONB!, created_at! | unique actor/workspace/operation/key; same hash same response; retention >= offline retry horizon (financial permanent source key) |
| jobs | type!, scope JSONB!, status!, progress!, result_summary JSONB!, idempotency_key!, requested_by! | unique operation key; resumable |
| job_items | job_id!, source_key!, state!, result JSONB?, error_code? | unique job+source_key; each atomic |
| import_batches | type!, file_attachment_id?, status!, checksum!, created_by!, approved_by?, totals JSONB! | unique type+checksum or explicit version; dry run |
| import_rows | batch_id!, line_no!, normalized JSONB!, errors JSONB!, status!, source_key! | unique batch/line; avoid sensitive raw logs |
| notifications | task_id?, recipient_user_id!, channel!, status!, content_redacted?, sent_at? | internal first, external explicit integration only |
| settings | workspace_id!, key!, value JSONB!, version!, updated_by! | unique workspace/key, no secrets; rate history separately |

## Index, integrity, state, derived views
- DB FK RESTRICT/CHECK money positive or signed allowed; not cascade delete historical records. Unique conditional indexes for active invoices/room reservation, exclusion for date/period overlaps; backend domain checks in transactions. Use workspace guard via joins for child resources; no cross workspace. Ordered row locks for payment/charge/deposit/close, SELECT FOR UPDATE, advisory lock for batch generation if required; retry deadlock safely.
- Derived views: v_charge_balance (amount + adjustments − effective allocations); v_tenant_receivable grouped charge; v_payment_credit; v_deposit_held; v_cash_balance; v_room_summary occupancy + open work and current contract. Do not persist independent mutable totals. If materialized for performance verify refresh/checksum and do not use stale cache to post money.
- Store snapshots invoices, rate versions, shop item, historical labels. Event reversals reference original, uniqueness to prevent repeat. Invoice item active ref toggled only cancellation/replacement transaction; unchanged history.
- Opening charge contract nullable but tenant mandatory and row provenance snapshot explicit; scope must resolve opening row id via metadata or actual FK, add dedicated row_id on charges/receivables if needed; never authorize on a display label. Each expense/charge/ledger event with appropriate immutable row/contract provenance for RBAC/reporting; split payment allocation across rows using charge row, cash account visibility owner-controlled. 
- Demo seed: exactly 8 row records and rooms A001–H100; synthetic tenants "Khách mẫu 001" etc, occupancy 740 occupied/42 empty/12 reserved/6 empty repair (total 800; available empty count 42); use explicit seed flags so never run in production; dummy data rates configurable and labeled. Seed rerun idempotent; ensure source/allocate constraints, no real phone/CCCD. Include edge cases: one unbilled shop debt, partially paid, overpay, closed former tenant, replaced meter, unverified reading, no duplicate keys.

## Migration plan
1. Base schema + roles/scope + rooms + seed; 2. tenants/contracts/reservation/deposit accounts; 3. meters/rates/periods/attachments; 4. charges/shop/invoices; 5. payments/allocation/ledger/reconciliation; 6. operations/tasks/report/index/exports; 7. imports/sync hardened. Review SQL and migrate DB from blank + upgrade previous version. Backfill in reversible stages; destructive schema require explicit PO approval + verified backup. Never run demo seed in real DB.
