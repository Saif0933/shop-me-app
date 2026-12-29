# PRD coverage

| ID | Screen or sheet | Implementation | Test | Status |
|---|---|---|---|---|
| 01 | Launch / | [main.dart](../lib/main.dart) | W, F | Demo · Splash, retry, signed-in and signed-out routing |
| 02 | Mobile login /login | [login.dart](../lib/features/login.dart) | W, F | Demo · Mobile OTP, guest browsing and policy links |
| 03 | Verify /verify | [auth.dart](../lib/features/auth.dart) | F | Demo · Demo SMS |
| 04 | New customer /welcome | [auth.dart](../lib/features/auth.dart) | F | Optional profile bypassed after OTP per updated launch flow |
| 05 | Home /home | [home.dart](../lib/features/home.dart) | W | Demo · Campaigns, categories, wishlist and cart |
| 06 | Categories /categories | [catalog.dart](../lib/features/catalog.dart) | W | Demo · UI exercised |
| 07 | Collection /collection/:id | [catalog.dart](../lib/features/catalog.dart) | R | Demo · UI exercised |
| 08 | Search /search | [catalog.dart](../lib/features/catalog.dart) | W, F | Demo · Debounce |
| 09 | Results /products | [catalog.dart](../lib/features/catalog.dart) | R | Demo · UI exercised |
| 10 | Filter sheet | [catalog.dart](../lib/features/catalog.dart) | R | Demo · UI exercised |
| 11 | Sort sheet | [catalog.dart](../lib/features/catalog.dart) | R | Demo · UI exercised |
| 12 | Product /product/:id | [product.dart](../lib/features/product.dart) | W, F | Demo · UI exercised |
| 13 | Gallery /product/:id/gallery | [product.dart](../lib/features/product.dart) | F | Demo · Opens and closes |
| 14 | Size guide sheet | [product.dart](../lib/features/product.dart) | W | Demo · Picker exercised, diagram not asserted |
| 15 | Reviews /product/:id/reviews | [product.dart](../lib/features/product.dart) | R | Demo · Route smoke |
| 16 | Wishlist /wishlist | [product.dart](../lib/features/product.dart) | R | Demo · UI exercised |
| 17 | Bag /cart | [cart.dart](../lib/features/cart.dart) | W | Demo · UI exercised |
| 18 | Variant sheet | [product.dart](../lib/features/product.dart) | R | Demo · UI exercised |
| 19 | Offers /offers | [cart.dart](../lib/features/cart.dart) | F | Demo · Demo offer |
| 20 | Addresses /addresses | [cart.dart](../lib/features/cart.dart) | R | Demo · UI exercised |
| 21 | Address form /addresses/edit | [cart.dart](../lib/features/cart.dart) | R | Demo · UI exercised |
| 22 | Review /checkout | [checkout.dart](../lib/features/checkout.dart) | W, F | Demo · Local quote |
| 23 | Payment /checkout/payment | [checkout.dart](../lib/features/checkout.dart) | F | Demo · Provider simulation |
| 24 | Processing /checkout/status/:id | [checkout.dart](../lib/features/checkout.dart) | F | Demo · Store recreated from snapshot |
| 25 | Confirmation /checkout/success/:id | [checkout.dart](../lib/features/checkout.dart) | F | Demo · Demo only |
| 26 | Failed payment /checkout/failed/:id | [checkout.dart](../lib/features/checkout.dart) | F | Demo · Retry |
| 27 | Orders /orders | [orders.dart](../lib/features/orders.dart) | R | Demo · Route smoke |
| 28 | Order /orders/:id | [orders.dart](../lib/features/orders.dart) | F | Demo · Owned record |
| 29 | Tracking /orders/:id/track | [orders.dart](../lib/features/orders.dart) | R | Demo · Local per-line events |
| 30 | Cancellation /orders/:id/cancel | [orders.dart](../lib/features/orders.dart) | R, S | Demo · Eligibility and route |
| 31 | Return or exchange /orders/:id/return | [orders.dart](../lib/features/orders.dart) | F, S | Demo · Local decision, no upload |
| 32 | Request status /requests/:id | [orders.dart](../lib/features/orders.dart) | F | Demo · Simulated milestones |
| 33 | Review form /orders/:id/review | [orders.dart](../lib/features/orders.dart) | R, S | Demo · Review logic and route |
| 34 | Account /account | [account.dart](../lib/features/account.dart) | R | Demo · UI exercised |
| 35 | Edit profile /account/edit | [auth.dart](../lib/features/auth.dart) | R | Demo · Route smoke |
| 36 | Inbox /notifications | [account.dart](../lib/features/account.dart) | R | Demo · In-app only |
| 37 | Support /help | [account.dart](../lib/features/account.dart) | R | Demo · Offline draft and demo ticket |
| 38 | Policies /policies/:slug | [account.dart](../lib/features/account.dart) | R | Demo · Sample copy |
| 39 | Settings /settings | [account.dart](../lib/features/account.dart) | R | Demo · Sign out |
| 40 | Delete account /account/delete | [auth.dart](../lib/features/auth.dart) | R | Demo · Local deletion |

## Reading the test column

- W maps to [widget and golden checks](../test/widget_test.dart).
- F maps to [flow tests](../test/flows.dart), shared with the [Android integration runner](../integration_test/app_test.dart).
- R maps to [route smoke and interaction checks](../test/routes_test.dart).
- S maps to [store tests](../test/store_test.dart).

A route smoke check verifies a screen builds with the fixture and checks for missing routes or framework exceptions. Some overlays are covered only through their parent or a shared component. No row implies production approval. Navigation lives in [app.dart](../lib/app/app.dart). Shared selection, totals, eligibility, storage and attempt handling live in [core](../lib/core).

## PRD scenario evidence

| Scenario | Automated evidence | Limits |
|---|---|---|
| 1 | F covers splash, edit, resend, invalid code, successful dashboard navigation and checkout. S replays legacy guest merge. | Clock is advanced in the fixture. |
| 2 | F searches and changes ring finish. W selects a size at five widths. R retains filters across tab changes. | S checks the sold-out combination. |
| 3 | F completes necklace COD with two existing bag lines. | Demo stocks only. |
| 4 | F applies GIFT300, verifies totals and blocks an unsupported PIN. | Addresses are inserted through the store. R covers address entry separately. |
| 5 | S submits twice, restores state and reconciles once. F checks failed retry and pending recovery. | Tests recreate the store in memory. OS process termination was not exercised. |
| 6 | F returns one wallet on a two-item order. S checks restrictions and duplicate submission. | Local request state. |
| 7 | R signs out. F opens an old owned link under a second account. | No server authorization. |
| 8 | W covers ring selection and F reaches payment at 320 dp with 200% text on the host. | TalkBack, VoiceOver, hardware keyboards and physical handset testing remain. |

