# Ethiopian Digital Rental Contract & Escrow Platform - Mobile Client
### Compliant with Rent Control & Registration Proclamation No. 1320/2024

Modern Flutter mobile application engineered for Ethiopian Landlords and Tenants to execute legally binding lease contracts, verify identity using the **National Fayda ID (eKYC / OTP)**, lock initial funds in a regulated **escrow pipeline (Telebirr & Chapa)**, and maintain compliance with municipal registration mandates.

---

## 🏛 Statutory Features (Proclamation No. 1320/2024)

1. **National Fayda eKYC Authentication:**
   - 12-digit formatted National ID entry (`XXXX-XXXX-XXXX`).
   - 6-digit SMS OTP verification via the National ID Program (NIDP).
   - Signer FINs are hashed using SHA-256 with environment salt prior to ledger recording. Zero plain-text FIN storage.

2. **Mandatory 30-Day Registration Stepper & Countdown:**
   - Visual status lifecycle stepper:
     `DRAFT` ➔ `AWAITING_SIGNATURES` ➔ `ESCROW_FUNDED` ➔ `SIGNED_AND_REGISTERED` (➔ `ACTIVE`).
   - Article 4 & 6 compliance indicator: 30-day statutory countdown timer tracking days remaining until municipal Woreda registration deadline.

3. **Security Deposit Rent Freeze & Statutory Cap:**
   - Automated checks strictly enforcing Article 8: security deposits are capped at a statutory maximum of two (2) months rent.
   - Regulated platform escrow operational fee (2.5%).

4. **Cryptographic Fayda Signatures & Bilingual PDF Audit Trail:**
   - In-app digital signing modal validating 6-digit Fayda authorization tokens.
   - Bilingual lease summary (English and Amharic / በአማርኛ እና በእንግሊዝኛ).
   - Generates document SHA-256 cryptographic hashes and dynamic QR codes for Woreda municipal officer scan-verification.

5. **Regulated Escrow Pipeline (Telebirr & Chapa):**
   - Seamless checkout sheet supporting **Telebirr** (Ethio Telecom mobile wallet) and **Chapa Gateway** (CBE Birr, Awash, cards).
   - Sovereign escrow holding: initial rent and deposit are locked until physical premises handover.

6. **Physical Handover Inspection & Sign-off:**
   - Handover checklist verifying physical key counts, baseline utility meters (Electricity kWh & Water m³), and structural walkthrough.
   - Mutual declaration triggering instant escrow disbursement to Landlord.

---

## 📁 Architecture Directory Structure

```
mobile_app/
├── lib/
│   ├── app.dart                                # MultiBlocProvider & MaterialApp.router
│   ├── main.dart                               # App entry point & dependency injection
│   ├── core/
│   │   ├── constants/
│   │   │   └── proclamation_constants.dart     # Proclamation No. 1320/2024 legal rules
│   │   ├── error/
│   │   │   └── failures.dart                   # Typed Failure hierarchy
│   │   ├── network/
│   │   │   ├── api_client.dart                 # Dio client with Bearer interceptors & error mapping
│   │   │   └── api_endpoints.dart              # NestJS backend route definitions
│   │   ├── routes/
│   │   │   └── app_router.dart                 # GoRouter declarations & deep links
│   │   ├── security/
│   │   │   └── secure_storage.dart             # FlutterSecureStorage token & FIN hash persistence
│   │   └── theme/
│   │       ├── app_colors.dart                 # Ethiopian sovereign palette (Emerald, Gold, Navy)
│   │       └── app_theme.dart                  # Material 3 typography with Ethiopic font support
│   └── features/
│       ├── auth/
│       │   ├── bloc/                           # AuthBloc, AuthEvent, AuthState
│       │   ├── data/                           # UserModel, AuthRepository
│       │   └── presentation/
│       │       ├── screens/
│       │       │   ├── fayda_fin_input_screen.dart
│       │       │   └── fayda_otp_screen.dart
│       │       └── widgets/
│       │           └── fayda_id_card_preview.dart
│       ├── contracts/
│       │   ├── bloc/                           # ContractBloc, ContractEvent, ContractState
│       │   ├── data/                           # ContractModel, ContractRepository
│       │   └── presentation/
│       │       ├── screens/
│       │       │   ├── contract_detail_screen.dart
│       │       │   ├── contract_list_screen.dart
│       │       │   └── pdf_audit_viewer_screen.dart
│       │       └── widgets/
│       │           ├── contract_status_stepper.dart
│       │           ├── digital_signature_modal.dart
│       │           └── proclamation_badge.dart
│       └── escrow/
│           ├── bloc/                           # EscrowBloc, EscrowEvent, EscrowState
│           ├── data/                           # EscrowModel, EscrowRepository
│           └── presentation/
│               └── screens/
│                   ├── handover_confirmation_screen.dart
│                   └── payment_checkout_screen.dart
├── pubspec.yaml
└── analysis_options.yaml
```

---

## 🚀 Running the App

```bash
cd mobile_app
flutter pub get
flutter run
```

To connect to a local NestJS backend running on your host machine:
- **Android Emulator**: Uses `http://10.0.2.2:3000/api` (default)
- **iOS Simulator / Physical Device**: Pass environment variable `--dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:3000/api`
