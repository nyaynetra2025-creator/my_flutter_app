---
description: Repository Information Overview
alwaysApply: true
---

# NyayNetra Information

## Summary
NyayNetra is a Flutter-based legal assistance application that provides legal information and guidance for Indian citizens. The app features a chatbot powered by Google's Gemini AI model, law section browsing, and user authentication through Appwrite.

## Structure
- **lib/**: Core application code with screens, services, and utilities
- **assets/**: Application resources including images and icons
- **android/**, **ios/**, **web/**, **linux/**, **macos/**, **windows/**: Platform-specific code
- **test/**: Testing files for the application
- **src/**: Contains a separate Python-based application using Tkinter

## Language & Runtime
**Language**: Dart (Flutter) and Python
**Flutter Version**: 3.32.8 (stable channel)
**Dart Version**: 3.8.1
**SDK Requirements**: >=3.4.0 <4.0.0
**Build System**: Flutter build system
**Package Manager**: pub (Dart/Flutter)

## Dependencies
**Main Dependencies**:
- flutter: Flutter SDK
- lottie: ^2.7.0 (Animation library)
- http: ^1.0.0 (HTTP requests)
- shared_preferences: ^2.2.0 (Local storage)
- file_picker: ^10.3.0 (File selection)
- url_launcher: ^6.2.0 (URL handling)
- webview_flutter: ^4.4.2 (Web content display)
- supabase_flutter: ^1.5.0 (Backend integration)
- appwrite: (Backend integration)

**Development Dependencies**:
- flutter_test: Flutter testing framework
- flutter_lints: ^5.0.0 (Code quality)
- flutter_launcher_icons: ^0.10.0 (App icon generation)

## Build & Installation
```bash
# Get dependencies
flutter pub get

# Run in debug mode
flutter run

# Build release version
flutter build apk --release  # Android
flutter build ios --release  # iOS
flutter build web --release  # Web
```

## Main Components
**Entry Point**: lib/main.dart
**Key Screens**:
- LoginScreen, SignupScreen: User authentication
- HomeScreen: Main navigation hub
- ChatBotScreen, AdvancedChatBotScreen: AI-powered legal assistance
- LawSectionScreen, LawDetailScreen: Law browsing and details
- LawyerProfileScreen: Lawyer information
- ChatScreen: User-to-user communication

## Services
**Authentication**: Appwrite integration for user management
**AI Integration**: Google Gemini API for legal assistance
- Uses gemini-2.0-flash model
- Specialized prompts for legal questions, document analysis, and research

## Testing
**Framework**: Flutter Test
**Test Location**: test/widget_test.dart
**Run Command**:
```bash
flutter test
```

## Additional Components
**Python Application**: A separate Tkinter-based application in src/main.py
**Assets**: Application images including nyaynetra_logo.png and app_icon.png
**Platform Support**: Android, iOS, Web, Linux, macOS, Windows