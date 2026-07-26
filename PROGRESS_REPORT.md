# Mobile App Refactoring - Progress Report

**Date**: 2026-06-19  
**Total Tasks**: 9 Major Phases  
**Completed**: 3 Phases  
**Time Invested**: ~1.5 hours  

---

## ✅ COMPLETED PHASES

### Phase 1: Token Persistence & Refresh ✅
**Status**: COMPLETE  
**Time**: ~45 minutes

**What Was Done**:
- ✅ Created `TokenRefreshService` with JWT expiry checking
- ✅ Added automatic token refresh on app startup
- ✅ Integrated with AuthNotifier for seamless auth flow
- ✅ Handles expired tokens gracefully (logout if expired)
- ✅ Supports demo tokens (eternal, no expiry)
- ✅ Auth interceptor handles 401 responses automatically

**Files Modified**:
- `lib/core/services/token_refresh_service.dart` (NEW)
- `lib/features/auth/presentation/providers/auth_provider.dart` (ENHANCED)

**How It Works**:
1. App starts → AuthNotifier checks if token is expired
2. If expired → automatically refresh using refresh token
3. Refreshed token saved to secure storage
4. If refresh fails → user logged out
5. All subsequent requests use fresh token
6. Tokens automatically refresh on 401 errors (via interceptor)

**Testing**:
```bash
flutter run -d chrome
# Login → close app → wait → reopen
# Token should refresh automatically
```

---

### Phase 2: Home Page RTL Direction Handling ✅
**Status**: COMPLETE  
**Time**: ~20 minutes

**What Was Done**:
- ✅ Fixed AppBar location selector for RTL
- ✅ Fixed gradient card layout (user greeting)
- ✅ Fixed button icon alignment (add button)
- ✅ Fixed service categories header
- ✅ Fixed recent requests header
- ✅ All Rows now have explicit `textDirection: TextDirection.rtl`

**Files Modified**:
- `lib/features/home/presentation/pages/home_page.dart`

**RTL Improvements**:
- Location icon now properly positioned for RTL
- User greeting text alignment fixed
- Icon placement in create request button fixed
- All spacing and alignment respect RTL direction

---

### Phase 3: Settings Page Cleanup ✅
**Status**: COMPLETE  
**Time**: ~15 minutes

**What Was Done**:
- ✅ Deleted dark mode switch (not needed - light mode only)
- ✅ Deleted language selector (app is natively Persian)
- ✅ Improved AppBar styling
- ✅ Simplified settings layout

**Files Modified**:
- `lib/features/profile/presentation/pages/settings_page.dart`

**What Remains in Settings**:
- Notifications toggle
- Terms of Service
- Privacy Policy
- Support
- About/Version info
- Logout button

---

## ⏳ REMAINING PHASES (Priority Order)

### Phase 4: Map Location Selection (1-2 hours)
**Status**: NOT STARTED
**Priority**: HIGH

**Tasks**:
- [ ] Implement map showing Urmia city only
- [ ] Show current user location (GPS)
- [ ] Allow selection of current location
- [ ] Allow selection of destination
- [ ] Remove city selector from topbar
- [ ] Make navigation bar minimal

**Estimated Files to Modify**:
- `lib/features/requests/presentation/pages/map_picker_page.dart`
- `lib/features/home/presentation/pages/home_page.dart`

---

### Phase 5: RTL Fixes for Remaining Pages (1-1.5 hours)
**Status**: PARTIALLY DONE
**Priority**: HIGH

**Pages to Fix**:
- [ ] Create request page (forms, inputs)
- [ ] Show request page (detail view)
- [ ] Wallet page (balance, transactions)
- [ ] Profile page (user info, avatar)
- [ ] Any dialogs/bottom sheets

**Pattern to Apply**:
- Add `textDirection: TextDirection.rtl` to Rows
- Change `crossAxisAlignment.end` to `.start` where applicable
- Ensure button icon alignment

---

### Phase 6: UI/UX Improvements (1 hour)
**Status**: NOT STARTED
**Priority**: MEDIUM

**Tasks**:
- [ ] Match all page styles to landing/login/splash aesthetic
- [ ] Unify button styles across app
- [ ] Unify color scheme
- [ ] Improve card styling (shadows, radius)
- [ ] Fix typography consistency

---

