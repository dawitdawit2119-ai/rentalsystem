# Rental System Master Plan

Date: 2026-11-30. Status: **PROPOSED, plan only.** No code was changed. Dawit approved R-01 to R-04 (typed 2026-11-30). No stage and no code is approved. Detail: [RENTAL_A0_A1_PLAN.md](RENTAL_A0_A1_PLAN.md).

Scope: every feature in the Guba "Rental Management System Proposal" (22 modules, 29 functional areas) + the Legal features already started in this folder + the o9-style planning capabilities that fit rentals.

Labels: READ = seen in a file. SECONDARY = from law summaries, not the official gazette. PROPOSED = a design choice here. NOT CHECKED = unknown.

---

## 1. The product in one page

One product with three parts on one core. The **lease** joins them.

| Part | What it does | Origin |
|---|---|---|
| **Core** | People, buildings, units, leases, documents, roles, money ledger | New, plus parts of this folder |
| **Manage** | Bills, invoices, payments, shared costs, utilities, repairs, reports | Guba proposal |
| **Legal** | Fayda signing, deed check, woreda registration, rent-law rules, disputes | This folder |
| **Plan** | What to do today, cash forecast, empty-unit forecast, what-if | o9 ideas |

The full story it must deliver: find unit → agree → sign → register → bill every month → collect → repair → renew or move out → settle deposit → know what to do next.

Proposed first customer: **a company that rents out residential buildings**, because it uses all parts. Small landlords and commercial buildings follow on the same engine.

### Naming rule
In property software "tenant" means two things. In this system: **organization** = the customer company; **renter** = the person or company living in or using the unit. The word "tenant" may appear on screens, never in code for isolation.

---

## 2. What exists today (READ)

Keep, extend or rewrite:

| Item | Today | Action |
|---|---|---|
| NestJS module structure | 6 tables: User, WoredaOfficial, Property, Contract, ContractSignature, EscrowTransaction | Keep structure, new schema |
| Login and roles | A person can choose their own role, including admin and woreda official (`auth.service.ts`) | Rewrite |
| Payments | Payment messages not verified; replay can pay twice; payouts simulated; no refund path | Rewrite |
| Money type | Float | Replace with exact decimal |
| Property | No create endpoint; no units | Rewrite |
| Flutter mobile app | Calls `/api`, server is `/api/v1`; fakes success on every error | Keep screens, rewrite data layer |
| Woreda portal (Flutter web) | Accepts any password; adds invented totals (1,380 leases, 24.5M birr) | Rebuild in the web app |
| Karta reader (Python) | Image step runs (TESTED on one synthetic image); names run into the next line; offline mode returns a fixed name | Fix, always human-reviewed |
| AI clause, price, voice | Faked or not called from contract creation | Rebuild as listed in section 10 |
| Contract PDF | Amharic drawn with a font that cannot show it (should fail, not run) | Embed an Ethiopic font |
| Git, tests, migrations, lockfile | None | Stage A0 |

### Current code that disagrees with itself or with the law summaries
| Code says (READ) | Problem |
|---|---|
| Law title "Residential **and Commercial**" | Summaries say **residential**, urban centres only (SECONDARY) |
| Notice 90 days in the mobile app, 60 days in the portal | They contradict each other |
| Maximum rent rise 10% | Summaries: set yearly by the regulator; no fixed 10% found (SECONDARY) |
| Default lease 12 months | Summaries: minimum two years (SECONDARY) |
| First payment = rent + deposit (up to 2 months) + fee | Summaries: advance not above two months. Whether a deposit counts is a **lawyer question** |
| "Fully compliant" in README and schema | Not proven. Remove this claim |

---

## 3. Who uses it

