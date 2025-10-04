import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/law_section_screen.dart';
import 'screens/law_detail_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/advanced_chatbot_screen.dart';
import 'screens/lawyer_profile_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Check if user is logged in using Firebase Auth
  String initial = '/login';
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      initial = '/home';
    }
  } catch (_) {
    // Ignore errors; default to login flow
  }

  runApp(NyayNetraApp(initialRoute: initial));
}

class NyayNetraApp extends StatelessWidget {
  final String initialRoute;
  const NyayNetraApp({super.key, this.initialRoute = '/login'});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NyayNetra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData,
      initialRoute: initialRoute,
      onGenerateRoute: _generateRoute,
      onUnknownRoute: (settings) =>
          MaterialPageRoute(builder: (context) => HomeScreen()),
    );
  }

  Route _generateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case '/login':
        page = const LoginScreen();
        break;
      case '/signup':
        page = SignupScreen();
        break;
      case '/splash':
        page = const SplashScreen();
        break;
      case '/home':
        page = HomeScreen();
        break;
      case '/lawSection':
        page = LawSectionScreen();
        break;
      case '/lawDetail':
        page = LawDetailScreen();
        break;
      case '/chatbot':
        page = ChatBotScreen();
        break;
      case '/advanced_chatbot':
        page = AdvancedChatBotScreen();
        break;
      case '/lawyer_profile':
        page = LawyerProfileScreen();
        break;
      case '/chat':
        page = ChatScreen();
        break;
      default:
        page = HomeScreen();
    }

    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Different transitions based on route
        switch (settings.name) {
          case '/splash':
            return _buildScaleTransition(animation, child);
          case '/home':
            return _buildSlideUpTransition(animation, child);
          case '/chatbot':
          case '/advanced_chatbot':
            return _buildZoomTransition(animation, child);
          default:
            return _buildSlideFadeTransition(animation, child);
        }
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  Widget _buildSlideFadeTransition(Animation<double> animation, Widget child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.easeInOutCubic;

    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
    var offsetAnimation = animation.drive(tween);

    var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    return SlideTransition(
      position: offsetAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }

  Widget _buildScaleTransition(Animation<double> animation, Widget child) {
    var scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.elasticOut),
    );

    var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeIn),
    );

    return ScaleTransition(
      scale: scaleAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }

  Widget _buildSlideUpTransition(Animation<double> animation, Widget child) {
    const begin = Offset(0.0, 1.0);
    const end = Offset.zero;
    const curve = Curves.easeOutCubic;

    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
    var offsetAnimation = animation.drive(tween);

    var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    return SlideTransition(
      position: offsetAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }

  Widget _buildZoomTransition(Animation<double> animation, Widget child) {
    var scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
    );

    var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeIn),
    );

    return ScaleTransition(
      scale: scaleAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }
}
