# Ethiopian Digital Rental Contract & Escrow Platform
### Compliant with Rent Control Proclamation No. 1320/2024

A modern, full-stack digital trust ecosystem for real estate rental agreements in Ethiopia. The platform digitizes tenancy contracts, verifies citizen identities using the **National Fayda ID (eKYC & OTP)**, provides a secure **rent escrow payment pipeline (Chapa / Telebirr)**, generates bilingual tamper-proof legal lease agreements with cryptographic audit trails, and equips **Woreda (District) Municipal Offices** with a jurisdictional portal to enforce statutory registration within 30 days.

---

## 🏛 Legal Compliance: Proclamation No. 1320/2024 & No. 1321/2024
This platform is engineered to implement and enforce the legal provisions of Ethiopian federal proclamations:
1. **Mandatory 30-Day Registration (Proc. No. 1320/2024):** Contracts must be registered with the local Woreda municipal administration within 30 days of execution. The system tracks this statutory window with automated SMS notifications and government dashboard escalation.
2. **Rent Freeze & Cap Enforcement:** Automated validations prevent illegal rent hikes and restrict contract modifications once finalized.
3. **Cryptographic Integrity:** Every signed contract includes SHA-256 document hashing and Fayda transaction session IDs to prove terms have not been altered.
4. **Data Sovereignty (Proc. No. 1321/2024):** Citizen biometric, National ID, and Title Deed data are processed within Ethiopian jurisdiction without unauthorized cross-border data transfer.
5. **AI Strategic Automation:** Complete AI architecture detailed in [AI_FEATURES_PLAN.md](file:///c:/Users/dawit/OneDrive/Desktop/rentalsystem/AI_FEATURES_PLAN.md) covering Amharic Title Deed OCR, Proclamation clause scanning, predictive anti-side-deal anomaly detection, and voice grievance triage.

---

## 🏗 Architecture & Workspace Layout

```
rentalsystem/
├── backend/                  # NestJS + TypeScript + Prisma + PostgreSQL
│   ├── prisma/               # Schema definitions and database migrations
│   ├── src/
│   │   ├── common/           # RBAC guards, Woreda jurisdiction filters, constants
│   │   ├── modules/
│   │   │   ├── auth/         # Fayda FIN hash onboarding & JWT auth
│   │   │   ├── fayda/        # Fayda eKYC and OTP integration (mock & mTLS)
│   │   │   ├── contract/     # State machine, pessimistic row locks, signing
│   │   │   ├── escrow/       # Chapa & Telebirr payment escrow, fee split
│   │   │   ├── pdf/          # pdf-lib bilingual lease generation & QR codes
│   │   │   └── woreda/       # Municipal clerk registration & compliance stats
│   │   ├── app.module.ts
│   │   └── main.ts
│   └── docker-compose.yml    # PostgreSQL 16 + Redis 7
│
├── mobile_app/               # Flutter Mobile (Android & iOS for Landlords & Renters)
│   ├── lib/
│   │   ├── core/             # API client, secure storage, theme, routes
│   │   ├── features/
│   │   │   ├── auth/         # 12-digit Fayda FIN input & OTP verification
│   │   │   ├── contracts/    # Contract lifecycle, state stepper, OTP signing
│   │   │   └── escrow/       # Checkout sheet (Telebirr/Chapa) & handover checklist
│   │   └── main.dart
│   └── pubspec.yaml
│
└── woreda_portal/            # Flutter Web (Municipal Government Portal)
    ├── lib/
    │   ├── core/             # Web API client, government theme, router
    │   ├── features/
    │   │   ├── auth/         # Woreda clerk badge login
    │   │   ├── dashboard/    # Jurisdiction statistics & compliance alerts
    │   │   ├── registry/     # Sub-city/Woreda filtered contract table & seal
    │   │   └── compliance/   # Proclamation 1320/2024 30-day countdown tracker
    │   └── main.dart
    └── pubspec.yaml
```

---

## 🚀 Quick Start Guide

### 1. Backend (NestJS + Prisma + Docker)
```bash
# Navigate to backend
cd backend

# Copy environment variables
cp .env.example .env

# Spin up PostgreSQL and Redis
docker-compose up -d

# Install dependencies & run Prisma migrations
npm install
npx prisma migrate dev --name init

# Start development server
npm run start:dev
```
The backend API will be available at `http://localhost:3000/api`.

### 2. Mobile App (Flutter Mobile)
```bash
cd mobile_app
flutter pub get
flutter run
```

### 3. Woreda Government Portal (Flutter Web)
```bash
cd woreda_portal
flutter pub get
flutter run -d chrome
```

---

## 🔒 Security & Privacy Architecture
- **Zero Plain-Text FIN:** The 12-digit Fayda Identification Number is hashed using SHA-256 with an environment secret pepper before persistence.
- **Audit Trails:** All digital signatures record the Fayda session ID, client IP, timestamp, and device user-agent.
- **Role-Based Jurisdictional Isolation:** Woreda officials can only query contracts for properties located within their assigned Sub-City and Woreda.
