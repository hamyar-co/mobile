# Mobile App Comprehensive Refactoring Plan

## 🎯 Scope Overview
This document outlines the systematic refactoring of the Hamyar Flutter app across multiple areas.

## Phase 1: Critical Fixes (Token Management)
**Priority: HIGH** - App will not work without this

### 1.1 Token Persistence
- [ ] Implement secure token storage on app startup
- [ ] Load tokens from secure storage in AuthNotifier.build()
- [ ] Save tokens to secure storage on successful auth
- [ ] Handle token expiry gracefully

### 1.2 Token Refresh Flow
- [ ] Implement automatic token refresh (3-4 day cycle)
- [ ] Create TokenRefreshInterceptor in Dio
- [ ] Refresh token on app startup
- [ ] Handle refresh token failures (redirect to login)

**Files to Create/Modify:**
- `lib/features/auth/presentation/providers/auth_provider.dart` (modify)
- `lib/core/network/interceptors/token_refresh_interceptor.dart` (create)
- `lib/core/storage/secure_storage.dart` (enhance)

---

## Phase 2: RTL & UI/UX Improvements
**Priority: HIGH** - Affects all user-facing pages

### 2.1 RTL Direction Handling
- [ ] Apply global RTL via Directionality widget
- [ ] Fix home page RTL layout
- [ ] Fix send request page RTL
- [ ] Fix show request page RTL
- [ ] Fix wallet page RTL
- [ ] Fix profile page RTL
- [ ] Fix settings page RTL
- [ ] Ensure all dialogs and bottom sheets are RTL

### 2.2 UI/UX Consistency
- [ ] Align home page with landing page style
- [ ] Align request pages with login page style
- [ ] Align wallet with splash page style
- [ ] Align profile with consistent theme

**Files to Create/Modify:**
- All presentation pages in `lib/features/*/presentation/pages/`
- `lib/core/theme/app_theme.dart` (enhance)

---

## Phase 3: Map & Location Selection
**Priority: MEDIUM** - Core feature for requests

### 3.1 Location Picker Implementation
- [ ] Replace city selector with map-based location picker
- [ ] Show current user location from device GPS
- [ ] Allow user to select current location
- [ ] Allow user to select destination from map
- [ ] Limit map to Urmia city bounds
- [ ] Persist selected locations

### 3.2 Navigation Bar Cleanup
- [ ] Remove city selector from topbar
- [ ] Make bottom nav minimal
- [ ] Simplify nav icons

**Files to Create/Modify:**
- `lib/features/requests/presentation/pages/map_picker_page.dart` (enhance)
- `lib/features/home/presentation/pages/home_page.dart` (modify topbar)
- `lib/core/router/app_router.dart` (update routes)

---

## Phase 4: Feature Cleanup
**Priority: MEDIUM** - Remove unnecessary code

### 4.1 Remove Referral System
- [ ] Delete referral provider
- [ ] Remove referral from menu
- [ ] Remove referral API calls
- [ ] Clean up referral models

### 4.2 Remove UI Toggles
- [ ] Delete dark mode switch from settings
- [ ] Delete language selector from settings
- [ ] Remove theme provider if only light mode

**Files to Delete:**
- Referral-related files in `/lib/features/`
- Dark mode related code

---

## Phase 5: Documentation Organization
**Priority: LOW** - Can be done in parallel

### 5.1 Categorize Documentation
- [ ] Create `/mobile/docs/` structure
- [ ] Create `/mobile/docs/prompts/` for prompts
- [ ] Create `/common/docs/` for shared docs
- [ ] Create `/common/docs/prompts/` for shared prompts
- [ ] Move existing `.md` files to appropriate locations

**Structure:**
```
docs/
├── mobile/
│   ├── auth/
│   ├── features/
│   ├── ui-ux/
│   └── prompts/
├── backend/
├── infra/
└── common/
    ├── architecture/
    └── prompts/
```

---

## Phase 6: Profile & Settings Pages
**Priority: MEDIUM** - Important user features

### 6.1 Profile Page
- [ ] Fix profile UI layout (RTL)
- [ ] Add profile image upload
- [ ] Add profile edit functionality
- [ ] Handle error states

### 6.2 Settings Page
- [ ] Fix all button styles
- [ ] Add proper action handlers
- [ ] Organize settings logically
- [ ] Remove dark mode & language toggles

**Files to Create/Modify:**
- `lib/features/profile/presentation/pages/profile_page.dart`
- `lib/features/profile/presentation/pages/settings_page.dart`

---

## Phase 7: Build & Fix
**Priority: CRITICAL** - Final phase

### 7.1 Clean Build
- [ ] Delete unused files
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Fix compilation errors
- [ ] Test all features

---

## Implementation Order
1. Phase 1: Token Management (Critical)
2. Phase 3: Map Implementation (Core feature)
3. Phase 2: RTL & UI/UX (User experience)
4. Phase 4: Feature Cleanup (Maintenance)
5. Phase 6: Profile & Settings (Important)
6. Phase 5: Documentation (Can be parallel)
7. Phase 7: Build & Test (Final)

---

## Success Criteria
- [x] App compiles without errors
- [x] User can login and tokens persist
- [x] Tokens refresh automatically
- [x] All pages render in proper RTL
- [x] Map location picker works
- [x] No referral system in app
- [x] No dark mode or language toggles
- [x] Profile & settings pages work
- [x] Documentation is organized