| # | User | Door | Main work | Sees |
|---|---|---|---|---|
| 1 | Platform admin | Office | Open organizations, support | No client data without a timed, logged grant |
| 2 | Organization owner | Office + app | Everything, approvals | Own organization |
| 3 | Property manager | Office + app | Units, leases, move-in/out | Assigned buildings |
| 4 | Leasing staff | Office | Empty units, new leases | Assigned buildings |
| 5 | Accountant | Office | Bills, payments, tax, closing | Own organization money |
| 6 | Technician | App, offline | Repairs, meter readings | Assigned jobs only |
| 7 | Auditor | Office | Read and export | Read only, logged |
| 8 | Small landlord | App | Own house, contract, rent | Own property |
| 9 | Owner abroad | App | Watch, approve, reports | Own property |
| 10 | Agent with power of attorney | App + office | Act for an owner | Only what the owner granted, until the end date |
| 11 | Renter (person) | App or SMS | Sign, pay, receipts, requests, disputes | Own leases |
| 12 | Renter (company) | App | Same, several staff | Own leases |
| 13 | Guarantor | App or SMS link | Sign the guarantee | That guarantee |
| 14 | Woreda officer | Woreda door | Check, register, reject with reason | Submitted files of own woreda |
| 15 | Woreda supervisor | Woreda door | Reassign, statistics, disputes | Own woreda |
| 16 | Public | Public page | Scan contract QR | Valid / not valid only |

Rules:
- One person, many roles. A landlord here may be a renter there.
- Two people must approve: refunds, write-offs, bank account changes, role grants, deposit deductions above a limit.
- Nobody grants a role to themself. Woreda roles are created only from a signed government list.

---

## 4. Architecture

```
 MOBILE APP (Flutter)        WEB (React/Next.js)           NO SMARTPHONE
 renter, landlord,           office / woreda / public      SMS, office staff
 technician, agent           three addresses, one codebase
        |                            |                          |
        +----------------------------+--------------------------+
                                     |
                  ONE SERVER (NestJS modular monolith)
   core | leasing | billing | ledger | payments | legal | operations |
   documents | notify | reporting | planning | extensions
                |                                   |
        PostgreSQL + file storage           Worker (same code, separate process)
        row-level security                  bill runs, reminders, payment checks
                                                    |
                                       Python service: deed reader
                                     |
   ADAPTERS: Fayda, Telebirr, Chapa, banks, SMS, email, Telegram,
             tax e-invoice, accounting export, woreda system (later)
```

| Choice (PROPOSED) | Why | Where it is weaker |
|---|---|---|
| One server in modules, not many services | Billing, ledger and lease change must succeed or fail together | Cannot scale one module alone; the worker and deed reader are separate for this reason |
| PostgreSQL with row-level security | A forgotten filter in code still cannot leak another organization | More work in tests and connection handling; must be proven with the real runtime user |
| Jobs and outbox inside PostgreSQL | A bill and its message are saved together; one server less to run | Lower ceiling than a dedicated queue. Add Redis only when measured |
| Keep Prisma; raw SQL migrations for constraints | Reuses current code | Overlap constraints and policies are outside Prisma's schema language |
| React web for office and woreda | Large tables, printing, weak internet | Two UI technologies (Flutter and React) |
| Adapters for every outside service | Other countries and providers later | More interfaces to maintain |
| Rent-law and tax rules as dated data, not code | Laws change; other countries | Needs an owner who keeps rules current |

Deployment: cloud, on-premise and hybrid are all in the proposal. Order: one cloud installation first, then one packaged single-organization on-premise installation of the **same build**, then hybrid (on-premise plus off-site backup). Never a separate code version per client. Hosting location of personal data must be confirmed against Proclamation 1321/2024 (NOT CHECKED).

Languages: Amharic and English from the first screen; text in files, so others can be added. Ethiopian and Gregorian dates side by side. Times in Africa/Addis_Ababa; storage in UTC.

---

## 5. Rules that must hold everywhere

1. **A signed lease version never changes.** Any change of rent, term, parties or unit creates a new version, and the registered copy always equals the signed one.
2. **Money is exact.** Decimal, never Float. Every amount carries a currency.
3. **Nothing in the ledger is edited or deleted.** Corrections are reversals with a reason.
4. **Every money event can arrive twice and count once.** Unique keys in the database, not only checks in code.
5. **A payment counts only after asking the provider or bank**, never because a message or screen says so.
6. **No unit has two active leases at the same time.** Enforced by a database exclusion constraint.
7. **No fake success.** If the server fails, the screen says so.
8. **No deposit money is held by us** until a licence question is answered. A bank or wallet partner holds it, or the system only records that the landlord holds it.
9. **Every sensitive action is logged** with who, when, before and after. Logs are append-only and exportable.
10. **Each organization, building, renter and woreda boundary is tested** with a request that must be refused.
11. **Automation proposes; people decide** on refusing a renter, ending a lease, deducting a deposit or reporting anyone.

