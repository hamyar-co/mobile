# Testing Login & OTP - Quick Guide

## Prerequisites

```bash
cd /Users/apple/Documents/projects/brand-projects/hamyar-platform/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## Test 1: Demo Mode (Recommended First)

### Setup
```dart
// lib/core/config/app_config.dart
static const bool isDemo = true;  // ✅ This is default
```

### Test Steps
1. Run the app: `flutter run -d chrome`
2. Enter phone: `09121234567`
3. Click "Send OTP"
4. **Expected**: ✅ 1 second delay, then navigates to `/otp` page

### What's Happening
- No network call
- Mock delay simulates network latency
- Demo token returned
- User logged in with mock data

---

## Test 2: Real Backend (When Backend Ready)

### Setup
```bash
# Step 1: Start backend
cd ..  # Go to parent directory
docker-compose -f docker-compose.local.yml up -d

# Step 2: Run migrations (one time)
cd backend && npm run migration:run

# Step 3: Update app config
# In mobile/lib/core/config/app_config.dart:
static const bool isDemo = false;
static const String baseUrl = 'http://localhost:3000/api/v1';

# Step 4: Run app
cd ../mobile
flutter run -d chrome
```

### Test Steps
1. Enter valid phone: `09121234567`
2. Click "Send OTP"
3. **Expected**: 
   - ✅ Loading spinner shows
   - ✅ OTP SMS sent to phone (or simulated in demo)
   - ✅ Navigates to `/otp` page
   - ✅ OTP code: `123456` (in demo mode)

### Troubleshooting

**"Connection refused"**
- Backend not running
- Fix: `docker-compose -f docker-compose.local.yml up -d`

**"Invalid phone"**
- Phone < 11 digits
- Fix: Use `09121234567` (11 digits)

**"Request timeout"**
- Backend taking too long
- Fix: Check backend health: `curl http://localhost:3000/api/v1/health`

---

## Test 3: Error States

### Test Invalid Phone
1. Enter: `0912123456` (only 10 digits)
2. Click "Send OTP"
3. **Expected**: ✅ Validation error below input field

### Test Network Error (Demo Mode)
1. Can't easily test - backend not called
2. Switch to real mode for this test

### Test Network Error (Real Backend)
1. Stop backend: `docker-compose -f docker-compose.local.yml down`
2. Enter valid phone: `09121234567`
3. Click "Send OTP"
4. **Expected**: ✅ Red error box appears with message

### Test Timeout Error
1. Backend running but slow
2. Request should timeout after 30 seconds
3. **Expected**: ✅ "درخواست زمان‌بر شد. لطفاً دوباره تلاش کنید"

---

## Test 4: Loading State

### UI Behavior While Loading
1. Button disabled (grayed out)
2. Loading spinner shows
3. Can't click button again

### After Success
1. Button re-enables
2. Navigation happens
3. Page transitions to OTP verification

---

## Test 5: State Management (Advanced)

### Check Riverpod State
Enable debug logging:

```dart
// In main.dart or wherever app initializes
ProviderContainer container = ProviderContainer(
  overrides: [],
  observers: [
    ProviderLogger(),  // Custom logger
  ],
);
```

Then watch console for state changes:
```
[OtpSendingNotifier] State changed to: AsyncValue.loading()
[OtpSendingNotifier] State changed to: AsyncValue.data(null)
```

---

## Checklist for Full Testing

- [ ] Phone validation works (< 11 digits rejected)
- [ ] Demo mode works (1 second delay, navigates)
- [ ] Loading state shows while sending
- [ ] Error displays inline in red box
- [ ] Error also shows in SnackBar
- [ ] Button disabled during loading
- [ ] Can navigate to OTP page on success
- [ ] Real backend mode works (when available)
- [ ] Timeout error shows after 30 seconds
- [ ] Connection error shows when offline
- [ ] No setState anti-pattern in code

---

## Performance Tips

### For Local Development
- Use demo mode for fast iteration
- Switch to real backend for integration testing

### Building for Device
```bash
flutter build apk
# or
flutter build ios
```

### Running on Device
```bash
# Find devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

---

## Debug Commands

```bash
# Check app logs
flutter logs

# Profile app performance
flutter run --profile

# Check for lints
flutter analyze

# Run tests
flutter test

# Hot reload (saves state)
r (in terminal)

# Hot restart (resets state)
R (in terminal)
```

---

## Expected Behavior Timeline

### Demo Mode
```
[Click button]
  ↓ (0ms)
[Loading spinner shows]
  ↓ (1000ms)
[Success - state updated]
  ↓ (50ms)
[Navigate to /otp page]
```

### Real Backend
```
[Click button]
  ↓ (0ms)
[Loading spinner shows]
  ↓ (100-500ms)
[HTTP request sent to backend]
  ↓ (100-2000ms)
[Backend processes and sends SMS]
  ↓ (100-500ms)
[Success response received]
  ↓ (50ms)
[Navigate to /otp page]
```

---

## Common Issues & Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| Button stays loading | State stuck | Hot restart (`R`) |
| Phone field empty | Keyboard | Tap field and enter number |
| Navigation fails | Route not found | Check GoRouter config |
| Error not showing | isDemo = true | Set to false for backend |
| Timeout error | Backend slow | Check backend health |
| Connection refused | No backend | Start docker-compose |

---

## Next Test: OTP Verification

After successful login, test OTP verification page:
- Same pattern as login
- Proper Riverpod state management
- Error handling for wrong OTP
- Success navigation to home

See: `FLUTTER_AUTH_FIXES.md` for architecture details

---

**Ready to test!** Start with demo mode, then move to real backend.
