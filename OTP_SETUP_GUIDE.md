# 🔐 Email OTP Setup Guide for NyayNetra

## ✅ What's Been Implemented

Your app now has a **6-digit numeric OTP system** that sends verification codes via email!

### How It Works:
1. **User signs up** → 6-digit OTP generated
2. **OTP sent to email** → Beautiful HTML email with code
3. **OTP stored in Firestore** → Expires in 10 minutes
4. **User enters OTP** → 6 input boxes in the app
5. **OTP verified** → User can access the app

---

## 🚀 Setup Steps (IMPORTANT!)

### Step 1: Enable Firestore in Firebase Console

1. Go to: https://console.firebase.google.com/project/nyaynetra-2cce2/firestore
2. Click **"Create Database"**
3. Choose **"Start in production mode"** (we'll add rules next)
4. Select location: **asia-south1 (Mumbai)** or closest to you
5. Click **"Enable"**

### Step 2: Configure Firestore Security Rules

After creating the database, go to the **Rules** tab and paste this:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // OTP verification collection
    match /otp_verifications/{email} {
      // Allow read/write for authenticated users only
      allow read, write: if request.auth != null;
      
      // Allow creation for anyone (for signup)
      allow create: if true;
    }
  }
}
```

Click **"Publish"** to save the rules.

---

### Step 3: Setup Gmail App Password for Sending Emails

#### Option A: Using Gmail (Recommended for Testing)

1. **Enable 2-Step Verification** on your Gmail account:
   - Go to: https://myaccount.google.com/security
   - Enable "2-Step Verification"

2. **Create App Password**:
   - Go to: https://myaccount.google.com/apppasswords
   - Select "Mail" and "Other (Custom name)"
   - Name it: "NyayNetra App"
   - Click **"Generate"**
   - Copy the 16-character password (e.g., `abcd efgh ijkl mnop`)

3. **Update the code**:
   - Open: `lib/services/otp_service.dart`
   - Find line 26: `final smtpServer = gmail('nyaynetra2025@gmail.com', 'YOUR_APP_PASSWORD');`
   - Replace `'YOUR_APP_PASSWORD'` with your app password:
   ```dart
   final smtpServer = gmail('nyaynetra2025@gmail.com', 'abcdefghijklmnop');
   ```
   - **Remove spaces** from the app password!

#### Option B: Using Custom SMTP (Production)

If you want to use a custom email service (like SendGrid, Mailgun, etc.):

1. Sign up for an email service
2. Get SMTP credentials
3. Update `otp_service.dart`:

```dart
final smtpServer = SmtpServer(
  'smtp.yourdomain.com',
  port: 587,
  username: 'your-email@yourdomain.com',
  password: 'your-password',
  ssl: false,
  allowInsecure: false,
);
```

---

### Step 4: Test the App

1. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Test signup flow**:
   - Create a new account with your email
   - Check your email for the 6-digit OTP
   - Enter the OTP in the app
   - You should be redirected to home screen

3. **Test login flow**:
   - Logout and login again
   - If email not verified, new OTP will be sent
   - Enter OTP to verify

---

## 🎨 Features Implemented

### ✅ Beautiful OTP Email
- Professional HTML design
- Large, easy-to-read 6-digit code
- 10-minute expiration notice
- Security warnings

### ✅ Smart OTP Input
- 6 separate input boxes
- Auto-focus next box on input
- Auto-verify when all 6 digits entered
- Clear all on error

### ✅ Resend Functionality
- Resend button with 60-second cooldown
- Generates new OTP each time
- Updates Firestore automatically

### ✅ Security Features
- OTP expires in 10 minutes
- One-time use (marked as verified after use)
- Stored securely in Firestore
- Deleted after successful verification

---

## 🔧 Troubleshooting

### Issue: "Failed to send verification email"

**Solution 1**: Check Gmail App Password
- Make sure you created an app password (not your regular Gmail password)
- Remove all spaces from the app password
- Update `otp_service.dart` with correct credentials

**Solution 2**: Check Gmail Security
- Enable "Less secure app access" (if using old Gmail)
- Or use App Password (recommended)

### Issue: "Invalid or expired code"

**Possible causes**:
- OTP expired (10 minutes)
- OTP already used
- Wrong code entered
- Firestore not enabled

**Solution**: Click "Resend Code" to get a new OTP

### Issue: Firestore permission denied

**Solution**: 
- Make sure Firestore is enabled
- Check security rules are published
- User must be authenticated (signed up)

---

## 📱 User Experience Flow

### Signup:
```
1. User enters email & password
2. Account created in Firebase Auth
3. 6-digit OTP generated (e.g., 123456)
4. OTP stored in Firestore with 10-min expiry
5. Beautiful email sent with OTP
6. User redirected to OTP screen
7. User enters 6 digits
8. App verifies with Firestore
9. User redirected to home screen
```

### Login (Unverified Email):
```
1. User enters credentials
2. Firebase Auth signs in
3. App checks emailVerified = false
4. New OTP generated & sent
5. User redirected to OTP screen
6. User enters OTP
7. Email marked as verified
8. User redirected to home screen
```

---

## 🔐 Security Best Practices

### For Production:

1. **Never commit credentials**:
   - Move email credentials to environment variables
   - Use Flutter's `--dart-define` for secrets
   - Or use Firebase Remote Config

2. **Rate limiting**:
   - Add Firestore rules to limit OTP requests
   - Prevent spam/abuse

3. **Use professional email service**:
   - Gmail is fine for testing
   - Use SendGrid/Mailgun for production
   - Better deliverability and analytics

4. **Monitor Firestore usage**:
   - Set up billing alerts
   - Clean up expired OTPs regularly

---

## 📊 Firestore Structure

Your OTPs are stored like this:

```
otp_verifications (collection)
  └── user@example.com (document)
      ├── otp: "123456"
      ├── createdAt: Timestamp
      ├── expiresAt: 1234567890
      └── verified: false
```

After verification, the document is deleted.

---

## 🎯 Next Steps

1. ✅ Enable Firestore in Firebase Console
2. ✅ Set up Firestore security rules
3. ✅ Create Gmail App Password
4. ✅ Update `otp_service.dart` with credentials
5. ✅ Test signup and login flows
6. ✅ Check email delivery
7. ✅ Test OTP verification

---

## 💡 Tips

- **Test with your own email first** to see the OTP email design
- **Check spam folder** if email doesn't arrive
- **OTP expires in 10 minutes** - use resend if needed
- **Each OTP is single-use** - can't reuse the same code
- **Cooldown is 60 seconds** between resend requests

---

## 📞 Support

If you encounter issues:
1. Check Firebase Console for errors
2. Check Flutter console for error messages
3. Verify Firestore is enabled and rules are set
4. Verify Gmail App Password is correct
5. Test with a real device (not just emulator)

---

**Your NyayNetra app now has professional email OTP verification! 🎉**