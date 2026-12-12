# Rental System: detailed plan for A0 and A1

Date: 2026-11-30. Status: **PROPOSED, plan only.** No code, database or existing source file was changed.

Parent: [RENTAL_MASTER_PLAN.md](RENTAL_MASTER_PLAN.md).
Approved by Dawit (typed 2026-11-30): **R-01** first customer is a company with residential buildings; **R-02** keep NestJS, React web, keep Flutter app; **R-03** deposits are recorded or partner held, we do not hold them; **R-04** tax/anomaly reports to authorities are on hold.
Not approved: any code, and everything in section 8.

Labels: READ = seen in the file. PROPOSED = design choice. NOT CHECKED = unknown.

Goal of A0: a project that can be trusted to build on. Goal of A1: nobody can enter, see or approve what they should not.

---

## 1. What we are fixing (READ in current code)

| ID | Problem | Where | Harm | Fixed in |
|---|---|---|---|---|
| H1 | Anyone chooses their own role, including `PLATFORM_ADMIN`; an existing user can become a woreda official | `backend/src/modules/auth/auth.service.ts:70, 100-120` | Full control | A1.2, A1.4 |
| H2 | The Fayda code is checked against the transaction, but **the FIN is not compared with the one that requested it**. Ask with your FIN, verify with another person's FIN, and you are logged in as them | `fayda-client.service.ts`, `verifyOtp`, sandbox branch; in the live branch the returned identity is not bound to the FIN either | Account takeover | A1.7 |
| H3 | Sandbox is the default. Code `123456` is always accepted and every user becomes "Abebe Bekele" | `fayda-client.service.ts:47, 111, 167` | Fake identity if a setting is missing | A0.5, A1.7 |
| H4 | If the Fayda public key is missing, any long text counts as a valid signature, also in live mode | `fayda-crypto.service.ts:35` | Forged identity | A1.7 |
| H5 | Missing or broken mTLS files silently fall back to ordinary HTTPS | `fayda-client.service.ts:71, 96` | Weaker link, unnoticed | A1.7 |
| H6 | The login secret has a value written in the code, used if the setting is missing | `auth.module.ts:20`, `jwt.strategy.ts` | Anyone who reads the code can log in as anyone | A0.5 |
| H7 | `.env.example` is loaded as a real settings file | `app.module.ts` | Example secrets used live | A0.5 |
| H8 | Passwords written in `docker-compose.yml`; database and Redis ports open | `backend/docker-compose.yml` | Known passwords | A0.2 |
| H9 | A settings file with secrets sits in a OneDrive folder | `backend/.env` (name seen, **content not opened**) | Secrets copied to the cloud | A0.1 |
| H10 | Login lasts 7 days and cannot be cancelled; the token carries phone and FIN hash | `auth.module.ts:22`, `auth.service.ts` | Stolen phone stays in | A1.3 |
| H11 | FIN hash has no secret; 12 digits can be tried one by one | `fayda-crypto.service.ts:24` | National IDs revealed after a leak | A1.7 |
| H12 | Profile returns the whole user row (bank account, KYC data, FIN hash) | `auth.service.ts`, `getProfile` | Too much personal data | A1.2 |
| H13 | Public, no login: contract PDF, payment breakdown, clause and price endpoints, payment webhooks (webhooks also do not verify the sender) | `contract.controller.ts`, `escrow-payment.controller.ts`, `ai-intelligence.controller.ts` | Data leak, false payments | A0.6 closes them; B3 rebuilds |
| H14 | Any website may call the API (`origin: '*'`); API documents always public | `main.ts` | Easier attack | A0.5 |
| H15 | No limit on code requests or wrong codes | `auth.controller.ts` | Guessing, SMS cost | A1.3 |
| H16 | Server keeps running when the database is down "so services can mock data" | `prisma.service.ts:26` | Looks alive, is not | A0.6 |
| H17 | Mobile app creates a fake user and token on **any** error; sends field `otp` and no `fin` while the server needs `otpCode` and `fin` | `mobile_app/.../auth_repository.dart:98-128` | Real login can never succeed; the fake one always does | A0.6, A1.9 |
| H18 | Woreda portal accepts any password and adds invented totals | `woreda_portal` | False official figures | A0.6 |
| H19 | Payment adapters return a "success" link when the provider fails | `chapa.adapter.ts:66-123`, `telebirr.adapter.ts:45-132` | False payment state | A0.6 closes; B3 rebuilds |
| H20 | Deed, voice and price services invent answers | `karta-ocr.service.ts:213-228`, `voice-dispute-triage.service.ts`, `market-anomaly.service.ts` | False evidence | A0.6 |
| H21 | TypeScript safety turned off (`strictNullChecks: false`) | `tsconfig.json` | Hidden bugs | A0.3 |
| H22 | No git, tests, migrations, lockfile | whole folder | Nothing can be proven or undone | A0 |