### Phase 7: Profile Page Fixes (0.5-1 hour)
**Status**: NOT STARTED
**Priority**: MEDIUM

**Tasks**:
- [ ] Fix RTL layout
- [ ] Add profile image upload
- [ ] Add profile edit functionality
- [ ] Handle loading/error states
- [ ] Fix button styles

---

### Phase 8: Documentation Organization (0.5 hour)
**Status**: NOT STARTED
**Priority**: LOW

**Tasks**:
- [ ] Create /docs/mobile/ structure
- [ ] Create /docs/mobile/prompts/ for prompts
- [ ] Move existing .md files
- [ ] Create documentation index

---

### Phase 9: Build & Test (0.5-1 hour)
**Status**: NOT STARTED
**Priority**: CRITICAL

**Tasks**:
- [ ] `flutter clean`
- [ ] `flutter pub get`
- [ ] `flutter analyze` (fix errors)
- [ ] Test all features
- [ ] Verify RTL rendering

---

## 📊 Progress Summary

| Phase | Status | Estimated | Actual | Commits |
|-------|--------|-----------|--------|---------|
| 1. Token Refresh | ✅ DONE | 45m | 45m | 1 |
| 2. Home RTL | ✅ DONE | 30m | 20m | 1 |
| 3. Settings Cleanup | ✅ DONE | 20m | 15m | 1 |
| 4. Map Selection | ⏳ TODO | 90m | - | - |
| 5. RTL Remaining Pages | ⏳ TODO | 90m | - | - |
| 6. UI/UX | ⏳ TODO | 60m | - | - |
| 7. Profile Fixes | ⏳ TODO | 45m | - | - |
| 8. Documentation | ⏳ TODO | 30m | - | - |
| 9. Build & Test | ⏳ TODO | 45m | - | - |
| **TOTAL** | | **415m** | **80m** | **3** |

---

## 🚀 Next Steps (Recommended Sequence)

1. **Immediate (High Value)**:
   - [ ] Fix remaining pages for RTL (Phase 5)
   - [ ] Implement map location selection (Phase 4)

2. **Important (Medium Value)**:
   - [ ] UI/UX improvements (Phase 6)
   - [ ] Profile page fixes (Phase 7)

3. **Optional (Low Value, Can Do Anytime)**:
   - [ ] Documentation reorganization (Phase 8)

4. **Critical (Must Do)**:
   - [ ] Build and test everything (Phase 9)

---

## 🔧 How to Implement Remaining Phases

### For RTL Fixes (Quick Reference):
```dart
// Pattern to apply to all Rows on RTL pages:
Row(
  textDirection: TextDirection.rtl,  // ADD THIS LINE
  children: [
    // children stay the same
  ],
)
```

### For Map Selection:
1. Check `map_picker_page.dart` for existing map code
2. Set initial position to Urmia (37.2808° N, 45.0758° E)
3. Add geolocator for current location
4. Handle user taps to select location
5. Remove city selector from home page topbar

### For Build & Test:
```bash
# 1. Clean build
flutter clean

# 2. Get dependencies
flutter pub get

# 3. Check for errors
flutter analyze

# 4. Run on device/emulator
flutter run -d chrome  # or your device

# 5. Test features
# - Login/Register
# - Token refresh
# - All page navigation
# - RTL rendering
# - Map location picker
```

---

## 📝 Commits Created

1. `feat(mobile/auth): implement automatic token refresh on app startup`
2. `fix(mobile/home): improve RTL direction handling`
3. `refactor(mobile/settings): remove dark mode and language toggles`
4. `docs(mobile): add strategic implementation guide for remaining tasks`

---

## 💡 Tips for Continuing

- **Commit frequently**: Each page fix = 1 commit
- **Test as you go**: Don't wait until the end
- **RTL pattern**: Once you fix one page, you'll recognize the pattern
- **Build often**: Catch errors early with `flutter analyze`

---

## ✨ Quality Checklist

Before final build:
- [ ] All pages render without overflow
- [ ] RTL text direction correct on all pages
- [ ] Buttons aligned properly
- [ ] No layout warnings in analyze output
- [ ] Token refresh works (login → close → reopen)
- [ ] All icons showing correctly
- [ ] Responsive on different screen sizes
- [ ] No referral system anywhere
- [ ] No dark mode toggle
- [ ] No language selector

