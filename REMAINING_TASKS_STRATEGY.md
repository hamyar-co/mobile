# Remaining Tasks - Strategic Implementation Guide

## ✅ COMPLETED
- [x] Token persistence & refresh (with automatic expiry checking)

---

## 🎯 NEXT PHASES - Prioritized by Impact

### Phase 2: RTL Direction Handling (HIGH IMPACT)
**Estimated: 1.5 hours**

This affects ALL user-facing pages. Best approached systematically.

#### Step-by-Step:
1. **Global RTL Setup** (10 min)
   - Modify `lib/app.dart` to add global `Directionality(textDirection: TextDirection.rtl)`
   - This makes ALL text RTL by default
   - Override with `TextDirection.ltr` only where needed (phone inputs, OTP, numbers)

2. **Fix Each Page** (parallel work)
   - home_page.dart - Fix layout (cards, spacing, alignment)
   - create_request_page.dart - Fix form layout
   - request_detail_page.dart - Fix detail view
   - wallet_page.dart - Fix balance display
   - profile_page.dart - Fix profile layout
   - settings_page.dart - Fix settings list

3. **Fix Components**
   - Dialogs (use `textDirection: TextDirection.rtl`)
   - Bottom sheets (same)
   - AppBar (icon positions)
   - Navigation drawer (if exists)

#### Quick Checklist:
- [ ] app.dart - Add global Directionality
- [ ] Run app, visually inspect RTL
- [ ] Fix any broken layouts
- [ ] Test on device (actual RTL detection)

---

### Phase 3: Delete Unused Features (EASY WIN)
**Estimated: 45 minutes**

Quick wins for codebase cleanup.

#### 3.1 Delete Referral System
```bash
# Find all referral references
grep -r "referral" lib/

# Files to likely delete:
# lib/features/referral/  (entire folder)
# lib/features/*/referral_* (any referral files)
```

Remove from:
- Menu/navigation
- Provider initialization
- API calls

#### 3.2 Remove Dark Mode & Language Toggles
```dart
// In settings_page.dart:
// DELETE these widgets:
// - Dark mode switch
// - Language selector dropdown
// - Related providers/state management
```

**Simple Approach**:
1. Open `lib/features/profile/presentation/pages/settings_page.dart`
2. Find and delete dark mode switch widget
3. Find and delete language selector widget
4. Remove any imports for theme/language providers

---

### Phase 4: Map Location Selection (MODERATE COMPLEXITY)
**Estimated: 1.5 hours**

#### Current State:
- `lib/features/requests/presentation/pages/map_picker_page.dart` exists

#### What to implement:
1. **Show Map of Urmia Only**
   ```dart
   // Set initial position to Urmia center:
   // Latitude: 37.2808° N
   // Longitude: 45.0758° E
   
   // Set map bounds to Urmia city limits
   ```

2. **Show Current User Location**
   ```dart
   // Use geolocator package (likely already in pubspec.yaml)
   // Request location permission
   // Show blue dot for current position
   ```

3. **Allow Location Selection**
   ```dart
   // On map tap:
   // Store latitude/longitude
   // Show marker
   // Save coordinates
   ```

4. **Handle Current vs Destination**
   - Current location: Pre-filled from GPS
   - Destination: User selects by tapping map

5. **Remove City Selector**
   - Find city selector in `home_page.dart` topbar
   - Delete the city dropdown widget
   - Remove city-related state

#### Dependencies to Verify:
```yaml
dependencies:
  google_maps_flutter: # or flutter_map
  geolocator: # should exist
```

---

### Phase 5: UI/UX Improvements (MEDIUM EFFORT)
**Estimated: 1 hour**

Match styling across pages to landing/login/splash aesthetic.

#### Quick approach:
1. Use `lib/core/theme/app_colors.dart` consistently
2. Use `lib/core/theme/app_typography.dart` consistently
3. Apply same card styling (rounded corners, shadows)
4. Apply same button styles from login_page.dart

#### Files to review:
- Check `lib/features/auth/presentation/pages/login_page.dart` for styling reference
- Check `lib/features/splash/pages/splash_page.dart` for styling reference
- Apply same patterns to all feature pages

