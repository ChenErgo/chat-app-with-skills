# Firebase Push Setup (Flutter)

This project uses firebase_core and firebase_messaging. To enable push:

1) Create a Firebase project and add Android + iOS apps.
2) Download config files:
   - Android: google-services.json -> place in flutter/android/app/
   - iOS: GoogleService-Info.plist -> place in flutter/ios/Runner/
3) Generate platform folders (if missing):
   - From flutter/ run: flutter create .
4) Ensure Gradle uses Google services plugin (Android) and iOS has Firebase pods.
5) Set backend config:
   - app.push.provider=fcm
   - app.push.fcm.credentials-path=/path/to/service-account.json

Notes:
- This repo currently contains only lib/ and pubspec.yaml. Run `flutter create .` to scaffold android/ios.
- Service account file must not be committed.
