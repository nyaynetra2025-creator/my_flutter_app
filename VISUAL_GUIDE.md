# 📱 Visual Guide - Email OTP System

## 🎯 Complete User Journey

```
┌─────────────────────────────────────────────────────────────────┐
│                     SIGNUP FLOW                                 │
└─────────────────────────────────────────────────────────────────┘

Step 1: User Opens App
┌──────────────────┐
│   📱 Welcome     │
│                  │
│   [Sign Up]      │  ← User clicks
│   [Login]        │
└──────────────────┘

Step 2: Enter Details
┌──────────────────┐
│  Create Account  │
│                  │
│  Email:          │
│  ┌────────────┐  │
│  │user@ex.com │  │  ← User enters email
│  └────────────┘  │
│                  │
│  Password:       │
│  ┌────────────┐  │
│  │••••••••••  │  │  ← User enters password
│  └────────────┘  │
│                  │
│  [Create Account]│  ← User clicks
└──────────────────┘

Step 3: Processing
┌──────────────────┐
│  Creating...     │
│                  │
│      ⏳          │  ← Loading spinner
│                  │
│  Sending code... │
└──────────────────┘

Step 4: Email Sent
┌──────────────────────────────────┐
│  📧 Gmail Inbox                  │
├──────────────────────────────────┤
│  From: NyayNetra                 │
│  Subject: Your Verification Code │
│                                  │
│  ┌────────────────────────────┐ │
│  │  🔐 NyayNetra              │ │
│  │                            │ │
│  │  Your Verification Code    │ │
│  │                            │ │
│  │    1  2  3  4  5  6        │ │  ← 6-digit code
│  │                            │ │
│  │  Expires in 10 minutes     │ │
│  └────────────────────────────┘ │
└──────────────────────────────────┘

Step 5: Enter OTP
┌──────────────────┐
│  Verify Email    │
│                  │
│  Code sent to:   │
│  user@ex.com     │
│                  │
│  ┌─┐┌─┐┌─┐┌─┐┌─┐┌─┐
│  │1││2││3││4││5││6│  ← User enters digits
│  └─┘└─┘└─┘└─┘└─┘└─┘
│                  │
│  [Verify Code]   │
│                  │
│  Resend code     │  ← Available after 60s
└──────────────────┘

Step 6: Verifying
┌──────────────────┐
│  Verifying...    │
│                  │
│      ⏳          │  ← Checking with Firestore
│                  │
└──────────────────┘

Step 7: Success!
┌──────────────────┐
│      ✅          │
│                  │
│  Email Verified! │
│                  │
│  Redirecting...  │
└──────────────────┘

Step 8: Home Screen
┌──────────────────┐
│  🏠 NyayNetra    │
│                  │
│  Welcome!        │
│                  │
│  [Features...]   │
└──────────────────┘
```

---

## 🔄 Behind the Scenes

```
┌─────────────────────────────────────────────────────────────────┐
│                   TECHNICAL FLOW                                │
└─────────────────────────────────────────────────────────────────┘

User Action          →  App Logic           →  Backend
─────────────────────────────────────────────────────────────────

1. Click "Sign Up"
                     →  Navigate to
                        SignupScreen

2. Enter email/pass
   Click "Create"
                     →  Validate inputs
                     →  Call Firebase Auth
                                           →  Create user account

3. Account created
                     →  Generate OTP
                        (Random 6 digits)
                     →  Store in Firestore
                                           →  Save to database:
                                              {
                                                otp: "123456",
                                                expiresAt: +10min,
                                                verified: false
                                              }

4. OTP stored
                     →  Send email via
                        Gmail SMTP
                                           →  Email delivered
                                              to user's inbox

5. Email received
   User opens email
   Sees: 123456

6. User enters OTP
   in app
                     →  Collect 6 digits
                     →  Call verifyOTP()
                                           →  Query Firestore
                                           →  Check:
                                              - OTP matches?
                                              - Not expired?
                                              - Not used?

7. OTP valid
                     →  Mark as verified
                     →  Delete OTP doc
                                           →  Update Firestore
                                           →  Remove document

8. Verification done
                     →  Reload user
                     →  Navigate to home
                                           →  User authenticated
```