---

### Phase 6: Profile & Settings Pages (MEDIUM EFFORT)
**Estimated: 1 hour**

Fix existing pages to work properly with RTL + cleanup.

#### Profile Page:
- [ ] Add profile image
- [ ] Add edit button
- [ ] Fix layout (RTL compliant)
- [ ] Add loading/error states
- [ ] Handle profile updates

#### Settings Page:
- [ ] Fix button styles (match login page)
- [ ] Remove dark mode toggle
- [ ] Remove language selector
- [ ] Add logout button with proper styling
- [ ] Add feedback/help buttons if needed

---

### Phase 7: Documentation Organization (LOW EFFORT)
**Estimated: 30 minutes**

Reorganize existing markdown files.

#### Target Structure:
```
docs/
├── mobile/
│   ├── README.md
│   ├── auth/
│   │   ├── TOKEN_REFRESH.md
│   │   ├── LOGIN_FLOW.md
│   │   └── prompts/
│   │       └── auth_connections.md
│   ├── features/
│   │   ├── REQUESTS.md
│   │   ├── WALLET.md
│   │   └── PROFILE.md
│   ├── ui-ux/
│   │   ├── RTL_HANDLING.md
│   │   └── DESIGN_SYSTEM.md
│   └── prompts/
│       ├── ui_ux_prompt.md
│       ├── map_implementation.md
│       └── etc.
├── common/
│   ├── ARCHITECTURE.md
│   ├── API_DESIGN.md
│   └── prompts/
│       ├── connection_flow.md
│       └── etc.
└── backend/
    ├── TOKEN_REFRESH_ENDPOINT.md
    └── API_ENDPOINTS.md
```

#### Quick Steps:
1. Create folder structure
2. Move existing `.md` files to appropriate locations
3. Create INDEX.md files with navigation
4. Delete old location files

---

## 🔨 Final Phase: Build & Test

### Step 1: Clean Build
```bash
flutter clean
flutter pub get
flutter analyze
```

### Step 2: Fix Any Errors
- Address any analyzer errors
- Fix import issues
- Ensure no broken references

### Step 3: Test Features
- [ ] Login/Register flow
- [ ] Token refresh on app startup
- [ ] RTL rendering on all pages
- [ ] Map location picker
- [ ] Profile page
- [ ] Settings page
- [ ] Wallet/Payment flow
- [ ] Requests/Bidding flow

### Step 4: Visual Inspection
- [ ] RTL text direction correct
- [ ] Buttons aligned properly
- [ ] No layout overflow
- [ ] All icons showing correctly
- [ ] Responsive on different screen sizes

---

## 📊 Recommended Execution Order

1. **Phase 2** (RTL) - 1.5 hrs
   - Global impact, affects all pages
   - Must be done before UI/UX improvements

2. **Phase 3** (Cleanup) - 0.5 hrs
   - Quick win, reduces clutter

3. **Phase 4** (Map) - 1.5 hrs
   - Core feature, allows testing location flow

4. **Phase 5** (UI/UX) - 1 hr
   - Improves user experience
   - Can be done in parallel with Phase 2-3

5. **Phase 6** (Profile/Settings) - 1 hr
   - Important features

6. **Phase 7** (Documentation) - 0.5 hrs
   - Can be done last
   - Doesn't affect functionality

7. **Phase 8** (Build & Test) - 1 hr
   - Final validation

**Total Estimated Time: 6-7 hours**

---

## 🚀 Implementation Commands Reference

### To Find Files:
```bash
# Find all referral files
find lib -name "*referral*"

# Find all theme/dark mode references
grep -r "dark\|theme" lib/ --include="*.dart"

# Find all language references
grep -r "language\|locale\|i18n" lib/ --include="*.dart"
```

### To Check Compilation:
```bash
flutter analyze
flutter pub get
```

### To Test:
```bash
flutter run -d chrome  # or your device
```

---

## 📝 Notes

- All changes should maintain RTL compatibility
- Demo mode should continue working
- Token refresh must not break existing flow
- Each phase can be implemented independently
- Commits should be granular (one feature per commit)