---

## 6. Data model

Names are a first list, about 160 tables (counted). Every organization-owned table has `org_id` and row-level security.

**Access:** identity, credential, session, device, organization, org_member, role, permission, role_permission, member_scope, delegation (power of attorney), approval_request, support_grant, audit_event
**Party:** party (person or company), party_contact, party_id_document, fayda_verification, party_bank_account, party_relationship, consent
**Property:** portfolio, property, building, floor, unit, unit_type, unit_status_event, amenity, title_deed, deed_check, ownership_share, owner_agreement, unit_photo, unit_inspection, inspection_item, key_handover
**Leasing:** lead, unit_viewing, application, reservation, lease, lease_version, lease_party, lease_unit, lease_clause, clause_template, escalation_rule, lease_event, renewal_offer, notice, move_in, move_out, occupancy, guarantor
**Legal:** signing_session, signature, registration_submission, submission_document, registration_decision, registration_certificate, public_verification, legal_rule, legal_rule_check, dispute, dispute_document, dispute_event
**Charges:** charge_type, service_catalog_item, charge_schedule, charge, bill_run, bill_run_item, invoice, invoice_line, credit_note, statement, dunning_policy, dunning_step, dunning_event, payment_promise, write_off
**Money:** account, journal, journal_line, accounting_period, payment, payment_allocation, payment_provider_event, payment_link, receipt, refund, payout, bank_statement, bank_statement_line, reconciliation_match, deposit_agreement, deposit_movement, tax_rule, tax_document, withholding_certificate
**Shared costs and utilities:** cost_pool, pool_member, allocation_rule, cam_budget, cam_estimate, cam_actual, cam_reconciliation, cam_statement, meter, meter_assignment, meter_reading, tariff, tariff_step, utility_bill
**Operations:** maintenance_request, work_order, work_order_task, work_order_cost, preventive_plan, asset, asset_condition, vendor, vendor_bill, spare_part
**Documents and messages:** document, document_version, document_link, document_access, template, message, message_delivery, notification_preference
**Extension and integration:** custom_field, form_definition, form_version, form_submission, workflow_definition, workflow_version, workflow_instance, report_definition, report_schedule, module_setting, custom_module, api_client, webhook_subscription, webhook_delivery, import_batch, import_row, job, outbox_event
**Planning:** daily_unit_snapshot, forecast_run, forecast_value, forecast_accuracy, action_item, action_feedback, scenario, scenario_assumption, scenario_result

### Keys that protect us
| Danger | Protection |
|---|---|
| Two leases on one unit | Exclusion constraint on unit + date range of active leases |
| Same rent billed twice | Unique (charge_schedule, period_start, adjustment_no) |
| Same payment counted twice | Unique (provider, provider_reference) and unique event id |
| Payment allocated beyond its amount | Row lock on the payment and a checked allocated total |
| Invoice numbers missing or repeated | Number taken inside the issue transaction, per organization and series |
| Same meter billed twice | Unique (meter, period); reading cannot go down without a replace or rollover record |
| Fayda number guessed from its hash | Keyed hash with a secret kept outside the database; the plain number is not stored unless law requires it |
| Woreda reads company data | Officers can read submission tables only, filtered by woreda |

---

## 7. Core engines

### 7.1 Lease
States: draft → offered → signing → signed → active → notice given → ended → settled; plus void (before active only). Registration has its **own** state: not required, due, submitted, returned, registered, overdue. Mixing the two, as the current `ContractStatus` does, makes "paid but not registered" impossible to describe correctly.

