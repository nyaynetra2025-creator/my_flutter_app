import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:email_validator/email_validator.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class OtpService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Generate a 6-digit OTP
  static String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Validate email format
  static bool _isValidEmail(String email) {
    return EmailValidator.validate(email);
  }

  /// Send OTP via email using Gmail SMTP
  static Future<bool> sendOTPEmail({
    required String email,
    required String otp,
  }) async {
    try {
      // Validate email format
      if (!_isValidEmail(email)) {
        print('Invalid email format: $email');
        return false;
      }
      // Gmail SMTP configuration
      // TODO: Replace with your actual Gmail credentials
      final smtpServer = gmail('nyaynetra2025@gmail.com', 'fhxfcvxgexffivjp');

      // Create email message
      final message = Message()
        ..from = Address('nyaynetra2025@gmail.com', 'NyayNetra')
        ..recipients.add(email)
        ..subject = 'Your NyayNetra Verification Code'
        ..html = '''
<!DOCTYPE html>
<html>
<head>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
      background-color: #f5f5f7;
      margin: 0;
      padding: 20px;
    }
    .container {
      max-width: 600px;
      margin: 0 auto;
      background-color: white;
      border-radius: 16px;
      overflow: hidden;
      box-shadow: 0 4px 12px rgba(0,0,0,0.1);
    }
    .header {
      background: linear-gradient(135deg, #007AFF 0%, #0051D5 100%);
      padding: 40px 20px;
      text-align: center;
    }
    .header h1 {
      color: white;
      margin: 0;
      font-size: 28px;
      font-weight: 600;
    }
    .content {
      padding: 40px 30px;
      text-align: center;
    }
    .otp-box {
      background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%);
      border: 2px solid #007AFF;
      border-radius: 12px;
      padding: 30px;
      margin: 30px 0;
    }
    .otp-code {
      font-size: 48px;
      font-weight: 700;
      color: #007AFF;
      letter-spacing: 8px;
      margin: 10px 0;
    }
    .message {
      color: #333;
      font-size: 16px;
      line-height: 1.6;
      margin: 20px 0;
    }
    .warning {
      color: #666;
      font-size: 14px;
      margin-top: 30px;
      padding-top: 20px;
      border-top: 1px solid #e5e5e5;
    }
    .footer {
      background-color: #f9f9f9;
      padding: 20px;
      text-align: center;
      color: #666;
      font-size: 12px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🔐 NyayNetra</h1>
    </div>
    <div class="content">
      <p class="message">
        <strong>Welcome to NyayNetra!</strong><br>
        Use the verification code below to complete your registration:
      </p>
      <div class="otp-box">
        <div style="color: #666; font-size: 14px; margin-bottom: 10px;">Your Verification Code</div>
        <div class="otp-code">$otp</div>
      </div>
      <p class="message">
        This code will expire in <strong>10 minutes</strong>.
      </p>
      <p class="warning">
        ⚠️ If you didn't request this code, please ignore this email.<br>
        Never share this code with anyone.
      </p>
    </div>
    <div class="footer">
      © 2025 NyayNetra. All rights reserved.
    </div>
  </div>
</body>
</html>
''';

      // Send email
      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending OTP email: $e');
      return false;
    }
  }

  /// Store OTP in Firestore with expiration
  static Future<void> storeOTP({
    required String email,
    required String otp,
  }) async {
    try {
      await _firestore.collection('otp_verifications').doc(email).set({
        'otp': otp,
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt':
            DateTime.now().add(Duration(minutes: 10)).millisecondsSinceEpoch,
        'verified': false,
      });
    } catch (e) {
      print('Error storing OTP: $e');
      rethrow;
    }
  }

  /// Verify OTP
  static Future<bool> verifyOTP({
    required String email,
    required String enteredOTP,
  }) async {
    try {
      final doc =
          await _firestore.collection('otp_verifications').doc(email).get();

      if (!doc.exists) {
        return false;
      }

      final data = doc.data()!;
      final storedOTP = data['otp'] as String;
      final expiresAt = data['expiresAt'] as int;
      final verified = data['verified'] as bool;

      // Check if already verified
      if (verified) {
        return false;
      }

      // Check if expired
      if (DateTime.now().millisecondsSinceEpoch > expiresAt) {
        return false;
      }

      // Check if OTP matches
      if (storedOTP == enteredOTP) {
        // Mark as verified
        await _firestore.collection('otp_verifications').doc(email).update({
          'verified': true,
        });
        return true;
      }

      return false;
    } catch (e) {
      print('Error verifying OTP: $e');
      return false;
    }
  }

  /// Delete OTP after successful verification
  static Future<void> deleteOTP(String email) async {
    try {
      await _firestore.collection('otp_verifications').doc(email).delete();
    } catch (e) {
      print('Error deleting OTP: $e');
    }
  }
}