H2 to H6 are new since my first report.

---

## 2. Stage A0: safe base

Each step: red test or failing check first, then the change, then the same check green.

### A0.1 A safe place
- Copy (not move) the project to `C:\Users\dawit\rentalsystem`. OneDrive locks files during installs and uploads secrets. The Desktop copy stays untouched as a reference.
- Copy **without** `.env`, `__pycache__`, build output.
- All secrets that ever sat in `backend/.env` or in code are treated as known. Replace any real one at its provider. Dawit does this; nobody needs to read me the values.
- Before starting: at least 25 GB free on C:. It had 3.5 GB on 30 Nov (planning figure, not measured).

### A0.2 Git and secrets
- `.gitignore` first; replace the passwords in `docker-compose.yml` and the default secrets in code with "must be set" **before** the first commit, so they never enter history.
- Commit 1: the sanitized original as `legacy/`. Nobody edits `legacy/`; it is removed when its last useful part is ported.
- Secret scan on every commit. A planted fake secret must be refused (red/green proof).
- Remote: none until Dawit says where. No push in this stage.

### A0.3 Structure and tools
```
rentalsystem/
  apps/server      NestJS (api and worker start from the same code)
  apps/web         React/Next.js: office, woreda, public
  apps/mobile      Flutter (moved from mobile_app)
  services/deeds   Python deed reader (moved from ocr_service)
  packages/api     generated API description and clients
  db/migrations    Prisma migrations with raw SQL
  docs             decisions, runbooks, threat list
  legacy           sanitized original, read only
```
- Supported current versions of Node, NestJS, Prisma and TypeScript, chosen and written down with the date **at install time** (version lookups failed today: network).
- Exact versions with lockfiles for Node, Flutter and Python. Strict TypeScript. No `any` across module borders.
- One command `npm run check` runs formatting, lint, types, unit, database, security and client tests. It works without a paid CI service.

### A0.4 Real database from the first test
- PostgreSQL in Docker, pinned version. Tests create a fresh database, run all migrations, then run.
- Four database users:

| User | May do | May not do |
|---|---|---|
| `rental_owner` | Run migrations | Never used by the app |
| `rental_auth` | Login tables only | Business tables |
| `rental_app` | Business tables, through row security | Own tables, bypass row security, change or delete audit |
| `rental_worker` | Jobs, each inside one organization's context | Work without a context |

- Empty-to-latest migration and latest-minus-one-to-latest migration are both tested. Destructive changes use expand → migrate → contract.
- Money columns: `numeric(18,2)`; Float is refused by an automatic check on the schema.

### A0.5 Settings fail closed
- Every setting is checked at start. Missing, example or too-short secret → server **refuses to start** and names the setting, not its value.
- Environments: `development`, `test`, `staging`, `production`. Test Fayda, test payment and test SMS adapters cannot start in production or staging-live mode.
- Only listed web addresses may call the API. API documents only in development or for admins. Security headers, body size limits, unknown fields rejected.