### 7.2 Billing
- A lease version produces charge schedules: rent, service charge, parking, fixed utilities, shared-cost estimate, tax lines.
- Frequency: month, quarter, half-year, year or custom. Bill **in advance** or in arrears. Calendar: Gregorian or Ethiopian; the 13th month (ጳጉሜ) rule is written in the lease and shown before signing.
- Pro-rating: actual days in the period, rounded once per line, last line takes the remainder so the total always matches.
- Bill run: preview → check exceptions → approve → issue. Re-running never duplicates. One bad lease does not stop the others; failures are listed.
- Change during a period: the old part is credited and the new part billed, both visible.

### 7.3 Ledger
Double entry, minimum accounts: receivable, bank, wallet clearing, rent income, other income, advance rent (liability), deposits held (liability), tax payable, withholding receivable, owner payable, vendor payable, write-off, rounding.
Advance rent becomes income only when its period arrives. A deposit is never income unless a deduction is approved. Closed periods cannot be posted to.

### 7.4 Payments
Bank transfer, Telebirr, Chapa; others through adapters. The summaries say residential rent is paid **only by bank or legal electronic payment** (SECONDARY), so cash is off by default for residential leases and can be allowed only for lease types where the law permits.
Flow: create reference → renter pays → message received and stored raw → **we ask the provider** → post once → allocate oldest due first unless the payer chose → receipt.
Bank matching: import statement, match by reference, then amount + payer + date; anything uncertain goes to a person.

### 7.5 Deposits
Modes: recorded only (landlord holds) or partner held (bank/wallet). Movements: received, partner confirmed, deduction proposed, renter agreed or disputed, refunded. Every deduction needs a photo or invoice. The current "release" that only changes a status is removed.

### 7.6 Shared costs (CAM)
Cost pool → members → allocation by area, equal share, fixed percent, meter or occupied days. Empty units: the owner's share unless the lease says otherwise. Budget and monthly estimate → yearly actual → difference billed or credited → statement showing pool, rule, share and arithmetic. Caps and exclusions per lease.

### 7.7 Utilities
Sub-meters with photo readings; stepped tariffs with dates; meter replacement; estimated readings marked as estimates and corrected later; shared bills divided by rule. Provider integration only if a provider offers it (NOT CHECKED).

### 7.8 Maintenance
Request (app, SMS or office) → triage → work order → technician → parts and cost → renter confirms → cost to owner, pool or renter. Preventive plans per asset. Safety jobs (gas, electricity, lift, fire, structure) jump the queue.

### 7.9 Rent-law rules
Each rule: country, city, property use, article, text, value, valid from/to, source, **status verified / unverified**. Verified rules may block; unverified rules only warn. Nothing is hard-coded in the apps. Commercial leases use a different rule set.

Starting list, **all unverified until a lawyer confirms against the gazette** (SECONDARY):

| Topic | What the summaries say |
|---|---|
| Scope | Residential, urban centres; hotels, guesthouses, pensions excluded |
| Form | Written, authenticated, registered, including renewals |
| Deadline | 30 days from signing; unregistered contract has no effect; penalty up to three months' rent |
| Minimum term | Two years |
| Advance | At most two months' rent |
| Payment | Bank or legal electronic only |
| Increase | Yearly, set by the regulator, announced 1 June, valid from 30 June. **Calendar basis to confirm** |
| Cap exemptions | New unit four years from first registration; existing unit rented first time two years |
| Renter ends | Two months' notice |
| Owner ends | Six months if ownership passes by inheritance or debt sale; no notice for listed faults |
| Late rent | 15 days first time, 7 days second |
| Empty units | City may add 25% of property tax after 6 months (or 1 year) |
| Disputes | Regulator → grievance committee → court. Sources disagree on 30 days vs 30 working days |

### 7.10 Tax
Not in the proposal and not in the folder. VAT, withholding, rental income tax, stamp duty and Ministry e-invoice are dated rules per organization, lease use and renter type. **No rate is entered until an accountant confirms it.** Invoices, credit notes and receipts are built so the e-invoice adapter can be required before issue.

---

## 8. Screens

