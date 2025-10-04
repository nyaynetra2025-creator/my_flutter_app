import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nyaynetra/services/otp_service.dart';
import 'package:nyaynetra/screens/home_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final bool isFromLogin;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.isFromLogin = false,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with TickerProviderStateMixin {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _isResending = false;
  String _errorMessage = '';
  int _resendCooldown = 0;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    _shakeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _shakeController.reverse();
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _shakeController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    setState(() => _resendCooldown = 60);
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _resendCooldown--);
        return _resendCooldown > 0;
      }
      return false;
    });
  }

  Future<void> _resendOTP() async {
    if (_resendCooldown > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = '';
    });

    try {
      // Generate new OTP
      final otp = OtpService.generateOTP();

      // Store new OTP
      await OtpService.storeOTP(email: widget.email, otp: otp);

      // Send email
      final sent = await OtpService.sendOTPEmail(email: widget.email, otp: otp);

      if (sent) {
        _startResendCooldown();
        if (mounted) {
          _showMessage('Verification code sent successfully!', isError: false);
        }
      } else {
        setState(
            () => _errorMessage = 'Failed to send code. Please try again.');
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error sending code: ${e.toString()}');
    } finally {
      setState(() => _isResending = false);
    }
  }

  Future<void> _verifyOTP() async {
    // Get entered OTP
    final enteredOTP = _otpControllers.map((c) => c.text).join();

    if (enteredOTP.length != 6) {
      setState(() => _errorMessage = 'Please enter all 6 digits');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Verify OTP with Firestore
      final isValid = await OtpService.verifyOTP(
        email: widget.email,
        enteredOTP: enteredOTP,
      );

      if (!isValid) {
        setState(() {
          _errorMessage = 'Invalid or expired code. Please try again.';
          _isLoading = false;
        });
        // Trigger shake animation
        _shakeController.forward(from: 0.0);
        // Clear OTP fields
        for (var controller in _otpControllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
        return;
      }

      // OTP is valid - mark email as verified in Firebase Auth
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Force reload user to update emailVerified status
        await user.reload();

        // Delete OTP from Firestore
        await OtpService.deleteOTP(widget.email);

        if (mounted) {
          _showMessage('Email verified successfully!', isError: false);

          // Navigate to home screen
          await Future.delayed(const Duration(milliseconds: 500));
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verification failed. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _showMessage(String message, {required bool isError}) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(isError ? 'Error' : 'Success'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1565C0).withOpacity(0.05),
                  const Color(0xFF1976D2).withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF2196F3).withOpacity(0.1),
                    const Color(0xFF64B5F6).withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(120),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF42A5F5).withOpacity(0.1),
                    const Color(0xFF90CAF9).withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(90),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          CupertinoIcons.back,
                          color: Color(0xFF007AFF),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Email icon
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
                              ),
                              borderRadius: BorderRadius.circular(50),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF007AFF).withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              CupertinoIcons.mail_solid,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Verify Your Email',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: const Color(0xFF0A0A0C),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'We sent a 6-digit code to',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF8E8E93),
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.email,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF007AFF),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 32),
                          // OTP Input boxes
                          ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Container(
                                width: double.infinity,
                                constraints:
                                    const BoxConstraints(maxWidth: 520),
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    // OTP input fields
                                    AnimatedBuilder(
                                      animation: _shakeAnimation,
                                      builder: (context, child) {
                                        return Transform.translate(
                                          offset:
                                              Offset(_shakeAnimation.value, 0),
                                          child: child,
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: List.generate(6, (index) {
                                          return SizedBox(
                                            width: 45,
                                            height: 55,
                                            child: CupertinoTextField(
                                              controller:
                                                  _otpControllers[index],
                                              focusNode: _focusNodes[index],
                                              enabled: !_isLoading,
                                              textAlign: TextAlign.center,
                                              keyboardType:
                                                  TextInputType.number,
                                              maxLength: 1,
                                              style: const TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF007AFF),
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: _otpControllers[index]
                                                          .text
                                                          .isNotEmpty
                                                      ? const Color(0xFF007AFF)
                                                      : const Color(0xFFE5E5EA),
                                                  width: 2,
                                                ),
                                              ),
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              onChanged: (value) {
                                                if (value.isNotEmpty) {
                                                  // Move to next field
                                                  if (index < 5) {
                                                    _focusNodes[index + 1]
                                                        .requestFocus();
                                                  } else {
                                                    // Last field - auto verify
                                                    _focusNodes[index]
                                                        .unfocus();
                                                    _verifyOTP();
                                                  }
                                                } else if (value.isEmpty &&
                                                    index > 0) {
                                                  // Move to previous field on backspace
                                                  _focusNodes[index - 1]
                                                      .requestFocus();
                                                }
                                                setState(() {});
                                              },
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    // Error message
                                    if (_errorMessage.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF3B30)
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              CupertinoIcons
                                                  .exclamationmark_circle_fill,
                                              color: Color(0xFFFF3B30),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _errorMessage,
                                                style: const TextStyle(
                                                  color: Color(0xFFFF3B30),
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    if (_errorMessage.isNotEmpty)
                                      const SizedBox(height: 16),
                                    // Verify button
                                    SizedBox(
                                      width: double.infinity,
                                      child: CupertinoButton(
                                        onPressed:
                                            _isLoading ? null : _verifyOTP,
                                        color: const Color(0xFF007AFF),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        borderRadius: BorderRadius.circular(28),
                                        child: _isLoading
                                            ? const CupertinoActivityIndicator(
                                                color: Colors.white)
                                            : const Text(
                                                'Verify Code',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Resend button
                                    CupertinoButton(
                                      onPressed:
                                          _resendCooldown > 0 || _isResending
                                              ? null
                                              : _resendOTP,
                                      child: _isResending
                                          ? const CupertinoActivityIndicator()
                                          : Text(
                                              _resendCooldown > 0
                                                  ? 'Resend code in ${_resendCooldown}s'
                                                  : 'Resend Code',
                                              style: TextStyle(
                                                color: _resendCooldown > 0
                                                    ? const Color(0xFF8E8E93)
                                                    : const Color(0xFF007AFF),
                                                fontSize: 15,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
