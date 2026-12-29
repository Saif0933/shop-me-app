# Aurelle customer app

A Flutter shopping demo for leather accessories and jewellery. The [product brief](Flutter_Store_PRD.md) defines the demo boundary. See the [40-screen implementation and test matrix](docs/screens.md) and the [verification record](docs/verification.md).

**Use fictional data only.** This build keeps demo profiles, phone numbers, addresses, orders and shopping data in local app preferences. There is no SMS, real customer account, payment capture, parcel, refund, support desk or push service.

## Run

Use Flutter stable 3.44.5 and Dart 3.12.2, the versions used on Windows for this project. Keep the included `pubspec.lock`. Choose an Android emulator or device from `flutter devices`. iOS requires macOS and Xcode.

```sh
flutter pub get
flutter devices
flutter run --dart-define=APP_ENV=demo
```

The default environment is `demo`. The entry point rejects all other environments before bootstrapping the store. Staging and production need adapters, server contracts, configuration and credentials. The template application ID and debug signing configuration are for local testing.

## Try the store

1. Wait for the splash screen. Enter a fictional Indian mobile such as `9876543210`, tap **Send OTP**, enter **123456** and tap **Verify**. The code lasts five minutes with five attempts and a 30-second resend delay. Editing the number or resending invalidates the previous challenge.
2. Verification opens the Home dashboard directly. Complete the optional profile from Account → Edit profile. Search for **wallet**, select Tan and add it to the bag. Start checkout and add an address using PIN `400001`. PINs beginning with 9 are unsupported. Black variants also exclude PINs beginning with 7.
3. Put two tan Alto wallets and one gold Pearl Drops pair in the bag. **GIFT300** takes ₹300 off ₹3,997, then demo shipping adds ₹49. Expect ₹3,746 or ₹4,046 after removing the code. GST is already included. The Atlas Passport Cover triggers a ₹100 per-unit repricing at checkout. Accept the revised quote to continue.
4. Choose UPI, cards or net banking and select the simulated result. **Pending** keeps the attempt until Check status. Restarting with a pending attempt restores the status page. **Failure** keeps the purchase for retry. COD is available through ₹5,000. Buy now uses a separate one-line purchase.
5. Try the Twist Ring in Gold and IN 10. Switching to Silver clears that size. Gold IN 14 is sold out. The Loop Key Fob is unavailable. The passport cover starts without reviews.
6. Open Account → Orders → Past. Each fresh account has a sample order with a returnable wallet and a restricted pair of earrings, plus a belt for size exchanges. New orders allow cancellation before packing. Use **Advance demo shipment** under Tracking or **Advance demo status** on a request to inspect subsequent milestones.
7. Settings can simulate offline conditions. Use Retry to reconnect. The inbox supports in-app service and marketing preferences. Sign out and use another fictional number to check isolation. Delete account requires a fresh challenge and confirmation.

## Implementation

Signed-out visitors can choose **Continue as guest** to browse, save items and use the cart for this session. Checkout and private account pages require sign-in. Terms and Privacy remain available on the login screen. A restored session opens Home after the splash or restores a pending payment. Signing out or deleting the demo account clears the session and returns to mobile login.

- [Configuration](lib/app/config.dart) centralizes the demo environment, brand, locale, country prefix and gift flag. [Routing](lib/app/app.dart) uses go_router with indexed tab branches, sign-in gates and scoped resource lookup.
- [Core](lib/core) holds variant selection, validation, paise calculations, quotes, OTP challenges and the store controller. Riverpod injects the controller at bootstrap. An inherited notifier shares updates with routes. [Demo adapters](lib/demo) provide 27 products across 21 categories, collections, offer eligibility and payment outcomes.
- [Features](lib/features) implement discovery, shopping, sign-in, orders and account screens. [Shared UI](lib/shared/ui.dart) provides the theme, product tiles and common controls. English (India) and Material localization delegates are enabled. UI copy remains English.
- Demo storage serializes one versioned JSON snapshot using SharedPreferencesAsync. A payment attempt is persisted before the simulated gateway resolves it. Account-scoped records and counters live locally. Guest data merges by product and SKU with a replay identifier. No credentials or payment instruments are issued. This storage is unsuitable for real secrets or financial durability.

## Screenshots

Open the [Android release Home screenshot](docs/android-home.png) captured on the Pixel 3a emulator.

These are Flutter golden renders at 390 × 844 logical pixels with bundled fonts and sample data.

| Splash | Sign in | OTP |
|---|---|---|
| ![Splash](test/goldens/splash.png) | ![Sign in](test/goldens/login.png) | ![OTP](test/goldens/otp.png) |

| Home | Wallet | Ring |
|---|---|---|
| ![Home](test/goldens/home.png) | ![Wallet](test/goldens/wallet.png) | ![Ring](test/goldens/ring.png) |

| Bag | Checkout |
|---|---|
| ![Shopping bag](test/goldens/bag.png) | ![Checkout](test/goldens/checkout.png) |

## Assets

- `assets/images/catalog.png` is an AI-generated 5 × 5 sample contact sheet. `assets/images/edit.png` is an AI-generated editorial image. Both were created for this demo with OpenAI ImageGen. The gallery uses the same art for a full view, magnification and a dimension reference. Replace these illustrations with approved, accurate product photography including independent detail and in-use scale views before sales.
- [Inter](https://github.com/google/fonts/tree/main/ofl/inter) and [Lora](https://github.com/google/fonts/tree/main/ofl/lora) are bundled variable fonts from Google Fonts. SIL Open Font License 1.1 texts are in [Inter-OFL.txt](assets/fonts/Inter-OFL.txt) and [Lora-OFL.txt](assets/fonts/Lora-OFL.txt). Icons use the Flutter Material set. The Android monogram is a project vector.

## Checks

Run these sequentially. After tests, keep the default dependency step on the APK build. With this SDK, using `--no-pub` after tests can leave a stale integration-test entry in Android's generated release plugin registration.

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test -j 1 -r expanded
flutter test integration_test -d emulator-5554 -r expanded
flutter build apk --release --dart-define=APP_ENV=demo
```

Replace the emulator ID with a connected Android target. On macOS run `flutter build ios --release --no-codesign --dart-define=APP_ENV=demo`. Review visual changes before refreshing baselines with `flutter test test/widget_test.dart --update-goldens`.

## Production work remaining

- Approve branding, photography, variants, sizing, stock, pricing, tax, discounts, delivery windows, return policy, contacts, consent and legal terms. All current values, reviews and timelines are fictional.
- Connect a backend with HTTPS, server-side resource authorization, OTP issuance, abuse limits, revocation, token refresh and secure credential storage. Replace the local profile and guest snapshot with scoped durable persistence and server-acknowledged merges.
- Integrate real catalogue paging, serviceability, inventory reservation, quote expiry, gateway UI, idempotency and server reconciliation. Add server events for delayed and split shipments, verified tracking URLs, invoices, request rejection, evidence upload where required, refund status, review moderation and support.
- Add backend deletion and retention handling, push permissions, actual notification delivery, privacy-reviewed analytics and localization resources. Current counters are in-memory only. Local demo errors and offline toggles cannot validate real HTTP failures, stale caches, retry timing or background delivery.
- Verify platform link association, signing, final bundle identifiers, store assets, privacy disclosures, real device accessibility and performance. See the verification record for untested areas.