### A0.6 No fake success
- Server: health and readiness are separate. No database → not ready, exit after retries.
- Payment, webhook, deed-simulation, voice and price endpoints are **closed** (clear "not available yet" answer, code `FEATURE_NOT_READY`) until B3, C3 or later.
- Mobile and portal: remove every fallback user, contract, payment and number. On failure: what happened, what to do, Retry. Never an invented record.
- Portal totals: real rows only; the old portal is not deployed at all (the web app replaces it in C4).
- Remove "fully compliant" and government-style claims from screens, README and PDFs until verified.
- An automatic check fails the build on words such as mock, simulate, fallback success in non-test code; exceptions are listed with a reason.

### A0.7 Errors and logs
- One error shape: code, message key (translated by the client), request id, field errors. No stack or SQL to users.
- Structured logs with request id. A redaction test proves that FIN, codes, tokens, phone, bank account and passwords do not appear.

### A0.8 Jobs and outbox
- Job and outbox tables in PostgreSQL. A business change and its message are saved in one transaction. Workers claim with `FOR UPDATE SKIP LOCKED`, a lease time and a fencing number; retries with back-off; failed jobs visible.
- Delivery is at-least-once. Every handler is idempotent.

### A0.9 Backup and restore
- Daily encrypted backup to a second place; keys kept separately. Restore script into an **empty** database, then compare row counts, checksums, and that row security and permissions survived.
- Proposed goals to confirm: lose at most 15 minutes (needs continuous log archiving, set up before real customers), back in 4 hours.

### A0.10 Language and dates
- Text keys for English and Amharic from the first screen; missing keys fail the build.
- Ethiopian ↔ Gregorian conversion tested across leap years, ጳጉሜ 5 and 6, and the new-year border. UTC storage, Addis Ababa display.

### A0.11 Decision records
Short files for R-01 to R-04 and each choice that is costly to change.

---

## 3. Stage A1: people, login and permissions

### A1.1 Tables

| Group | Tables | Important columns |
|---|---|---|
| Identity | identity, credential, totp_secret, recovery_code, session, device, login_attempt, otp_challenge | Hashed secrets; encrypted TOTP; session token stored only as a hash |
| Organization | organization, org_member, invitation | `org_id`, status, start/end |
| Permission | permission (fixed list), role, role_permission, member_role, member_scope | Role belongs to one organization |
| Delegation | delegation, delegation_permission, delegation_scope | Granted by, document, start/end, revoked |
| Approval | approval_policy, approval_request, approval_vote | Request payload hash, requester, state |
| Support | support_grant | Reason, organization, expiry, read-only default |
| Woreda | woreda_office, woreda_member | Official list document, two approvers |
| Audit | audit_event | Actor, real actor when acting for another, before/after with redaction |
| Identity proof | fayda_transaction, fayda_verification, consent | Purpose, keyed reference, expiry, single use |

The current `User` splits into **identity** (who logs in), **party** (a person or company in business records, A2) and **member/role** (what they may do). One identity can have many roles.

### A1.2 Row security
- Tables with `org_id`: row security **enabled and forced**; read and write rules both; no default organization.
- Context (`identity_id`, `org_id`, `session_id`, purpose) is set inside each transaction only (`set_config(..., true)`), so a pooled connection cannot carry it to the next request.
- Code receives the database **only** through `withContext(ctx, work)`. Direct use of the Prisma client fails lint.
- Renter access across organizations uses their own lease links, not `org_id`. Woreda access uses submission tables only. Both get their rules when those tables arrive; the **refusal tests start now**.
- Every answer uses an explicit list of fields. Never "return the row".
- Weaker than one database per customer: a wrong policy affects all. Strengths: one migration and one backup. Answer: forced policies, automatic check that every `org_id` table has them, and real-database attack tests. Very large or on-premise customers get their own installation (E6).

### A1.3 Login and sessions
Login and identity proof are **two different things**. People can log in before Fayda is available; legal signing (stage C) needs Fayda.

| Who | Login |
|---|---|
| Office staff, owners, accountants, admins | Password (Argon2id) + authenticator code; passkey as the better option once tested; recovery codes |
| Woreda officers | Same, second factor always required |
| Renters, small landlords, technicians | Phone + SMS code + known device; optional PIN on the device |

