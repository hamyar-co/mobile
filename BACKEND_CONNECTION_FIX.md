# Backend Connection Fix - Complete Guide

## 🎯 Problems Fixed

### 1. OtpPage Missing (Crash on navigation)
**Problem**: Router tried to navigate to `/otp` but `OtpPage` didn't exist
**Fix**: Created `lib/features/auth/presentation/pages/otp_page.dart`

### 2. Demo Mode OTP Error ("unknown error")
**Problem**: OTP verification in demo mode returned "unknown error"
**Fix**: Created proper `OtpVerificationNotifier` to handle verification async state

### 3. Live Mode - Request Not Sending (Timeout)
**Problem**: Network request doesn't appear in browser network tab, immediate timeout
**Fixes**:
- Added network request logging to see what URL is being called
- Added detailed error messages to identify the exact problem
- Provided correct baseUrl configuration for different environments

---

## 🔧 Configuration - VERY IMPORTANT!

Your issue is likely due to **incorrect baseUrl configuration**.

### File to Update
`mobile/lib/core/config/app_config.dart`

### For Different Environments

**Option 1: Flutter Web on Desktop (localhost)**
```dart
static const String baseUrl = 'http://localhost:3000/api/v1';
static const bool isDemo = false;  // Use real backend
```

**Option 2: Android Emulator** 
```dart
// Android emulator can't access localhost, use 10.0.2.2
static const String baseUrl = 'http://10.0.2.2:3000/api/v1';
static const bool isDemo = false;
```

**Option 3: Physical Device on Same Network**
```dart
// Replace with your machine's IP address
// Find it: Windows (ipconfig) or Mac/Linux (ifconfig)
static const String baseUrl = 'http://192.168.1.100:3000/api/v1';
static const bool isDemo = false;
```

**Option 4: iOS Simulator**
```dart
static const String baseUrl = 'http://localhost:3000/api/v1';
static const bool isDemo = false;
```

**Option 5: Docker Network**
```dart
static const String baseUrl = 'http://gateway:3000/api/v1';
static const bool isDemo = false;
```

---

## 🧪 Testing & Debugging

### Step 1: Enable Network Logging
```dart
// In app_config.dart - already enabled by default
static const bool debugNetworkLogging = true;
```

This logs all network requests to console:
```
[AuthAPI] Sending OTP to http://localhost:3000/api/v1/auth/send-otp
[AuthAPI] Phone: 09121234567
[AuthAPI] Send OTP Response: 201 - {...}
```

### Step 2: Check Console Logs
When you click "Send OTP", watch the console for:
- ✅ `[AuthAPI] Sending OTP to ...` - Request was made
- ✅ `[AuthAPI] Send OTP Response: 201` - Success
- ❌ `[AuthAPI] Send OTP Error: ...` - Failed

### Step 3: Test with Demo Mode First
```dart
static const bool isDemo = true;  // Use mock data
```

This works without any backend:
- Enter phone: `09121234567`
- Click "Send OTP"
- Should instantly navigate to OTP page
- Then enter OTP (any 5-6 digits in demo)

### Step 4: Enable Dio Logging
The `dio_client.dart` already includes LogInterceptor. Check:
```
[DIO] Request: POST /api/v1/auth/send-otp
[DIO] Request Headers: {...}
[DIO] Request Body: {phone: 09121234567}
[DIO] Response: 201
[DIO] Response Body: {...}
```

---

## 🔍 Troubleshooting Network Tab Issue

### "Request doesn't appear in browser network tab"

**Possible Causes:**

1. **Wrong URL** - App is trying to reach wrong address
   - Solution: Check console logs to see the actual URL being called

2. **Device can't reach backend**
   - Android emulator: Use `10.0.2.2` instead of `localhost`
   - Physical device: Use your machine's IP, not `localhost`
   - Solution: Update `baseUrl` in app_config.dart

3. **Backend not running**
   - Check: `docker-compose -f docker-compose.local.yml ps`
   - Should show `hamyar-gateway` running
   - Solution: Start backend first

4. **Firewall blocking**
   - Check if port 3000 is open
   - Try: `curl http://localhost:3000/api/v1/health`
   - Solution: Allow app/port through firewall

5. **Network error before reaching server**
   - Connection timeout happens immediately
   - Solution: Check `[AuthAPI]` logs for the exact error

---

## 📝 Complete Testing Checklist

### Test 1: Demo Mode (No Backend Needed)
```
1. Set isDemo = true
2. Set debugNetworkLogging = true
3. Run: flutter run -d chrome
4. Enter phone: 09121234567
5. Click "Send OTP"
   Expected: Instant redirect to OTP page
6. Enter OTP: (any 5-6 digits, e.g., 123456)
7. Click "Verify"
   Expected: Redirect to /home
```

### Test 2: Real Backend (Local)
```
1. Start backend:
   docker-compose -f docker-compose.local.yml up -d
   cd backend && npm run migration:run

2. Set isDemo = false
3. Set debugNetworkLogging = true
4. Set baseUrl = 'http://localhost:3000/api/v1'

5. Run: flutter run -d chrome

6. Check console logs for:
   [AuthAPI] Sending OTP to http://localhost:3000/api/v1/auth/send-otp

7. Enter phone: 09121234567
8. Click "Send OTP"
   Expected: Console shows response, redirects to OTP page

9. Enter OTP: (check backend logs for the code sent)
10. Click "Verify"
    Expected: Redirect to /home

11. Check browser Network tab:
    Should see POST to /api/v1/auth/send-otp
    Status: 201 or 200
```

