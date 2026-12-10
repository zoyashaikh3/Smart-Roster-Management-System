# DataStraw – Smart Roster Management System

**Live Deployed Application:** **[https://smart-roster-management-system-bice.vercel.app](https://smart-roster-management-system-bice.vercel.app)**  
**Backend API & Socket.IO Endpoint:** `https://smart-roster-management-system-w6kc.onrender.com`  
**Demo Login:** `admin@datastraw.com` / `Admin@123` *(or create a new account via the **Sign Up** tab powered by Neon Managed Better Auth)*

> **Repository Description:** Full-stack, real-time workforce scheduling and roster management system built with React, Tailwind CSS, Python Flask, Flask-SocketIO, and PostgreSQL for multi-brand D2C customer experience operations.

---

## 1. Project Overview

The **Smart Roster Management System** automates monthly workforce scheduling, constraint validation, coverage tracking, backup recommendations, and change-impact analysis for D2C customer experience operations.

Instead of treating scheduling like a static calendar, the system models real operational rules:
- Multiple **Pods** with active **Pod Leads**.
- **10+ D2C Brands** mixing single-resource brands (80%) and multi-resource / shared-process brands (20%).
- Centralized reusable **Processes** (`Customer Support`, `Abandoned Cart Conversion`, `Retention`, `NDR Management`, `VIP Concierge`).
- **Brand-Process Operating Calendars** (7-day ops vs. Mon–Sat ops, public holiday rules, weekday-specific minimum coverage).
- **Employee Availability** (individual weekly offs, approved/pending leaves, comp-offs, public holidays, date overrides, joining/exit dates, and workload caps).

---

## 2. Tech Stack

- **Frontend:** React 18, Vite, Tailwind CSS, React Router, Axios, Lucide React, Socket.IO Client
- **Backend:** Python 3.10, Flask, Flask-SQLAlchemy, Flask-Migrate (Alembic), Flask-SocketIO, Flask-CORS, PyJWT, Werkzeug, Gunicorn + Gevent
- **Database:** PostgreSQL (`psycopg2-binary`, 19 normalized relational tables)
- **Testing:** Pytest against a dedicated PostgreSQL test database (`smart_roster_test_db`)
- **Deployed Live:** Vercel (Frontend), Render (Backend), Neon PostgreSQL & Neon Managed Better Auth

---

## 3. System Architecture & Real-Time Sync

```
React SPA (Vite + Tailwind + Socket.IO Client)
   │  REST API (Axios + JWT Auth)        ▲ WebSockets / Polling (Live Sync)
   ▼                                     │
Flask API + Flask-SocketIO (Blueprints + Scheduling Services)
   │  SQLAlchemy ORM + ACID Transactions + Alembic Migrations
   ▼
PostgreSQL (smart_roster_db — Single Source of Truth)
```

- **PostgreSQL is the single source of truth.** `localStorage` is only used to hold the JWT login token.
- Every state-changing request runs inside a database transaction (`db.session.commit()`).
- **Post-commit broadcasting:** Socket.IO events (`employee_created`, `leave_approved`, `roster_generated`, `roster_updated`, `roster_validated`, `conflict_created`, `roster_published`, etc.) are emitted **only after** PostgreSQL commits succeed, keeping multiple open browser tabs/sessions synchronized automatically.

---

## 4. Core Modules & Features

1. **Operations Dashboard:** Real-time PostgreSQL KPIs (active/inactive employees, brands, pods, processes, allocations, working shifts, weekly offs, leaves, holidays, coverage gaps, conflicts), pod distribution, brand allocation, process staffing, alerts, and change history.
2. **Organization & Resource Allocation:** Full CRUD and soft-deactivation for Employees, Pods (enforcing single active pod leadership), Brands, reusable Processes, and Employee-to-Brand-Process allocations with overlapping workload capacity validation.
3. **Client-Specific Working Rules & Availability:** Per brand-process Mon–Sun checkboxes, public-holiday operating toggle, default minimum coverage, per-weekday overrides, plus Weekly Offs, Leaves (`Pending` / `Approved` / `Rejected`), Comp-Offs, Public Holidays, and Date Overrides.
4. **Monthly Roster Generation & 5 Views:** Deterministic constraint-aware scheduling across **Company-Wide**, **Pod-Wise**, **Brand-Wise**, **Process-Wise**, and **Employee-Wise** views, plus real **CSV Export**.
5. **Manual Editing, Validation & Publishing:** Workflow `Generate → Draft → Validate → Validated → Publish`. Unresolved **hard conflicts block publication**; editing a `Published` roster creates a controlled `Draft` revision while preserving published history.
6. **Change Impact & Backup Recommendations:** Simulates or records sudden employee unavailability, checks whether remaining team members can still cover the requirement, recommends qualified backups with capacity/availability reasons, flags unresolvable gaps, and revalidates only affected dates.

---

## 5. Database Schema (19 PostgreSQL Tables)

| Group | Tables |
| :--- | :--- |
| **Auth & Org** | `users`, `pods`, `employees`, `brands`, `processes`, `brand_processes` |
| **Allocations & Rules** | `employee_assignments`, `operating_rules`, `coverage_requirements` |
| **Availability** | `employee_weekly_offs`, `public_holidays`, `employee_leaves`, `employee_comp_offs`, `employee_availability` |
| **Scheduling & Audit** | `rosters`, `roster_entries`, `roster_entry_assignments`, `roster_conflicts`, `roster_change_history` |

A complete PostgreSQL dump with schema and realistic seed data (34 employees, 3 pods, 10 brands, 5 processes, 52 assignments, 33 working rules, and an initial monthly roster) is included in [`database/smart_roster_db.sql`](database/smart_roster_db.sql).

---

## 6. Scheduling Algorithm & Constraints

Implemented as modular Python services under `backend/app/services/` (`date_generator.py`, `operating_calendar.py`, `availability_checker.py`, `eligibility_checker.py`, `workload_checker.py`, `coverage_checker.py`, `conflict_detector.py`, `roster_validator.py`, `roster_generator.py`, `backup_recommender.py`, `change_impact.py`):

1. **Calendar & Availability:** Generates all dates for the month (including 28/29-day leap-year February) and filters employees by tenure dates, approved leaves, approved comp-offs, date overrides, weekly offs, and public holidays.
2. **Constraint-First Greedy Allocation:** Sorts each day's operating `(brand_process, min_coverage)` pairs by **fewest available eligible candidates first**.
   - **Pass 1:** Fills mandatory `min_coverage`, ranking candidates by primary assignment, fewer weekend/holiday shifts (soft fairness), fewer total working days, and lower daily load.
   - **Pass 2:** Completes remaining active primary assignments within each employee's workload ceiling and process compatibility rules.
3. **Validation:**
   - **Hard Constraints (Block Publishing):** Missing/insufficient staffing, scheduled on approved leave/comp-off/weekly off/inactive tenure, unallocated/expired assignment, workload capacity exceeded, incompatible process overlap, non-operating day scheduling.
   - **Soft Constraints (Visible Warnings):** Unfair Sunday/holiday shift distribution, multi-brand gap alerts, unassigned primary capacity.

---

## 7. API Endpoints Summary

All routes (except `/api/health` and `/api/auth/login`) require `Authorization: Bearer <JWT>`.
- **Auth:** `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/change-password`
- **Dashboard:** `GET /api/dashboard/summary`
- **Organization:** `GET/POST/PUT /api/employees`, `POST /api/employees/:id/deactivate`, `GET/POST/PUT /api/pods`, `GET/POST/PUT /api/brands`, `GET/POST/PUT /api/processes`, `GET/POST/PUT /api/brand-processes`
- **Rules & Availability:** `GET/POST/PUT /api/assignments`, `GET/POST/PUT /api/working-rules`, `GET/POST/PUT /api/weekly-offs`, `GET/POST/PUT /api/leaves`, `GET/POST/PUT /api/comp-offs`, `GET/POST/PUT/DELETE /api/public-holidays`, `GET/POST/DELETE /api/availability`
- **Rosters & Validation:** `POST /api/rosters/generate`, `GET /api/rosters`, `GET /api/rosters/:id`, `POST /api/rosters/:id/validate`, `PUT /api/rosters/:id/entries/:entry_id`, `POST /api/rosters/:id/publish`, `GET /api/rosters/:id/conflicts`, `POST /api/rosters/:id/change-impact`, `POST /api/rosters/:id/apply-replacement`, `GET /api/rosters/:id/backup-recommendations`, `GET /api/export/roster/:id/csv`

---

## 8. Tell Us How You Think

### 1. How did you model employees, brands, processes, pods, and their relationships?
I normalized the schema around real operational boundaries instead of flat text fields. `pods` group `employees` (1:N) and point to one active `lead_employee_id`. `processes` are centralized once and linked to `brands` via a `brand_processes` join table (M:N) so processes are never duplicated per brand. `employee_assignments` then connects an `employee` to a `brand_process` with effective dates, workload percentages, and a primary/backup flag. For schedules, `roster_entries` stores strictly **one row per `(roster_id, employee_id, roster_date)`**, while child `roster_entry_assignments` rows hold the compatible processes performed on that shift. That prevents one employee handling three processes from ever being counted as three separate people.

### 2. How does your system generate a roster and determine whether it satisfies the required constraints?
`roster_generator.py` loads active employees, operating rules, holidays, weekly offs, approved leaves/comp-offs, and resource allocations, then walks through every date of the target month. On each day, it sorts operating `brand_processes` by **fewest eligible available employees first** (most constrained first), allocates staff to meet `min_coverage` in Pass 1 while balancing working days and weekend shifts, and completes remaining primary assignments in Pass 2 without exceeding `default_max_workload` or overlapping incompatible process groups. Afterward, `validate_roster()` runs `conflict_detector.py` across all entries and coverage targets to generate `RosterConflict` records and determine whether the roster can move from `Draft` to `Validated`.

### 3. How did you handle the difference between single-resource brands and brands with multiple employees?
Both use the exact same relational model (`brand_processes` + `employee_assignments`). For a single-resource brand, one employee holds multiple `employee_assignments` (e.g., CS 35%, ACC 25%, Retention 20%, VIP 20% = 100%) and all of them attach to that employee's single daily `RosterEntry`. For multi-resource or shared-process brands (like VerveWear or GlamCraft), multiple employees hold assignments to distinct or shared `brand_processes`, and `coverage_checker.py` counts unique `employee_id`s per `(date, brand_process_id)` against the rule's `min_coverage` (including weekday overrides like Monday min 3).

### 4. What happens when an employee manages all processes for a brand but is unavailable on a required working day?
Through the **Change Impact** workflow (`POST /api/rosters/:id/change-impact`), if the roster is already `Published`, the backend first clones it into a new `Draft` revision so the published record stays intact. It records the leave/comp-off/unavailability in PostgreSQL, clears only that employee's assignments on the affected dates (leaving all other employees and dates untouched), and inspects every impacted brand-process. For processes where qualified backup staff with free workload capacity exist (e.g., Customer Support), `backup_recommender.py` ranks eligible candidates for one-click approval; for specialized processes with no qualified backup (e.g., `VIP Concierge`), it flags `UNRESOLVED_COVERAGE_GAP` and blocks publication until resolved.

### 5. How does your system handle conflicting requirements or insufficient staffing?
The system never hides gaps or silently drops requirements. Every violation is written to `roster_conflicts` with severity, date, required vs. actual vs. missing coverage, and a clear explanation. Hard violations (insufficient staffing, leave/comp-off/weekly-off breaches, inactive staff, workload > max, incompatible overlap, non-operating day scheduling) return HTTP 422 and **block publishing**. Soft issues (such as uneven Sunday/holiday load) appear as warnings that managers can review and acknowledge.

### 6. Which parts of the process did you automate, and which did you leave under human control? Why?
- **Automated:** Monthly calendar expansion, constraint-first schedule generation, daily coverage math, 14-point conflict detection, publish-gate validation, change-impact scanning, backup eligibility/capacity filtering, revision cloning, and Socket.IO broadcasting. These are deterministic, error-prone to do manually, and benefit from fast database-backed checks.
- **Human Control:** Approving/rejecting leave and comp-off requests, defining working rules and workload splits, manual roster edits, choosing which backup employee to assign during a gap, acknowledging soft warnings, and final publishing. Staffing decisions carry business and employee-fairness context that an Operations Manager should explicitly approve.

### 7. If the company doubled its team and brand count, what would you change about your solution?
1. Switch per-entry inserts during roster generation to SQLAlchemy bulk inserts (`bulk_save_objects` / `insert().values()`) to reduce round-trips.
2. Move company-wide roster generation and bulk validation to an async job queue (Celery or RQ backed by Redis) and push completion progress via Socket.IO.
3. Configure Flask-SocketIO with a Redis message queue (`message_queue=REDIS_URL`) so multiple Gunicorn workers can broadcast events across instances.
4. Add server-side pagination and virtualized scrolling on the Company-Wide calendar grid.

### 8. If you had one additional week to work on this, what would you improve first?
1. **Multi-shift scheduling:** Expand `shift_name` into a full `shifts` table (Morning, Evening, Night) with minimum rest-gap constraints between consecutive days.
2. **Constraint solver option:** Add an OR-Tools CP-SAT solver alongside the greedy engine for globally optimal weekly-off fairness on tightly constrained months.
3. **Browser E2E tests:** Add Playwright tests covering multi-tab real-time Socket.IO sync and interactive calendar editing.
4. **Employee self-service:** Add an employee role login to submit leave/comp-off requests and view personal schedules.

---

## 9. Local Setup, Database & Running the App

### Prerequisites
- Python 3.10+, Node.js 18+, PostgreSQL (running locally with database `smart_roster_db`)

### Option A: Setup via Migrations & Seed Script (Recommended)
```bash
# 1. Backend setup
cd backend
python -m venv .venv
.venv\Scripts\activate          # Windows (or: source .venv/bin/activate)
pip install -r requirements.txt
copy .env.example .env          # Update DATABASE_URL, SECRET_KEY, JWT_SECRET_KEY

# 2. Apply schema migrations and seed sample data
set FLASK_APP=run.py
flask db upgrade
python seed/sample_data.py

# 3. Start Flask + Socket.IO server
python run.py
```

```bash
# 4. Frontend setup (new terminal)
cd frontend
npm install
copy .env.example .env
npm run dev
```

### Option B: Restore Directly from SQL Dump
You can also restore [`database/smart_roster_db.sql`](database/smart_roster_db.sql) directly into `smart_roster_db` using pgAdmin 4 (**Restore / Query Tool**) or `psql`:
```bash
psql -U postgres -d smart_roster_db -f database/smart_roster_db.sql
```

Open `http://localhost:5173` and log in with the seeded Operations Manager account:
- **Email:** `admin@datastraw.com`
- **Password:** `Admin@123`

---

## 10. Running Automated Tests

```bash
cd backend
.venv\Scripts\pytest.exe -v
```
Tests run against a dedicated PostgreSQL test database (`smart_roster_test_db`) and verify CRUD, workload rules, leap-year February, leaves/comp-offs/holidays, incompatible overlaps, publish blocking, published revisioning, change-impact, CSV export, and real-time Socket.IO broadcasts.

---

## 11. Deployment

The application uses a three-tier cloud deployment connected automatically through GitHub (`main` branch):

| Component | Hosting Platform | Root / Branch | Live Status |
| :--- | :--- | :--- | :--- |
| **Frontend (React + Vite)** | Vercel | `frontend/` (`main` auto-deploy) | Live (`HTTP 200`) |
| **Backend (Flask + Socket.IO)** | Render | `backend/` (`GeventWebSocketWorker`) | Live (`/api/health` → `200`, `database: true`) |
| **Database (19 Tables + Seed)** | Neon PostgreSQL | `raspy-wave-91559000` (`production`) | Migrated & Seeded (`34` employees, `10` brands) |
| **Authentication** | Neon Managed Better Auth + JWT | Trusted origins: Vercel + `localhost:5173` | Live & Verified |

### Step-by-Step Deployment Architecture & Process

1. **Managed PostgreSQL & Neon Auth (`Neon`)**
   - Linked Neon project `raspy-wave-91559000` (`production` branch) using `neon init` and provisioned Managed Better Auth (`better_auth`) via `neon deploy`.
   - Applied all Alembic schema migrations (`flask db upgrade`) directly against Neon's unpooled Postgres URL and ran the idempotent seed script (`python seed/sample_data.py`).
   - Added `https://smart-roster-management-system-bice.vercel.app` to Neon Auth's trusted domains (`neon neon-auth domain add`) so browser sign-up and sign-in requests pass origin checks.

2. **Flask + Socket.IO Backend (`Render`)**
   - Connected the GitHub repository to a Render Python Web Service with Root Directory `backend`.
   - **Build Command:** `pip install -r requirements.txt`
   - **Start Command:** `flask db upgrade && python seed/sample_data.py && gunicorn -k geventwebsocket.gunicorn.workers.GeventWebSocketWorker -w 1 --bind 0.0.0.0:$PORT run:app`
   - Using `GeventWebSocketWorker` with `SOCKETIO_ASYNC_MODE=gevent` enables full WebSocket and polling real-time sync in production.
   - Configured `DATABASE_URL` (Neon pooled URL), `NEON_AUTH_BASE_URL`, `NEON_AUTH_JWKS_URL`, `SECRET_KEY`, `JWT_SECRET_KEY`, `FRONTEND_URL`, and `CORS_ORIGINS` (`https://smart-roster-management-system-bice.vercel.app`).

3. **React + Vite Frontend (`Vercel`)**
   - Connected the GitHub repository to Vercel with Root Directory `frontend` and `frontend/vercel.json` for React Router SPA fallback rewrites.
   - Configured build-time environment variables `VITE_API_BASE_URL`, `VITE_SOCKET_URL`, and `VITE_NEON_AUTH_URL` pointing to the live Render and Neon Auth endpoints.
   - Every push to GitHub `main` triggers automatic rebuilds on both Vercel and Render.

> *Note:* Render's free tier spins down after 15 minutes of inactivity, so the first request after an idle period may take ~30 seconds to wake up.