---

## 🎨 UI Components

```
┌─────────────────────────────────────────────────────────────────┐
│                   OTP INPUT SCREEN                              │
└─────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────┐
│  ← Back                                                        │  ← Back button
├────────────────────────────────────────────────────────────────┤
│                                                                │
│                        ┌─────────┐                             │
│                        │   📧    │                             │  ← Email icon
│                        └─────────┘                             │
│                                                                │
│                   Verify Your Email                            │  ← Title
│                                                                │
│              We sent a 6-digit code to                         │  ← Description
│                  user@example.com                              │  ← User's email
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                                                          │ │
│  │  ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐                  │ │
│  │  │ 1 │ │ 2 │ │ 3 │ │ 4 │ │ 5 │ │ 6 │  ← OTP boxes     │ │
│  │  └───┘ └───┘ └───┘ └───┘ └───┘ └───┘                  │ │
│  │                                                          │ │
│  │  ┌────────────────────────────────────────────────┐    │ │
│  │  │  ⚠️ Invalid or expired code                    │    │ │  ← Error (if any)
│  │  └────────────────────────────────────────────────┘    │ │
│  │                                                          │ │
│  │  ┌────────────────────────────────────────────────┐    │ │
│  │  │           Verify Code                          │    │ │  ← Verify button
│  │  └────────────────────────────────────────────────┘    │ │
│  │                                                          │ │
│  │              Resend code in 45s                         │ │  ← Resend (countdown)
│  │                                                          │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                │
└────────────────────────────────────────────────────────────────┘

Features:
✅ Auto-focus next box on input
✅ Auto-backspace to previous box
✅ Auto-verify when 6th digit entered
✅ Visual feedback (blue border when filled)
✅ Error display with icon
✅ Loading spinner during verification
✅ Resend with countdown timer
✅ Beautiful glassmorphism design
```

---

## 📧 Email Template

```
┌─────────────────────────────────────────────────────────────────┐
│                     EMAIL PREVIEW                               │
└─────────────────────────────────────────────────────────────────┘

From: NyayNetra <nyaynetra2025@gmail.com>
To: user@example.com
Subject: Your NyayNetra Verification Code

┌───────────────────────────────────────────────────────────────┐
│                                                               │
│  ╔═══════════════════════════════════════════════════════╗   │
│  ║                                                       ║   │
│  ║              🔐 NyayNetra                            ║   │  ← Header (blue gradient)
│  ║                                                       ║   │
│  ╚═══════════════════════════════════════════════════════╝   │
│                                                               │
│                                                               │
│              Welcome to NyayNetra!                            │
│                                                               │
│      Use the verification code below to complete             │
│              your registration:                               │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐     │
│  │                                                     │     │
│  │         Your Verification Code                      │     │
│  │                                                     │     │
│  │              ┌─────────────────┐                    │     │
│  │              │  1 2 3 4 5 6    │  ← Large code      │     │
│  │              └─────────────────┘                    │     │
│  │                                                     │     │
│  └─────────────────────────────────────────────────────┘     │
│                                                               │
│         This code will expire in 10 minutes.                 │
│                                                               │
│                                                               │
│  ─────────────────────────────────────────────────────────   │
│                                                               │
│  ⚠️ If you didn't request this code, please ignore           │
│     this email.                                               │
│                                                               │
│  Never share this code with anyone.                           │
│                                                               │
│  ─────────────────────────────────────────────────────────   │
│                                                               │
│         © 2025 NyayNetra. All rights reserved.               │
│                                                               │
└───────────────────────────────────────────────────────────────┘

Design Features:
✅ Professional gradient header
✅ Clear, large 6-digit code
✅ Expiration warning
✅ Security notice
✅ Responsive design
✅ Mobile-friendly
✅ Beautiful typography
```

---

## 🔐 Firestore Structure