### Test 3: Android Emulator
```
1. Set baseUrl = 'http://10.0.2.2:3000/api/v1'
   (Android emulator's special IP for localhost)

2. Run: flutter run -d emulator-5554

3. Follow Test 2 steps
```

### Test 4: Physical Device
```
1. Find your machine's IP:
   Windows: ipconfig (look for IPv4 Address)
   Mac/Linux: ifconfig (look for inet)

2. Set baseUrl = 'http://192.168.x.x:3000/api/v1'
   (Replace with your actual IP)

3. Ensure device is on same WiFi as backend

4. Run: flutter run -d <device_id>

5. Follow Test 2 steps
```

---

## 🐛 Debug Network Issues

### Issue: "Timeout error immediately"

**Causes:**
1. Backend not running
2. Wrong IP/URL
3. Firewall blocking
4. Device can't reach backend

**Debug Steps:**
```bash
# 1. Check backend is running
docker-compose -f docker-compose.local.yml ps

# 2. Check API is responding
curl http://localhost:3000/api/v1/health

# 3. From Android emulator, test gateway IP
adb shell curl http://10.0.2.2:3000/api/v1/health

# 4. Check firewall (macOS)
sudo pfctl -sr | grep 3000
```

**Solution:**
- Update baseUrl to correct address
- Start backend if not running
- Check firewall/network access

### Issue: "Unknown error in OTP verification"

**Causes:**
1. OTP code wrong
2. OTP expired
3. Backend error
4. Network issue

**Debug Steps:**
1. Check console logs for exact error
2. Check backend logs: `docker-compose logs gateway`
3. Verify OTP code (check backend logs or test with `123456` in demo)

### Issue: "No request appears in Network tab"

**Causes:**
1. Request is being made to different URL
2. Error happens before HTTP request
3. CORS issue (unlikely for localhost)

**Debug Steps:**
```dart
// Check what URL is actually being used
// Look at console logs: [AuthAPI] Sending OTP to ...

// If URL is wrong, update app_config.dart
// If URL is correct, check firewall/network
```

---

## 📱 Platform-Specific URLs

### Web (Chrome/Firefox)
```dart
static const String baseUrl = 'http://localhost:3000/api/v1';
```

### Android Emulator
```dart
// Can't access localhost - use special Android IP
static const String baseUrl = 'http://10.0.2.2:3000/api/v1';
```

### iOS Simulator
```dart
// Can access localhost normally
static const String baseUrl = 'http://localhost:3000/api/v1';
```

### Android Device (Same WiFi)
```dart
// Use your machine's IP address
static const String baseUrl = 'http://192.168.1.100:3000/api/v1';
```

### Find Your Machine's IP

**Windows:**
```bash
ipconfig
# Look for IPv4 Address under your WiFi adapter
```

**macOS/Linux:**
```bash
ifconfig
# Look for inet address (not 127.0.0.1)
```

---

## ✅ Verification Checklist

- [ ] Backend running: `docker-compose ps`
- [ ] Backend responding: `curl http://localhost:3000/api/v1/health`
- [ ] baseUrl configured correctly for your platform
- [ ] debugNetworkLogging enabled to see logs
- [ ] Demo mode works (test with isDemo = true)
- [ ] Real backend works (test with isDemo = false)
- [ ] Network tab shows request (Chrome DevTools)
- [ ] Console shows [AuthAPI] logs
- [ ] No timeout errors
- [ ] OTP sent successfully
- [ ] OTP verification succeeds

---

## 🎯 Final Test Flow

1. **Start with demo mode**
   ```dart
   isDemo = true
   debugNetworkLogging = true
   ```
   Test if login flow works without network.

2. **Switch to real backend**
   ```dart
   isDemo = false
   baseUrl = 'http://localhost:3000/api/v1' // Adjust for your platform
   debugNetworkLogging = true
   ```
   Test with actual backend.

3. **Check logs**
   - Console should show `[AuthAPI]` messages
   - Browser DevTools Network tab should show the request

4. **If still failing**
   - Check backend is running
   - Verify correct baseUrl
   - Check firewall
   - Look at backend logs: `docker-compose logs gateway`

---

## 📞 Still Not Working?

Check these in order:

1. **Console logs** - [AuthAPI] messages show what URL is being called
2. **Backend status** - `docker-compose -f docker-compose.local.yml ps`
3. **Backend health** - `curl http://localhost:3000/api/v1/health`
4. **baseUrl config** - Matches your platform (localhost vs 10.0.2.2 vs IP)
5. **Firewall** - Port 3000 is accessible
6. **Network** - Device can reach backend
7. **Backend logs** - `docker-compose logs gateway | tail -50`

---

## 🚀 Ready to Test!

Files updated:
- ✅ `mobile/lib/features/auth/presentation/pages/otp_page.dart` (NEW)
- ✅ `mobile/lib/features/auth/presentation/providers/otp_verification_provider.dart` (NEW)
- ✅ `mobile/lib/core/router/app_router.dart` (FIXED)
- ✅ `mobile/lib/core/config/app_config.dart` (ENHANCED)
- ✅ `mobile/lib/features/auth/data/auth_api.dart` (ADDED LOGGING)

All issues should be fixed. Start testing!
