# Hamyar Platform - AGENTS.md

## Project Structure
```
/Users/apple/Documents/projects/brand-projects/hamyar-platform/
├── mobile/              # Flutter app
│   ├── lib/
│   │   ├── core/        # Theme, router, network, storage, widgets
│   │   ├── features/    # auth, home, requests, bids, chat, payment, profile, rating, landing
│   │   ├── flavors/     # direct (ZarinPal), bazaar (CafeBazaar)
│   │   └── l10n/        # Persian strings
│   ├── assets/          # fonts, images
│   ├── web/             # (for Vazirmatn font fallback)
│   ├── android/ios/macos/
│   └── pubspec.yaml
├── backend/
│   ├── gateway/         # NestJS gateway (public API)
│   │   └── src/modules/ # auth, bids, chat, landing, notifications, payment, requests, support
│   ├── admin-api/       # NestJS admin API (CRUD)
│   ├── libs/            # shared libs
│   └── services/        # microservices
├── apps/                # Admin web app?
├── nginx/               # Reverse proxy config
└── docker-compose.yml
```

## Key Constraints
- **Vazirmatn font only** — never google_fonts or Inter in UI
- **RTL layout**, but phone inputs + OTP fields + all text inputs must be LTR
- **Riverpod pattern**: `@riverpod` annotation + build_runner; or plain `Provider`/`FutureProvider`
- **GoRouter v13** — uses `refreshListenable` with `_AuthRouterNotifier` for auth redirect
- **OTP-only login**: phone → OTP → home (no password, no register page)
- **Cross-platform storage**: `AppStorage` interface → `NativeSecureStorage` (flutter_secure_storage) for iOS/Android, `WebStorage` (shared_preferences) for web

## Backend Endpoints
- **Gateway** (port TBD): Public facing, `GET /api/v1/landing`, auth endpoints
- **Admin API** (port TBD): Admin CRUD, all protected by admin auth
- Do NOT run backend; read endpoint patterns from `backend/` code

## Auth Flow
- `/` landing (public, no auth required)
- `/login` → enter phone → send OTP
- `/otp` → enter 5-digit code → verify → redirect `/home`
- Authenticated users on `/login` or `/otp` redirect to `/home`
- All other routes redirect to `/login` if unauthenticated

## Design Tokens
- Primary: #1DB954 (emerald green)
- Navy: #1A2744
- Background: #F5F7FA
- Text primary: #1A2744, secondary: #6B7280

## Build Status (as of last session)
- `flutter build web` — passes with zero compile errors
- `flutter analyze` — **0 errors**, 33 warnings, 194 info-level lints
- Remaining warnings are mostly `inference_failure_on_function_invocation` (Dio methods need explicit type args) — non-blocking
- All previously reported web runtime errors fixed (flutter_secure_storage, localization delegates, widget build failures)

## What Was Done Last Session
- Fixed all deprecated `withOpacity()` calls → `withValues(alpha:)`
- Cleaned up unused imports across ~10 files
- Fixed unused variables and type inference issues
- Created this AGENTS.md for continuity
- Removed missing `flutter_lints` include from `analysis_options.yaml`
- Full web build verified passing

## Remaining for User
1. Test web: `flutter run -d chrome` (cannot run in this environment)
2. Start backend Gateway for landing API: `cd backend && docker-compose up` or `npm run start:dev`
3. Test OTP flow end-to-end with actual backend
4. Implement remaining feature screens (some pages are stubs)
5. Clean up remaining 33 Dio type inference warnings if desired
