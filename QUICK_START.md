# 🚀 Quick Start - Email OTP System

## ⚡ 3 Steps to Get Started

### 1️⃣ Enable Firestore (2 minutes)
```
1. Open: https://console.firebase.google.com/project/nyaynetra-2cce2/firestore
2. Click "Create Database"
3. Choose "Production mode"
4. Select location: "asia-south1 (Mumbai)"
5. Click "Enable"
```

### 2️⃣ Set Firestore Rules (1 minute)
Go to **Rules** tab and paste:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /otp_verifications/{email} {
      allow read, write: if request.auth != null;
      allow create: if true;
    }
  }
}
```
Click **"Publish"**

### 3️⃣ Setup Gmail App Password (3 minutes)
```
1. Go to: https://myaccount.google.com/security
2. Enable "2-Step Verification"
3. Go to: https://myaccount.google.com/apppasswords
4. Create app password for "Mail"
5. Copy the 16-character password (remove spaces!)
6. Open: lib/services/otp_service.dart
7. Line 26: Replace 'YOUR_APP_PASSWORD' with your password
```

Example:
```dart
// Before:
final smtpServer = gmail('nyaynetra2025@gmail.com', 'YOUR_APP_PASSWORD');

// After:
final smtpServer = gmail('nyaynetra2025@gmail.com', 'abcdefghijklmnop');
```

---

## ✅ Test It!

```bash
flutter clean
flutter pub get
flutter run
```

1. **Sign up** with your email
2. **Check email** for 6-digit code
3. **Enter code** in app
4. **Success!** 🎉

---

## 📧 What the Email Looks Like

```
┌─────────────────────────────────┐
│      🔐 NyayNetra               │
├─────────────────────────────────┤
│                                 │
│  Welcome to NyayNetra!          │
│                                 │
│  Your Verification Code         │
│                                 │
│      ┌─────────────┐            │
│      │  1 2 3 4 5 6 │           │
│      └─────────────┘            │
│                                 │
│  Expires in 10 minutes          │
│                                 │
└─────────────────────────────────┘
```

---

## 🎯 Features

✅ 6-digit numeric OTP  
✅ Beautiful HTML email  
✅ 10-minute expiration  
✅ Resend with 60s cooldown  
✅ Auto-verify on 6th digit  
✅ Secure Firestore storage  
✅ One-time use codes  

---

## 🐛 Common Issues

### "Failed to send email"
→ Check Gmail App Password is correct (no spaces!)

### "Invalid or expired code"
→ Click "Resend Code" to get new OTP

### "Permission denied"
→ Make sure Firestore rules are published

---

## 📱 User Flow

```
Signup → OTP Email → Enter 6 Digits → Verified → Home Screen
  ↓         ↓            ↓              ↓          ↓
 2s        5s           10s            1s         ✅
```

---

**Need help? Check OTP_SETUP_GUIDE.md for detailed instructions!**