```
┌─────────────────────────────────────────────────────────────────┐
│                   FIRESTORE DATABASE                            │
└─────────────────────────────────────────────────────────────────┘

nyaynetra-2cce2 (Project)
└── (default) (Database)
    └── otp_verifications (Collection)
        ├── user1@example.com (Document)
        │   ├── otp: "123456"
        │   ├── createdAt: Timestamp(2025-01-15 10:30:00)
        │   ├── expiresAt: 1736937000000
        │   └── verified: false
        │
        ├── user2@example.com (Document)
        │   ├── otp: "789012"
        │   ├── createdAt: Timestamp(2025-01-15 10:35:00)
        │   ├── expiresAt: 1736937300000
        │   └── verified: false
        │
        └── user3@example.com (Document)
            ├── otp: "345678"
            ├── createdAt: Timestamp(2025-01-15 10:40:00)
            ├── expiresAt: 1736937600000
            └── verified: true  ← Will be deleted soon

Lifecycle:
1. Created when OTP is generated
2. Updated when user verifies (verified: true)
3. Deleted after successful verification
4. Auto-expires after 10 minutes (checked in app)
```

---

## ⚙️ Setup Checklist

```
┌─────────────────────────────────────────────────────────────────┐
│                   SETUP STEPS                                   │
└─────────────────────────────────────────────────────────────────┘

□ Step 1: Enable Firestore
  ├─ Go to Firebase Console
  ├─ Click "Firestore Database"
  ├─ Click "Create Database"
  ├─ Choose "Production mode"
  ├─ Select location: "asia-south1"
  └─ Click "Enable"

□ Step 2: Set Security Rules
  ├─ Go to "Rules" tab
  ├─ Paste the security rules
  └─ Click "Publish"

□ Step 3: Gmail App Password
  ├─ Enable 2-Step Verification
  ├─ Go to App Passwords
  ├─ Create password for "Mail"
  ├─ Copy 16-character password
  └─ Update otp_service.dart

□ Step 4: Test
  ├─ Run: flutter clean
  ├─ Run: flutter pub get
  ├─ Run: flutter run
  ├─ Sign up with your email
  ├─ Check email for OTP
  ├─ Enter OTP in app
  └─ Verify success!

Status: ⏳ Waiting for setup
```

---

## 🎯 Quick Reference

```
┌─────────────────────────────────────────────────────────────────┐
│                   KEY INFORMATION                               │
└─────────────────────────────────────────────────────────────────┘

Firebase Project:
  • Project ID: nyaynetra-2cce2
  • Project Number: 686675626563
  • Package Name: com.nyaynetra.app

OTP Settings:
  • Length: 6 digits
  • Type: Numeric only
  • Expiration: 10 minutes
  • Resend Cooldown: 60 seconds
  • Storage: Firestore
  • Delivery: Gmail SMTP

Email Settings:
  • Sender: nyaynetra2025@gmail.com
  • Format: HTML
  • Subject: "Your NyayNetra Verification Code"

Files to Configure:
  • lib/services/otp_service.dart (Line 26)
    → Add Gmail App Password

Firebase Console Links:
  • Firestore: https://console.firebase.google.com/project/nyaynetra-2cce2/firestore
  • Authentication: https://console.firebase.google.com/project/nyaynetra-2cce2/authentication

Gmail Setup:
  • Security: https://myaccount.google.com/security
  • App Passwords: https://myaccount.google.com/apppasswords
```

---

## 🚀 Ready to Launch!

```
┌─────────────────────────────────────────────────────────────────┐
│                   LAUNCH SEQUENCE                               │
└─────────────────────────────────────────────────────────────────┘

1. Complete Setup (3 steps above)
   ↓
2. Run: flutter clean
   ↓
3. Run: flutter pub get
   ↓
4. Run: flutter run
   ↓
5. Test signup with your email
   ↓
6. Check email for OTP
   ↓
7. Enter OTP in app
   ↓
8. Success! 🎉

Your app is now ready with professional email OTP verification!
```

---

**Need help? Check these files:**
- `QUICK_START.md` - 3-step setup guide
- `OTP_SETUP_GUIDE.md` - Detailed instructions
- `OTP_IMPLEMENTATION_SUMMARY.md` - Technical details