#!/bin/bash
set -e

# Vercel's build image has no Flutter SDK — clone the stable channel
# (shallow, so it's fast) and add it to PATH for this build only.
git clone https://github.com/flutter/flutter.git -b stable --depth 1 flutter_sdk
export PATH="$PWD/flutter_sdk/bin:$PATH"

flutter config --enable-web
flutter pub get
flutter build web --release
