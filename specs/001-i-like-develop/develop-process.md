# 1) Local dev & test: what to run where

**Run everything you can locally**

- **Flutter app**: run on device/simulator with flavors (dev, staging, prod).
- **Local DB**: Drift (SQLite) runs on device by default.
- **Auth (Google via Firebase)**: use Firebase Emulator Suite for Auth.
- **Backend API**: run FastAPI locally (or in Docker). Only deploy to AWS when needed.
- **AWS emulation (optional)**: If you rely on API Gateway/Lambda semantics, use LocalStack or SAM CLI. For most CRUD/sync, plain FastAPI+Uvicorn is simpler.

## Local topology (fastest loop)

```
[Flutter dev build]  →  http://localhost:8000 (FastAPI)
                  ↘  Firebase Auth (Emulator)
```

> **Use ngrok / Cloudflare Tunnel** if you need the real phone to hit your laptop.

### Firebase Emulator (Auth)

```bash
firebase emulators:start --only auth
```

- Add a Dev Google OAuth client (Android SHA-1/256 & iOS reversed client ID) to your Firebase dev project.
- In dev flavor, point Firebase SDK at emulator:

```dart
await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
```

- Create test users with the emulator UI or firebase auth:import.

### FastAPI locally (no AWS needed)

Start with plain Uvicorn:

```bash
uvicorn app.main:app --reload --port 8000
```

- Verify Firebase tokens in dev by caching JWKS (refresh every few hours). For emulator, accept unsigned test tokens or use a dev flag to bypass signature checks behind a guard (OK for local only).

### Optional: emulate AWS

- **LocalStack** (API Gateway + Lambda + SQS/S3) if you're testing IaC/Lambda integration.
- **SAM CLI**: `sam local start-api` to run Lambda handlers locally with an API Gateway shim.

# 2) Project configuration & environments

## Flutter flavors

- **Bundle IDs / App IDs**: `com.yourco.app.dev`, `.staging`, `.prod`.
- **Env vars**: use `flutter_dotenv` or a tiny `config.dart` per flavor for:
  - `API_BASE_URL`
  - `FIREBASE_PROJECT_ID`
  - Feature flags (e.g., diet beta)
  - Sentry / Analytics DSN per env.
- **Firebase**: one project per env (Dev/Staging/Prod). Use `flutterfire configure` to generate `google-services.json` / `GoogleService-Info.plist` per flavor.

## Backend envs

- **dev**: local FastAPI + Firebase emulator
- **staging**: AWS (low quotas), real Firebase staging project
- **prod**: AWS (prod), real Firebase prod project

> **Use IaC (AWS CDK/Terraform)** so staging and prod are reproducible.

# 3) Local testing best practices

## Flutter

- **Static checks**: `flutter format`, `dart analyze`, pre-commit hooks
- **Unit tests**: business logic & repositories (`flutter test`)
- **Widget tests**: critical screens (workout logger, set editor)
- **Integration/E2E**: Maestro or `integration_test` for "Start workout → add sets → complete"
- **Golden tests (optional)**: charts and summaries

## Backend (FastAPI)

- **Unit/functional**: pytest with in-memory SQLite or ephemeral Postgres container
- **HTTP contract**: test OpenAPI routes with `httpx.TestClient`
- **Auth**: fixtures for valid/expired Firebase tokens (mock JWKS)

## Data

- **Seed scripts** for exercises/food catalog (JSON ➜ import).
- **Deterministic fixtures** for repeatable tests.

# 4) Commit → CI → deploy to another stage

## Branching

**Trunk-based or GitFlow light:**

- `main`: always releasable
- `feature/*`: short-lived branches
- `release/*`: optional for app store submissions

## CI (GitHub Actions example)

### Flutter (app)

**On PR:**

```yaml
flutter pub get
dart analyze && flutter test
# Build dev APK/IPA (optional artifact)
```

**On merge to main:**

```yaml
# Build staging app (EAS/Codemagic/fastlane) for TestFlight & Play Internal
# Upload symbols to Sentry
# Tag version
```

### Backend

**On PR**: `pytest`, lint (`ruff/black`), type check (`mypy`, optional)

**On merge to main (staging):**

```bash
cdk synth && cdk deploy (or Terraform apply) to staging
# Run smoke tests against staging URL
```

**Promotion to prod:**

```bash
Manual approval ➜ deploy prod
# Run smoke tests again
```

> **Use GitHub OIDC** to assume AWS roles (no long-lived AWS keys in CI). Secrets (Firebase IDs, DSNs) via GitHub Encrypted Secrets.

# 5) Dev → Staging → Prod promotion flow (mobile + backend)

## Mobile

- **Dev build** on device against local FastAPI + Auth emulator
- **Staging build** (TestFlight / Play Internal) points to AWS staging API + Firebase staging
- **Promote** same commit to prod tracks when backend prod is green

## Backend

- **dev**: run locally
- **staging**: deploy infra (API GW + Lambda + RDS Proxy/Aurora or your chosen stack)
- **prod**: same artifact, different env vars (when staging smoke passes, promote to prod)

# 6) Observability & quality gates

- **Crash/error**: Sentry (Flutter + FastAPI)
- **Performance**: Flutter DevTools locally; CloudWatch/X-Ray on AWS
- **Analytics**: PostHog (self-hostable) or Firebase Analytics (staging/prod only)
- **Uptime**: health endpoint `/healthz` + lightweight pings (Better Uptime/Healthchecks)

# 7) Drift (SQLite) migrations & sync safety

- **Maintain forward-only Drift migrations** tied to app versions.
- **On app start**, run pending migrations before enabling sync.
- **Add fields**: `updated_at`, `deleted`, `client_change_id` on all sync'd tables.
- **Add a sync queue table**—append on every local change.
- **Write a tiny smoke test**: seed vN DB → migrate to vN+1 → verify key screens open.

# 8) Handy command snippets

## Run Firebase emulators

```bash
firebase use your-dev-project
firebase emulators:start --only auth
```

## Run FastAPI locally

```bash
uvicorn app.main:app --reload --port 8000
```

## Flutter dev flavor

```bash
flutter run --flavor dev -t lib/main_dev.dart
```

## CI guards (pre-commit)

```bash
- dart format --set-exit-if-changed .
- dart analyze
- flutter test
- ruff . && black --check .
- pytest -q
```

# 9) Minimal "stage switch" checklist

## In Flutter (per flavor)

- Firebase `google-services.json` / `GoogleService-Info.plist`
- `API_BASE_URL`
- Sentry/analytics DSN
- Feature flags

## In Backend (per stage)

- Firebase Project ID to validate JWT aud/iss
- DB credentials (Secrets Manager/Parameter Store)
- CORS allowlist (staging/prod app bundle IDs)
- Logging level & sampling

# Recommended starting setup (super lean)

- **Local**: Firebase Auth Emulator + FastAPI on laptop + Flutter dev flavor
- **Staging**: AWS API GW + Lambda (FastAPI) + Aurora Serverless (or start with a tiny RDS) + Firebase staging
- **Prod**: same stack, bigger limits; CI promotion with one click

---

**If you want, I can generate:**

- a sample `main_dev.dart` / `main_staging.dart` with flavor configs,
- a FastAPI auth dependency that accepts emulator tokens in dev and verifies real Firebase tokens in staging/prod,
- a GitHub Actions template for app + backend pipelines.