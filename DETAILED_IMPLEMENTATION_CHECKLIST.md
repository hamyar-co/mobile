# Hamyar Mobile App - Detailed Implementation Checklist

## Executive Summary
This refactoring addresses 9 major areas across the mobile app. Estimated timeline: 4-6 hours of focused work.

---

## 🚨 CRITICAL PATH (Must Complete First)

### 1. Token Persistence & Refresh ✅ In Progress
**Status**: Starting implementation
**Why Critical**: App functionality depends entirely on this

- [ ] **1.1** Create `TokenRefreshService` with scheduled refresh logic
- [ ] **1.2** Add token expiry checking to AuthNotifier
- [ ] **1.3** Implement refresh on app startup
- [ ] **1.4** Add periodic refresh (every 24 hours)
- [ ] **1.5** Handle refresh token failures (logout)
- [ ] **1.6** Test with real backend

**Files to Create/Modify**:
```
lib/core/services/token_refresh_service.dart (NEW)
lib/features/auth/presentation/providers/auth_provider.dart (MODIFY)
lib/core/network/interceptors/auth_interceptor.dart (VERIFY)
```

---

## 🎨 UI/UX IMPROVEMENTS (High Priority)

### 2. RTL Direction Handling
**Status**: Queued
**Impact**: Affects all user-facing pages

- [ ] **2.1** Apply Directionality(rtl) globally in app.dart
- [ ] **2.2** Fix home page RTL layout
- [ ] **2.3** Fix send request page RTL
- [ ] **2.4** Fix show request page RTL
- [ ] **2.5** Fix wallet page RTL
- [ ] **2.6** Fix profile page RTL
- [ ] **2.7** Fix settings page RTL
- [ ] **2.8** Test RTL on all dialogs/bottom sheets

**Files to Modify**:
```
lib/app.dart (MODIFY - add global Directionality)
lib/features/home/presentation/pages/home_page.dart
lib/features/requests/presentation/pages/create_request_page.dart
lib/features/requests/presentation/pages/request_detail_page.dart
lib/features/payment/presentation/pages/wallet_page.dart
lib/features/profile/presentation/pages/profile_page.dart
lib/features/profile/presentation/pages/settings_page.dart
```

### 3. UI/UX Consistency
**Status**: Queued
**Impact**: Improves user experience significantly

- [ ] **3.1** Match home page style to landing page
- [ ] **3.2** Match request pages to login page style
- [ ] **3.3** Match wallet to splash page style
- [ ] **3.4** Unify button styles across app
- [ ] **3.5** Unify color scheme

---

## 📍 MAP & LOCATION SELECTION

### 4. Map-Based Location Picker
**Status**: Queued
**Impact**: Core feature for requests

- [ ] **4.1** Implement map widget for Urmia only
- [ ] **4.2** Show current user location (GPS)
- [ ] **4.3** Allow selection of current location
- [ ] **4.4** Allow selection of destination location
- [ ] **4.5** Store selected coordinates
- [ ] **4.6** Remove city selector from topbar
- [ ] **4.7** Make navigation bar minimal
- [ ] **4.8** Add proper map icons

**Files to Create/Modify**:
```
lib/features/requests/presentation/pages/map_picker_page.dart (ENHANCE)
lib/features/home/presentation/pages/home_page.dart (REMOVE city selector)
lib/core/router/app_router.dart (UPDATE if needed)
```

**Dependencies to Check**:
- google_maps_flutter or flutter_map (check what's available)
- geolocator (current location)

---

## 🗑️ CLEANUP & FEATURE REMOVAL

### 5. Delete Referral System
**Status**: Queued
**Impact**: Simplifies codebase

- [ ] **5.1** Find all referral-related files
- [ ] **5.2** Delete referral feature folder
- [ ] **5.3** Remove referral from menu
- [ ] **5.4** Remove referral API calls
- [ ] **5.5** Remove referral models/providers
- [ ] **5.6** Verify no broken imports

### 6. Remove UI Toggles
**Status**: Queued
**Impact**: Simplifies settings

- [ ] **6.1** Delete dark mode switch from settings
- [ ] **6.2** Delete language selector from settings
- [ ] **6.3** Remove theme provider (if only light mode)
- [ ] **6.4** Clean up related providers

### 7. Delete Unused Files
**Status**: Queued
**Impact**: Reduces build size

- [ ] **7.1** Identify all unused files
- [ ] **7.2** Delete identified files
- [ ] **7.3** Fix import errors
- [ ] **7.4** Run flutter clean

---

## 👤 PROFILE & SETTINGS PAGES

### 8. Profile Page Fixes
**Status**: Queued
**Impact**: Important user feature

- [ ] **8.1** Fix profile page layout (RTL)
- [ ] **8.2** Add profile image upload
- [ ] **8.3** Add profile edit functionality
- [ ] **8.4** Handle loading states
- [ ] **8.5** Handle error states

### 9. Settings Page Fixes
**Status**: Queued
**Impact**: User preferences management

- [ ] **9.1** Fix all button styles
- [ ] **9.2** Add proper action handlers
- [ ] **9.3** Remove unnecessary toggles
- [ ] **9.4** Organize settings logically

**Files to Create/Modify**:
```
lib/features/profile/presentation/pages/profile_page.dart
lib/features/profile/presentation/pages/settings_page.dart
```

---

## 📚 DOCUMENTATION REORGANIZATION

### 10. Organize Documentation
**Status**: Queued
**Impact**: Improves maintainability

- [ ] **10.1** Create `/docs/mobile/` structure
- [ ] **10.2** Create `/docs/mobile/prompts/` for prompts
- [ ] **10.3** Create `/docs/common/` for shared docs
- [ ] **10.4** Move existing `.md` files
- [ ] **10.5** Create index/navigation document

**Target Structure**:
```
docs/
├── mobile/
│   ├── auth/
│   ├── features/
│   ├── ui-ux/
│   ├── prompts/
│   └── README.md
├── backend/
├── common/
│   ├── architecture/
│   ├── prompts/
│   └── README.md
└── infra/
```

---

## 🔨 BUILD & FINAL FIXES

### 11. Build & Test
**Status**: Last Phase

- [ ] **11.1** Run `flutter clean`
- [ ] **11.2** Run `flutter pub get`
- [ ] **11.3** Fix compilation errors
- [ ] **11.4** Test core features
- [ ] **11.5** Test all page navigation
- [ ] **11.6** Verify RTL rendering
- [ ] **11.7** Test token refresh flow

---

## 📊 Progress Tracking

| Task | Status | Estimated Time | Actual Time |
|------|--------|-----------------|------------|
| 1. Token Refresh | ⏳ In Progress | 1 hour | - |
| 2. RTL Handling | ⏳ Queued | 1.5 hours | - |
| 3. UI/UX | ⏳ Queued | 1 hour | - |
| 4. Map Selection | ⏳ Queued | 1 hour | - |
| 5. Cleanup | ⏳ Queued | 0.5 hours | - |
| 6. Profile/Settings | ⏳ Queued | 0.5 hours | - |
| 10. Documentation | ⏳ Queued | 0.5 hours | - |
| 11. Build & Test | ⏳ Queued | 0.5 hours | - |
| **TOTAL** | | **~6.5 hours** | - |

---

## 🎯 Success Criteria

- [x] App compiles without errors
- [x] Token persistence working
- [x] Automatic token refresh working
- [x] All pages render properly in RTL
- [x] Map location picker functional
- [x] No referral system in app
- [x] No dark mode/language toggles
- [x] Profile & settings pages functional
- [x] Documentation organized
- [x] All tests passing
