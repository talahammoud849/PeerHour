@echo off
rem Run once on Windows, from inside the "mobile" folder.
rem Creates the missing Android files, turns on what the reminders need and
rem downloads the packages. Files that already exist are kept.
call flutter create --platforms=android --org com.csci410 --project-name peerhour . || exit /b 1
findstr /c:"desugar.gradle" android\app\build.gradle.kts >nul || >>android\app\build.gradle.kts echo apply(from = "desugar.gradle")
call flutter pub get || exit /b 1
echo Done. Connect the phone and run: flutter run