**Office web (58)**
Today list; global search; my tasks; approvals ·
Portfolios; properties; building page; unit list; unit page; occupancy history; unit map; inspections; deeds ·
Parties; party page; verification; owner agreements; vendors ·
Leads; viewings; applications; lease list; lease wizard; lease page; version compare; renewals; notices; move-in; move-out and settlement ·
Charge catalog; schedules; bill run; invoices; credit notes; statements; late rent; promises; payments; allocation; bank matching; refunds; deposits; tax papers; periods and journals ·
Cost pools; CAM reconciliation; meters and readings; tariffs and utility bills; requests; work orders; preventive plans; assets ·
Documents; templates; messages; dashboards; reports; settings (roles, workflow, forms, fields, modules, integrations, import, audit)

**Woreda web (10):** sign-in; queue; file check; decision; certificate; search; overdue; disputes; statistics; officers.
**Public web (3):** contract check; product information; help.
**Mobile app (about 25):** sign-in and Fayda; home by role; my leases; lease and PDF; sign; pay; receipts; deposit; requests; messages; dispute; documents; profile and consent · landlord: properties, add unit, deed photo, income, approvals, reports · technician: jobs, job, reading, parts, offline queue, handover inspection.

Every screen: Amharic and English, loading, empty, error, no-permission and offline states. Staff screens stay simple: one main action.

---

## 9. Planning (o9 ideas that fit)

Order: simple, explainable rules first; advanced models only if they beat the simple one on real history.

| Capability | Method to start | Shown to the user | Advanced only when |
|---|---|---|---|
| **Today list (control tower)** | Birr at stake × urgency by deadline; safety always first | "Lease B-204 ends in 40 days: 18,000 birr a month" + one action | Feedback shows the ranking is wrong |
| **Cash forecast** | Scheduled charges × this organization's own collection pattern by age; known bills and loans | Low / likely / high, and why | 12+ months of history |
| **Empty-unit forecast** | Share renewed and time-to-let by unit type, counting still-empty units properly (Kaplan–Meier); small groups pulled toward the portfolio average | Expected empty days and lost rent | Enough finished vacancies per type |
| **Late rent warning** | Own payment dates, last periods | Earlier reminder | Never a cross-company score; never refuses housing |
| **Repair priority** | Safety first; then best total value inside the budget, solved exactly (0/1 knapsack) | Chosen and left-out jobs with reasons | Dependent jobs or crews → integer solver |
| **What-if** | Same engines on changed assumptions, saved separately, never written to real data | Side by side | Large portfolios |
| **Profit by unit and building** | Income minus direct and allocated cost, rule visible | Waterfall | — |
| **Preventive maintenance** | Time and usage plans, repeat-failure flags | Next due and cost | Failure history exists |
| **Rent suggestion** | Comparable own units, inside verified legal limits | Range, not one number | Enough market data |
| **Ask and explain (Amharic)** | AI may only read figures from the engines, with links to the records | Answer with source | After figures are trusted |

Accuracy: every forecast is stored with its date and compared later with what happened, against a naive "same as last period" forecast. If it does not beat that, it is hidden or marked weak.

**Record from day one (cannot be rebuilt):** unit status every day, lead and viewing dates, asked and agreed rent, due/paid dates, promises, notices and reasons, repair open/close and cost, forecasts shown, action taken or ignored.

Left out because they solve goods problems: multi-warehouse stock, transfers, production, fleet routing, order promising, trade promotion. Left for very large customers: heavy solvers, SAP/Oracle write-back.

---

## 10. AI already described in `AI_FEATURES_PLAN.md`

| Feature | Plan |
|---|---|
| Deed (Karta) reader | Fix field boundaries; measure on real consented deeds; a person always confirms; no automatic approval at a similarity score alone |
| Clause check | Exact rules first; AI only points at sentences for a person to read; called on every lease creation |
| Rent anomaly / tax flag | **Hold.** Reporting customers to authorities needs a legal basis, a government agreement and your decision. False alarms harm people |
| Voice complaint | Record and transcribe with consent; renter confirms the text; a person classifies |
| ID fraud vision | After Fayda works; advice only, with appeal |

---

## 11. Stages

Full scope is kept. Each stage is usable on its own. Sizes are relative; **no dates are given because the team's capacity is unknown.** The proposal's 16 weeks for everything should not be promised.