- Opaque random session token, stored hashed, cancellable at once. Web: secure, HttpOnly, SameSite cookie with CSRF protection. Mobile: short access token, rotating refresh token in secure storage; **reuse of an old refresh token ends the whole session family**.
- Proposed times: office idle 30 minutes, total 12 hours; mobile 30 days with device check. Role change, password change or removal ends sessions immediately.
- Fresh second-factor check (last 5 minutes) for: role grants, approvals of money, bank account change, exports of personal data, support access.
- Limits per phone, account, device and address, plus a daily SMS spending ceiling. Same answer and similar time whether an account exists or not. Wrong codes: 5 per challenge, 5 minutes, single use, stored hashed.
- SMS can be stolen by SIM swap. So SMS alone never allows a bank change, a role grant or a legal signature.
- Recovery needs a second proof and a waiting time, and tells the old contact.
- First platform admin: one command on the server, works once, forces second factor. No web sign-up can create an admin.

### A1.4 Roles and permissions
Fixed permission list in code (`lease.read`, `invoice.issue`...). Roles are sets of permissions per organization, plus a **scope**: whole organization, portfolio, building, or assigned only.

| Starting role | Read | Change | Approve |
|---|---|---|---|
| Owner | All in organization | Settings, members | All policies |
| Property manager | Scoped buildings | Units, leases, requests | Small repairs |
| Leasing | Scoped units, leads | Leads, draft leases | — |
| Accountant | Money, leases (read) | Bills, payments | — |
| Finance approver | Money | — | Refunds, write-offs, bank changes |
| Technician | Assigned jobs | Those jobs | — |
| Auditor | All, read only | — | — |
| Platform admin | Organization list, status | Open or suspend organization | Never client money |

Rules, enforced on the server and where possible in the database:
1. Nobody changes their own role or scope.
2. Nobody grants a permission or scope they do not hold themself.
3. The last active owner cannot be removed or lose the second factor.
4. Deny is the default; a route without a declared permission fails the build.
5. A hidden button is never the protection.

### A1.5 Two-person approval
- Request stores the exact action and its hash. The approver sees exactly that. Any change cancels it.
- Requester ≠ approver, as a database rule, also across two accounts of the **same identity**.
- Expires; executes once; execution rechecks the current permissions and the current record version.
- A company with one person cannot do two-person actions alone. Choice for Dawit (R-13): name an outside approver, or a waiting time with a warning to the owner's second contact.

### A1.6 Delegation and support
- Agent acts for the owner with listed powers, buildings and dates. Cannot delegate further. Screens and audit show "X on behalf of Y". Expiry works at the moment of each request, not by a nightly job.
- Support: the organization grants it, for a reason, read only, at most 4 hours, banner visible, ended any time. Emergency access: two platform admins, always reported to the owner afterwards.

### A1.7 Fayda behind an adapter
- One interface, two adapters: **Test** (development and test only) and **Live** (off until an agreement exists).
- A transaction is stored in the database, bound to identity + purpose + FIN reference + expiry + device, single use. Verifying with a different FIN, purpose or identity fails (fixes H2).
- Live: no key, no mTLS, wrong certificate, or failed signature → refuse. Signature is checked on the **exact bytes received**, not on rebuilt JSON. Returned identity must match the one requested.
- FIN is never stored in plain text. Keyed HMAC with a key outside the database and a key version. If Fayda gives a partner-specific token, store that instead of anything built from the FIN (NOT CHECKED).
- Test identities are many, different and clearly marked; no test identity can exist in production.
- Raw FIN, codes and KYC stay out of logs, tokens and mobile storage.

### A1.8 Woreda accounts
- Created only by two platform admins from an official list, with the document reference. Nobody registers themself. Woreda is a fixed office id, not typed text (today it compares text).
- In A1 they can log in and see nothing. Their work arrives in C4.

### A1.9 Screens in A1

| Door | Screens |
|---|---|
| Office web | Sign in, second factor, recovery, accept invitation, choose organization, members, member page (roles and scope), roles, delegations, approvals, support access, sessions and devices, audit search and export, security settings |
| Platform admin | Organizations, open organization, woreda offices and members, system status |
| Mobile | Phone, code, choose role/organization, home (empty, honest), devices, log out everywhere |
| Woreda | Sign in, second factor, empty home |

