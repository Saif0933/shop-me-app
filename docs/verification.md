# Verification on 26 December 2026

Windows 11, Flutter stable 3.44.5, Dart 3.12.2, Android SDK build-tools 36.0.0 and JDK 21. The Android device was the installed Pixel 3a API 34 x86_64 emulator running with a temporary read-only disk. The [screen matrix](screens.md) maps tests to features.

| Check | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test integration_test` | Passed. 24 Dart files, zero changes. |
| `flutter analyze --no-pub` | No issues. |
| `flutter test --no-pub -j 1 -r expanded` | 36 passed, including eight visual baselines across the splash, login, OTP, dashboard and shopping screens. |
| `flutter test integration_test -d emulator-5554 --no-pub -r expanded` | All six passed on the Android emulator, including the login-first flow and dashboard redirect. |
| `flutter build apk --release --dart-define=APP_ENV=demo` | Built the Android demo using the template debug signing configuration. Local artifact at `build/app/outputs/flutter-apk/app-release.apk`. |
| Earlier APK smoke test | Before the login-first update, installed and cold-launched the demo and captured the [Home screenshot](android-home.png). Saved the ring, force-stopped the app, relaunched and verified the saved state via its accessible label. |
| iOS | Unavailable on Windows. macOS, Xcode, signing and device verification remain. |

See the [host test output](tests.txt), [device test output](android-tests.txt) and [build summary](build.txt). Local absolute project paths in the logs have been shortened.

## Findings and limits

- The revised launch sequence shows the brand while restoring local state. Signed-out users must verify a mobile number before opening the dashboard. The new tests check deep-link protection, restored sessions, incorrect codes, resend, number editing and the dashboard Back stack. Only terms and privacy are accessible before login.

- The initial restore retry returned a Future from setState. A scrolled-off gallery also lost its PageController when a variant changed. Both have regression tests. The 320 dp layout uses double text scaling in the host suite. Other widths are 390, 430, 768 and 1024 dp.
- The first Android debug dependency download hit a transient Maven DNS error and Gradle's retry succeeded. Release compilation with `--no-pub` after Flutter tests picked up an integration-test registration. The default release build regenerates the registrant. No generated Java edits are required.
- Flutter Doctor reported outstanding Android SDK licenses. No license was accepted on the user's behalf. The share_plus Gradle plugin still emits a Kotlin plugin compatibility warning. Review the plugin before a Flutter SDK upgrade.
- Test fixtures exercise local repositories and simulate pending payments, failure and offline state. The automated payment test recreates the store from an in-memory snapshot. Only the guest wishlist was checked across actual process termination. No real OTP, gateway redirect, notification provider, remote account operation, physical device or merchant credential was used.
- Golden renders verify deterministic layouts on this SDK. They do not measure voice navigation, contrast under system overrides, text entry with every keyboard, backgrounding or scrolling performance. A warmed profile run on a representative 60 Hz physical device remains necessary to evaluate the 95% frame-time target.