### A. Safe base and properties (L)
- **A0** Git, lockfile, formatting, test runner on real PostgreSQL, migrations, CI, secrets out of files, backups and a restore test. Remove fake data and fake success everywhere.
- **A1** Login, Fayda test adapter, roles, scopes, delegation, approvals, audit, row-level security.
- **A2** Party, portfolio, property, building, unit, status events, documents, search.
- **A3** Lease and versions, occupancy, move-in, notices (no signing yet).
- **A4** Import from Excel for properties, people and current leases; daily snapshots start.
- *Done when:* organization X cannot read Y by any route; two people cannot lease the same unit at once; restore works.

### B. Bills and money (L)
- **B1** Ledger, charge catalog, schedules, pro-rating, Ethiopian calendar.
- **B2** Bill run, invoices, credit notes, statements, numbering, tax rules, e-invoice adapter.
- **B3** Payments, provider verification, allocation, receipts, bank matching, refunds with two people.
- **B4** Late rent, reminders by SMS/app, promises, write-offs; deposits.
- **B5** Renter app: bills, pay, receipts. **First Today list** (ending leases, late rent, empty units).
- **B6** Opening balances import; period close.
- *Done when:* replayed and simultaneous payments count once; a crash in the middle of a bill run leaves no duplicate; ledger always balances; accountant confirms sample papers.

### C. Signing and registration (L)
- **C1** Verified rule table; lawyer review; templates in Amharic and English with a correct font.
- **C2** Signing with Fayda (live only with an agreement), signature evidence, public QR check.
- **C3** Deed reader with human review. Registration file to print; deadline countdown.
- **C4** Woreda door: queue, decision, certificate, statistics from real rows only.
- **C5** Renewals, changes, termination with legal notice, disputes.
- *Done when:* a changed byte in the contract is detected; an officer cannot open another woreda's file; works with no government link.

### D. Operations (L)
- **D1** Requests, work orders, costs, technician app offline, preventive plans, assets, vendors.
- **D2** Meters, readings, tariffs, utility billing.
- **D3** Cost pools, estimates, CAM reconciliation and statements.
- **D4** Inspections, move-out settlement, deposit deductions with evidence.
- *Done when:* pool shares add up exactly to the cost; the offline queue never loses or doubles a reading.

### E. Insight, builders and scale (XL)
- **E1** Dashboards, standard reports, report builder with row security, Excel/PDF, schedules.
- **E2** Custom fields, forms, workflow builder, module switches; then **module builder** (last: the riskiest promise; limited to new record types with forms, lists, workflow and reports; no custom code).
- **E3** Integration hub: API, webhooks, accounting export, utilities, woreda system if available.
- **E4** Full migration tools with reconciliation report.
- **E5** Planning: cash, vacancy, repair priority, what-if, profit, ask-and-explain.
- **E6** On-premise package, hybrid backup, large-portfolio load tests.

**Across all stages:** user guides, in-app help, training material, support desk, monitoring, uptime reporting.

Earlier I put migration and planning only in E. Import moved to A4/B6, because the first customer cannot start without it, and recording for planning starts in A4.

---

## 12. Trace: every proposal feature

| # | Proposal scope module | Stage |
|---|---|---|
| 1 | Users, roles, access | A1 |
| 2 | Portfolio | A2, E1 |
| 3 | Property and unit | A2 |
| 4 | Tenant (renter) | A2 |
| 5 | Occupancy history | A3 |
| 6 | Leasing and contract | A3, C1–C5 |
| 7 | Move-in and move-out | A3, D4 |
| 8 | Rent schedule and billing | B1–B2 |
| 9 | Invoicing and dunning | B2, B4 |
| 10 | CAM | D3 |
| 11 | Payments | B3 |
| 12 | Maintenance | D1 |
| 13 | Utilities | D2 |
| 14 | Financial management | B1–B6, E5 |
| 15 | Analytics, dashboards, report builder | B5, E1 |
| 16 | Documents | A2, C1 |
| 17 | Configuration, form and module builder | E2 |
| 18 | Integration and API | B3, E3 |
| 19 | Migration, validation, backup | A0, A4, B6, E4 |
| 20 | Deployment and go-live | A0, E6, each stage |
| 21 | Training and change | Each stage |
| 22 | Support | Each stage |

