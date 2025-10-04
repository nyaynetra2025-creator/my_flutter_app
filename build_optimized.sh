#!/bin/bash
# Optimized build script to compress app to 35-40 MB

# Clean previous builds
flutter clean
flutter pub get

# Build optimized APK
flutter build apk --release \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/app/outputs/symbols \
  --target-platform android-arm64

# Build optimized AAB for Play Store
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/app/outputs/symbols \
  --target-platform android-arm64

echo "Optimized builds completed!"
echo "Check build/app/outputs/flutter-apk/ for compressed APKs"
echo "Check build/app/outputs/bundle/release/ for compressed AAB"