Both languages; loading, empty, error, no-permission and session-ended states. Mobile and web clients are **generated from the server's API description**, so wrong paths and field names (H17) fail the build.

---

## 4. Tests

Written first. `R` = first shown failing on the old code where it compiles, otherwise on a deliberately broken version. `PG` = real PostgreSQL. `UI` = clicked.

### A0
| ID | Test | Type |
|---|---|---|
| A0-01 | Clean clone → one command → all green | check |
| A0-02 | Planted secret refused at commit | R |
| A0-03 | Start refused for each missing, example or short secret | R (H6, H7) |
| A0-04 | Test adapters refuse production | R (H3) |
| A0-05 | Database down → not ready, no invented data | R, PG (H16) |
| A0-06 | Provider down → failure shown, no "success" link | R (H19) |
| A0-07 | Mobile: server 500, timeout, bad JSON, missing token → error, nobody logged in | R, UI (H17) |
| A0-08 | Closed endpoints answer "not ready" and write nothing | R (H13, H20) |
| A0-09 | All routes list: each has permission or a reviewed public reason | R |
| A0-10 | Logs contain no secret or personal sample value | R |
| A0-11 | Migrations: empty→latest and previous→latest | PG |
| A0-12 | Float money column refused | R, PG |
| A0-13 | Killed worker mid-job: handled again, effect once | PG |
| A0-14 | Two workers, one job: one owner; stale worker rejected by fencing | PG |
| A0-15 | Business change rolled back → no message sent | PG |
| A0-16 | Backup restored into empty database; counts, checksums, policies equal | PG |
| A0-17 | Ethiopian calendar border dates against an independent source | unit |
| A0-18 | Missing Amharic or English text fails | check |

### A1
| ID | Test | Type |
|---|---|---|
| A1-01 | Send role `PLATFORM_ADMIN` at sign-up → ignored or refused | R (H1) |
| A1-02 | Existing user asks for woreda role → refused | R (H1) |
| A1-03 | Code requested for FIN A, verified with FIN B → refused | R (H2) |
| A1-04 | Missing key, changed payload, changed signature → refused | R (H4) |
| A1-05 | Missing mTLS → Live adapter refuses to start | R (H5) |
| A1-06 | Same code used twice, also by two simultaneous requests → one success | PG |
| A1-07 | Sixth wrong code refused; new challenge does not reset account limit | PG (H15) |
| A1-08 | Known and unknown phone give same answer | unit |
| A1-09 | Removed member's next request fails | PG (H10) |
| A1-10 | Old refresh token reused → family ended; two simultaneous refreshes handled by a written rule | PG |
| A1-11 | Organization A reads, lists, searches, updates, inserts, exports B → refused, for every table | PG |
| A1-12 | Same as A1-11 with the app filter deliberately removed → still refused by the database | PG |
| A1-13 | Pooled connection reused after commit, rollback, error → no old context | PG |
| A1-14 | No context → zero rows and no write | PG |
| A1-15 | App user cannot disable policies, become owner, or change/delete audit | PG |
| A1-16 | Every `org_id` table has forced read and write policies (catalog check) | PG |
| A1-17 | Manager of building 1 cannot open building 2 by id | PG |
| A1-18 | Grant to self; grant above own; remove last owner, also two at once → refused | PG |
| A1-19 | Approver = requester, or second account of same identity → refused | PG |
| A1-20 | Two approvers at once → executes once | PG |
| A1-21 | Payload or record changed after request → approval void | PG |
| A1-22 | Delegation expired between page load and submit → refused | PG |
| A1-23 | Support grant expired, wrong organization, or write → refused | PG |
| A1-24 | Woreda account cannot read any organization table | PG |
| A1-25 | Profile and token contain only listed fields | R (H12) |
| A1-26 | CSRF, cross-site request, fixed session, stolen cookie after logout → refused | security |
| A1-27 | First-admin command works once, also when run twice together | PG |
| A1-28 | Permission table: each role × each route → expected 200 or 403 | generated |
| A1-29 | Invite → accept → second factor → scoped home, as each role, both languages | UI |
| A1-30 | Remove staff on one screen; other browser is out on next click | UI |
| A1-31 | Audit shows actor and "on behalf of"; redacted; export logged | PG, UI |
| A1-32 | Generated client and server disagree → build fails | R (H17) |

