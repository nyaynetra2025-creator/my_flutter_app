import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  final String? initialEmail;
  const LoginScreen({super.key, this.initialEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String error = '';
  bool _obscure = true;
  bool _isLoading = false;
  late AnimationController _backgroundController;
  late Animation<double> _backgroundAnimation;

  @override
  void initState() {
    super.initState();
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _backgroundAnimation = Tween<double>(begin: -80, end: -60).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // prefill email if provided
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      emailController.text = widget.initialEmail!;
    }
  }

  Future<void> login() async {
    setState(() {
      error = '';
      _isLoading = true;
    });

    // Basic validation
    if (emailController.text.trim().isEmpty) {
      setState(() {
        error = 'Please enter your email';
        _isLoading = false;
      });
      return;
    }

    if (passwordController.text.isEmpty) {
      setState(() {
        error = 'Please enter your password';
        _isLoading = false;
      });
      return;
    }

    // Simple email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(emailController.text.trim())) {
      setState(() {
        error = 'Please enter a valid email address';
        _isLoading = false;
      });
      return;
    }

    try {
      // Sign in with Firebase
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      // Navigate to home after successful login
      if (userCredential.user != null && mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Login failed';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many attempts. Please try again later';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid email or password';
          break;
        default:
          errorMessage = e.message ?? 'Login failed';
      }

      setState(() {
        error = errorMessage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'An error occurred. Please try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF7F8FA), Color(0xFFEFF3F8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                top: _backgroundAnimation.value,
                left: -40,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    color: const Color(0xFF007AFF).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(140),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 28.0),
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 560),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, val, child) {
                      return Opacity(
                        opacity: val,
                        child: Transform.translate(
                          offset: Offset(0, (1 - val) * 18),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Hero(
                          tag: 'nyaynetra_logo',
                          child: Image.asset('assets/images/nyaynetra_logo.png',
                              height: width < 360 ? 76 : 96),
                        ),
                        const SizedBox(height: 14),
                        Text('Welcome back',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    color: const Color(0xFF0A0A0C),
                                    fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text('Sign in to continue to NyayNetra',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    color: const Color(0xFF8E8E93),
                                    fontSize: 14)),
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxWidth: 520),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 18,
                                      offset: const Offset(0, 10))
                                ],
                                border: Border.all(color: Colors.white70),
                              ),
                              child: Column(
                                children: [
                                  CupertinoTextField(
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    placeholder: 'Email',
                                    enabled: !_isLoading,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14, horizontal: 16),
                                    decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.92),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  const SizedBox(height: 12),
                                  CupertinoTextField(
                                    controller: passwordController,
                                    obscureText: _obscure,
                                    placeholder: 'Password',
                                    enabled: !_isLoading,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14, horizontal: 16),
                                    suffix: CupertinoButton(
                                      padding: EdgeInsets.zero,
                                      child: Icon(
                                          _obscure
                                              ? CupertinoIcons.eye
                                              : CupertinoIcons.eye_slash,
                                          color: const Color(0xFF8E8E93),
                                          size: 20),
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                    ),
                                    decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.92),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    width: double.infinity,
                                    child: CupertinoButton(
                                      onPressed: _isLoading ? null : login,
                                      color: const Color(0xFF007AFF),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      borderRadius: BorderRadius.circular(28),
                                      child: _isLoading
                                          ? const CupertinoActivityIndicator(
                                              color: Colors.white)
                                          : const Text('Login',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("Don't have an account?",
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  color:
                                                      const Color(0xFF8E8E93))),
                                      CupertinoButton(
                                          padding: EdgeInsets.zero,
                                          onPressed: () => Navigator.pushNamed(
                                              context, '/signup'),
                                          child: const Text('Sign Up',
                                              style: TextStyle(
                                                  color: Color(0xFF007AFF),
                                                  fontWeight:
                                                      FontWeight.w600))),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  AnimatedOpacity(
                                    opacity: error.isNotEmpty ? 1.0 : 0.0,
                                    duration: const Duration(milliseconds: 300),
                                    child: error.isNotEmpty
                                        ? Column(
                                            children: [
                                              const SizedBox(height: 8),
                                              Text(error,
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                      color: Colors.red,
                                                      fontSize: 13)),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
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
          );
        },
      ),
    );
  }
}