The 29 functional areas map into the same rows; the ones not named above are workflows and approvals (A1 basic, E2 builder), audit (A1), lease renewals (A3, C5), service catalog (B1), module management (E2), messages (B4), SaaS isolation (A1). The proposal's numbering **skips 22**, so it lists 28 items, not 29.

Non-functional: security A0–A1; performance and scale E6 with tests per stage; availability and backup A0; usability and languages from A2; maintainability A0; interoperability E3; audit A1. The targets in the proposal (99% uptime, ≥99.5% billing accuracy) need a written measuring method. **For billing the goal should be 100% reconciled**, with errors found and corrected openly.

---

## 13. How each part is proven

| Area | Proof |
|---|---|
| Every fix | Test fails without it, passes with it |
| Isolation | Real PostgreSQL with the real runtime user; refused requests for each role |
| Money races, crashes | Real PostgreSQL, two connections, killed process |
| Bill arithmetic | Property tests: totals equal parts for any dates and rates |
| Screens | Clicked through as each role, in both languages |
| Deed reader | Field accuracy on real, consented samples, reported per field |
| Forecasts | Compared with naive on later real data |
| Security | Independent review; money and personal data get a second reviewer |

---

## 14. Risks

| Risk | Consequence | Answer |
|---|---|---|
| Holding deposits without a licence | Legal trouble, frozen money | Partner holds; ask a lawyer before B4 |
| Wrong legal rule in software | Invalid contracts, penalties for users | Verified/unverified status; lawyer sign-off |
| Woreda does not connect | Legal part stuck | Print file first |
| Fayda access refused or late | No live signing | Adapter and test mode; ask early |
| Personal data leak | Harm to renters, penalties | Section 5, least data, deletion schedule |
| Module builder too big | Delays all | Last, limited definition |
| Scope promised in 16 weeks | Broken trust | Stage contracts |
| One-person knowledge | Project stops | Git, documents, second reviewer |
| C: disk almost full (1.4 GB free on 30 Nov) | Installs and builds fail | Free space before A0 |

Against large foreign products (Yardi, AppFolio, Buildium): expected weaker in accounting depth and bank links at first; expected stronger in Ethiopian law, Fayda, Amharic, Ethiopian calendar and local payment. General knowledge, NOT CHECKED.

---

## 15. Decisions needed from Dawit

| ID | Question | Recommendation |
|---|---|---|
| R-01 | First customer | Company with residential buildings — **APPROVED 2026-11-30** |
| R-02 | Server and web choice | NestJS kept; React web; Flutter app kept — **APPROVED 2026-11-30** |
| R-03 | Deposits | Record or partner held; we do not hold — **APPROVED 2026-11-30** |
| R-04 | Rent anomaly reports to authorities | Hold — **APPROVED 2026-11-30** |
| R-05 | Is Guba Technology PLC registered, and who owns this product? | Answer before contracts |
| R-06 | Is a client waiting on the proposal? What was promised? | Correct the proposal first |
| R-07 | Price model | Per unit per month to test; not studied |
| R-08 | Rule for ጳጉሜ rent | Ask three landlords and a lawyer |
| R-09 | Cash for commercial leases | Off until the accountant confirms |

**Before sending the proposal to anyone:** remove hospital text (p. 21 "patient engagement", p. 27 "Health Management System", p. 35 "health OS", p. 47), fix "his architecture" (p. 37), the missing item 22, the two different phase plans, and add price, team, law, tax, Fayda, Amharic and local payments.

---

## 16. Not checked

- The official gazette text of Proclamations 1320/2024 and 1321/2024 and Addis Ababa Directive 7/2024; the journal article was blocked.
- Tax treatment of rent, deposit licence, e-invoice duty for landlords.
- Fayda, Telebirr, Chapa, bank, SMS, utility and woreda access terms.
- Whether the backend or apps run (install failed; they were read only).
- Table and screen counts are first lists, not a finished schema.
- Market size, price and competitors in Ethiopia. Team size and weeks.

Sources for law summaries: etcassation.blogspot.com (2025/06 rent control), dablolawfirm.com (Directive 7/2024), dmethiolawyers.com (disputes).