A1-11 uses permission sample tables now and runs automatically for each later table. A skipped test counts as not passed.

---

## 5. Order and reviews

| Step | Content | Size | Needs before | Review |
|---|---|---|---|---|
| 1 | A0.1–A0.2 place, git, secrets | S | Disk space, R-10 | 1 |
| 2 | A0.3–A0.4 tools, real database | M | 1 | 1 |
| 3 | Prove H1–H6 on `legacy/` where it compiles | S | 2 | — |
| 4 | A0.5–A0.7 fail closed, no fakes, errors | M | 2 | 1 + security |
| 5 | A0.8–A0.11 jobs, backup, language, records | M | 4 | 1 + data |
| 6 | A1.1–A1.2 tables and row security | L | 5 | 1 + data |
| 7 | A1.3 login and sessions | L | 6 | 1 + security |
| 8 | A1.4–A1.6 roles, approvals, delegation | L | 7 | 1 + security |
| 9 | A1.7–A1.8 Fayda adapter, woreda accounts | M | 7 | 1 + security |
| 10 | A1.9 screens, per-role clicking | L | 8, 9 | 1 |
| 11 | Full run on final code, outside reading of the threat list | M | 10 | Second reviewer tries to prove the first wrong |

Each step is its own branch with local commits. **No push, merge, deploy or use of real personal data without Dawit's yes.** Two people can work in parallel after step 5 (server and web).

If step 3 cannot compile the old code, the holes stay labelled READ and the tests are proven on broken versions of the new code instead. They will not be reported as TESTED on the old code.

## 6. Finished means
- Every test in section 4 green on the same final commit, none skipped, numbers listed.
- H1–H12 and H14–H18, H21, H22 fixed with red and green output. H13, H19 and H20 **closed, not rebuilt**; their rebuild is B3 and C3, voice and price later.
- Restore shown. Every role clicked in both languages.
- Two reviews with no open serious finding.
- A report of what was not checked.

## 7. Not in A0 and A1
Properties, leases, bills, payments, signing, registration, AI, live Fayda, live SMS, hosting, app store, and data migration. An A1 system has no customer value alone; A2 and A3 follow directly.

## 8. Decisions needed

| ID | Question | Recommendation | If not decided |
|---|---|---|---|
| R-10 | Work in `C:\Users\dawit\rentalsystem`, keep the Desktop copy untouched | Yes | Work cannot start safely |
| R-11 | Login: staff password + authenticator; renters phone + SMS | Yes | Blocks step 7 |
| R-12 | Open the new project with `legacy/` and port, not patch the old server | Yes: 4,884 lines, no tests | Blocks step 2 |
| R-13 | One-person companies: outside approver or waiting time | Waiting time 24 h + warning to second contact, for allowed actions; money limits later | Blocks part of step 8 |
| R-14 | Recovery goals 15 minutes / 4 hours | Yes | Can wait until before real customers |
| R-15 | Where git lives (GitLab?) | Private GitLab | Local only |
| R-16 | SMS provider and monthly ceiling | Ask prices first | Test SMS only |
| R-17 | Who approves Fayda access | Start asking now; it can be slow | Stage C waits |

(R-05 to R-09 in the master plan are still open. They do not block A0 or A1, except that R-05, who owns the product, should be answered before others contribute code.)

## 9. Not checked
- Old server was not compiled or run; all holes are READ, not attacked.
- Current package versions and their known vulnerabilities (lookups failed today).
- Docker was not running; row security design is not yet proven here.
- Fayda API contract, partner token, mTLS details; SMS provider rules.
- Personal-data law text, hosting place, time limits for keeping data.
- `.env` values were deliberately not opened.
- No second reviewer has read this plan. Team size and weeks unknown.
