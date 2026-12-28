#!/bin/sh
# Run once on macOS or Linux, from inside the "mobile" folder.
# Creates the missing Android files, turns on what the reminders need and
# downloads the packages. Files that already exist are kept.
set -e
flutter create --platforms=android --org com.csci410 --project-name peerhour .
grep -q desugar.gradle android/app/build.gradle.kts || echo 'apply(from = "desugar.gradle")' >> android/app/build.gradle.kts
flutter pub get
echo "Done. Connect the phone and run: flutter run"
