# Leather Accessories & Jewellery | Flutter customer app

Product requirements • v1.0 • 26 December 2026 • Implementation brief

## 1. Product and boundaries

Build a mobile storefront where a shopper can judge material, scale and fit before buying, verify delivery and returns before payment, and manage the purchase afterwards. Support both a first-time gift buyer browsing by budget and a returning shopper looking for a specific size or finish.

**Confirmed scope** — Customer app in Flutter, professional UI, leather accessories and jewellery, mobile number and OTP sign-in. No password, email login, seller, rider or admin screens.

**Working defaults** — Single retailer, Android and iOS, India (+91, INR, six-digit PIN), English with localization support, physical shipping, guest browsing, login required for checkout and account data. Use “Aurelle” as a replaceable demo name. Centralize these choices. Real branding, inventory, photography, shipping zones, taxes, payment provider, support contacts, OTP provider and legal policies require merchant approval before launch. Do not invent guarantees, certifications, discounts or delivery dates.

**Delivery boundary** — First deliver a fully navigable, stateful Flutter UI with deterministic demo repositories. Keep production adapters separate. Live payments, SMS, logistics and account operations require backend contracts and credentials. Do not mark them live based on a demo. Exclude AR try-on, loyalty, marketplace settlement and live metal trading from v1.

**Success measures** — Track OTP verification per challenge started, product-to-cart conversion per unique product viewer, confirmed orders per checkout started, zero-result searches and payment attempts left unresolved. Establish baselines after pilot. Release gates include zero duplicate orders in retry tests and zero blocking navigation failures.

## 2. Product model and merchandising

| Department | Initial categories | Information needed for confident selection |
|---|---|---|
| Leather accessories | Wallets, belts, handbags, totes, crossbody bags, backpacks, card holders, key holders, passport covers, watch straps | Material and grade as supplied, finish, colour, dimensions in cm, lining, closure, compartments, capacity, hardware, strap length, care and warranty |
| Jewellery | Rings, earrings, studs, hoops, necklaces, chains, pendants, bracelets, bangles, anklets, jewellery sets | Base metal, plating, purity if verified, stone, finish, dimensions in mm, weight in g, size system, clasp, pair or single, set contents, care and applicable certification |

- Category tree is data-driven. Support multiple collections without duplicating products. Show missing optional attributes only when known. Keep plated brass distinct from solid gold. Display verified hallmark or certificate details only when supplied. If price components exist, show metal, stone, making charges, discount and tax as provided.
- Offer belt waist and strap measurements separately, ring inside diameter and circumference by named size system, bangle inner diameter and chain length. Use merchant size charts. Avoid inferred conversions. Show a contextual measuring guide beside the selector.
- Resolve each valid option combination to one SKU. Colour or finish changes update gallery, price, stock, size options and delivery eligibility together. Clear incompatible selections and announce why. Disable impossible combinations, label sold-out ones. Auto-select only unambiguous options. Require a deliberate size choice when multiple sizes exist.
- Use demo fixtures for every listed category, at least 24 products total, multiple views for featured items, both departments on Home and realistic variant matrices. Include an unavailable size, a fully sold-out item, an unrated product, a restricted return, an unsupported PIN and a price change. Use bundled licensed assets or clearly marked demo placeholders with correct aspect ratios. Document asset sources.

## 3. Visual system

Aim for a restrained boutique catalogue. Let leather texture, metal finish and scale carry the visual detail. Use the same navigation and controls across departments.

| Token | Implementation |
|---|---|
| Colour | Canvas #FAF7F2, surface #FFFFFF, text #241B17, secondary #655950, primary espresso #42291F with white text, accent brass #AC8046 for decoration, success #216345, error #A12C31 |
| Type | Bundled licensed Lora semibold for editorial titles at 28/36 and 24/32. Inter for headings 20/28, body 16/24, controls 15/20 and captions 13/18. Include a rupee-capable fallback |
| Layout | 4, 8, 12, 16, 24, 32 dp spacing. Phone gutters 16, grid gap 12, card radius 12, button radius 12, button height at least 52. Use fine separators and minimal shadows |
| Photography | Warm neutral backgrounds, consistent 4:5 listing crops, square detail gallery with contain fit, close-ups of stitching or clasps and a scale reference. Never crop key product edges |
| Interaction | Filled primary action, outlined secondary, quiet text links. Selection uses border, check and accessible label. 180–240 ms transitions, respect reduced motion. Avoid autoplay, fake urgency and competing banners |

**Reference layout at 390 dp** — Home uses a 56 dp toolbar, 48 dp search entry, two equally prominent department links, one 358 × 200 editorial feature with a single action, then a product rail. A two-column listing has 173 dp tiles. Place the heart in a 48 dp hit area at the top right. Show name, variant hint, price and optional genuine comparison price below the image. Use flexible heights at large text scales. Product detail prioritizes gallery, title, price and required options ahead of long descriptions. Pin purchase actions above the bottom safe area with enough scroll padding to expose the final section.

**Responsive and accessible** — Test 320, 390, 430, 768 and 1024 dp widths. Use 2 columns below 600, 3 from 600 and 4 from 900, reducing columns for large text. Switch to a rail on wide layouts and split gallery/details from 900. Support 200% text, screen readers, logical focus order, descriptive image labels, 48 dp touch targets and at least 4.5:1 normal text contrast. Keep form actions reachable above the keyboard. Announce errors, totals and stock changes without relying on colour.

## 4. Navigation and screen contract

Use five persistent destinations in order **Home · Categories · Wishlist · Cart · Account**. Retain independent stacks, filters and scroll positions. Show total cart quantity as a badge. Hide tabs on focused detail, auth and checkout routes. Back dismisses overlays first, then pops the current stack. Preserve the intended internal destination across sign-in. Validate deep links and resource ownership. Unknown or removed items show a recovery page with a link to Home.

### Access and discovery

| ID | Screen and route | Required content and behaviour |
|---|---|---|
| 01 | Launch / | Render wordmark while restoring session and guest data. Continue to requested destination or Home. Offer retry or guest browsing if restoration fails. No artificial delay |
| 02 | Mobile login /login | Country prefix, labelled number input, inline validation, terms and privacy links, Send OTP, Continue browsing. Explain why sign-in is needed when invoked from checkout |
| 03 | Verify /verify | Masked number, Edit, six visual cells backed by one accessible field, paste and OS autofill, timer, resend and Verify. Preserve input on transient failure |
| 04 | New customer /welcome | Optional name and email with Skip. Resume original action on save or skip. Returning users bypass this page |
| 05 | Home /home | Wordmark, inbox, search, department links, featured collection, new arrivals, best sellers and recently viewed. Hide empty modules. See all opens the matching listing |
| 06 | Categories /categories | Leather and Jewellery switcher, labelled image grid, View all per department. Keep active department on return |
| 07 | Collection /collection/:id | Editorial header, concise story, shoppable grid and sorting. Each campaign opens its own data set |
| 08 | Search /search | Focus input, clear control, recent queries with delete, suggestions grouped by product and category. Debounce 300 ms and discard stale responses |
| 09 | Results /products | Category or search heading, result count, removable filter chips, sort and filter bar, paginated grid. No results offers clear filters and related categories. Retry failed page without clearing previous results |
| 10 | Filter sheet | Price range, availability, rating, department and relevant material, colour, size, metal, stone or finish. OR within a facet, AND across facets. Draft changes until Show results. Reset clears draft. Cancel discards it |
| 11 | Sort sheet | Relevance for search, featured for browse, newest, price ascending or descending, rating. Apply immediately, preserve filters, reset pagination |
| 12 | Product /product/:id | Gallery, save and share, name, price, reviews link, options, guide, PIN check, return terms, highlights, specifications, care, warranty, related items. Add to bag and Buy now. Scroll to missing selection on attempt |
| 13 | Gallery /product/:id/gallery | Start at active image. Swipe, pinch, double-tap, count and close. Return to the same SKU and image |
| 14 | Size guide sheet | Category-specific measurement diagram, instructions, unit-labelled table and accessible close. Retain selections |
| 15 | Reviews /product/:id/reviews | Average, count, rating distribution, recent and helpful sorting, verified tags from source. Show “No reviews yet” when empty |
| 16 | Wishlist /wishlist | Guest local saves, signed-in sync, remove with Undo, move to bag via variant picker. Remove only after successful move. Empty state links to Categories |

### Purchase

| ID | Screen and route | Required content and behaviour |
|---|---|---|
| 17 | Bag /cart | SKU thumbnail, options, edit, quantity stepper, save for later, remove with Undo, coupon, itemized bill and Checkout. Show stock conflicts beside affected lines. Empty bag links to Home |
| 18 | Variant sheet | Reuse detail selectors for bag edits and wishlist adds. Show updated subtotal. Confirm atomically or cancel unchanged |
| 19 | Offers /offers | Code entry, eligible offers, expiry, minimum spend and exclusion reasons. Apply or remove one coupon, recalculate and show actual savings |
| 20 | Addresses /addresses | Select, add, edit, set default and confirm delete. Checkout returns with selected address. Deleting the selected address requires reselection |
| 21 | Address form /addresses/edit | Recipient, mobile, PIN, house and street, locality, city, state, optional landmark, Home/Work/Other and default switch. Validate required fields, preserve values on failure, warn on unsaved exit |
| 22 | Review /checkout | Address, delivery estimate, items, quantities, return rules, optional gift message if enabled, coupon and full total. Edit sections and return. Require valid quote and serviceability to continue |
| 23 | Payment /checkout/payment | Show supported UPI, cards via provider UI, net banking and eligible COD. Explain disabled methods. Show Pay ₹amount or Place COD order. Disable repeated submits |
| 24 | Processing /checkout/status/:id | Show pending state, check status and safe exit to Orders. Restore after app restart or provider return. Never infer success from a redirect |
| 25 | Confirmation /checkout/success/:id | Confirmed order number, amount, payment state, estimated delivery, View order and Continue shopping. Back cannot resubmit |
| 26 | Failed payment /checkout/failed/:id | Explain confirmed failure, retain selection and offer retry or method change. Unknown outcome goes to Processing |

### Orders and account

| ID | Screen and route | Required content and behaviour |
|---|---|---|
| 27 | Orders /orders | Active and past filters, thumbnails, dates, status, amount and order ID. Empty state and pagination. Open owned order only |
| 28 | Order /orders/:id | Purchased SKU snapshots, per-item status, address, bill, payment, invoice when available, tracking, help and permitted actions. Reorder checks current price and stock |
| 29 | Tracking /orders/:id/track | Dated timeline, estimate, shipment reference and verified carrier link when supplied. Show delays and split shipments independently |
| 30 | Cancellation /orders/:id/cancel | Eligible items and quantity, reason, refund estimate and confirm. Refresh eligibility before submit. Show server decision |
| 31 | Return or exchange /orders/:id/return | Item, quantity, reason, optional evidence per policy, eligible replacement size, pickup address and summary. Show restrictions and deadline before submission |
| 32 | Request status /requests/:id | Reference, submitted, approved or rejected, pickup, inspection, refund or replacement milestones. Show rejection reason and support link |
| 33 | Review form /orders/:id/review | Eligible delivered line, required 1–5 stars, optional text, validation and submission acknowledgement. Prevent duplicate reviews |
| 34 | Account /account | Guest login prompt or profile summary, orders, addresses, notifications, help, policies and settings. Keep guest help and policy access open |
| 35 | Edit profile /account/edit | Name, optional email and read-only verified mobile. Save with inline validation. No unverified number change |
| 36 | Inbox /notifications | Order updates and opted-in offers, read state and validated destinations. Ask OS permission only after explaining the benefit |
| 37 | Support /help | Searchable FAQs, order selector, topic, message, Submit and ticket reference. Retain failed drafts. Show only configured contact methods |
| 38 | Policies /policies/:slug | Terms, privacy, shipping, cancellation, returns and care. Show applicable version and effective date. Link directly from relevant purchase steps |
| 39 | Settings /settings | Notification preferences, clear recent searches, sign out with confirmation and delete account entry. Separate marketing consent from service notices |
| 40 | Delete account /account/delete | Explain consequences and retention, require fresh OTP for deletion, explicit final confirmation, provide request status and clear session on completion |

## 5. State and transaction rules

**Identity.** Normalize pasted Indian numbers to +91 followed by 10 digits starting 6–9. Use a phone keyboard. Request a challenge with purpose and opaque ID. Demo settings are six digits, 30-second resend cooldown, five-minute expiry and five failed attempts. Use server deadlines and retry-after values in production. Recompute on resume. Invalidate the previous challenge after resend or phone edit. Distinguish wrong, expired, throttled and offline states. Never read the SMS inbox. A deletion challenge cannot sign in a customer. No OTP, tokens, full phone, address or payment data in logs or analytics.

**Session.** Keep access tokens in memory and refresh credentials in Keychain or Keystore through secure storage. Serialize refresh and retry an eligible request once. On expiry retain a safe internal return route. On logout revoke session when possible, clear user-scoped caches and remove protected history. Never show a previous account’s data to a new user.

**Guest handoff.** Guest can search, save and add. Gate checkout, orders, account edits and synced inbox. On successful OTP merge wishlist by product ID and bag by SKU using one persistent merge ID. Add quantities up to the allowed stock, disclose reductions and keep unavailable items flagged. Clear local guest data only after acknowledgement. Retrying the merge must not double quantities. Cancelling login returns to the source unchanged.

**Pricing.** Store integer paise and format INR with Indian grouping. Server quote owns taxes, shipping, fees, promotions, stock and expiry. Total = sum of selling price × quantity − coupon savings + shipping + fees + exclusive tax. Never add included GST twice. Example with included tax — two ₹1,499 wallets and one ₹999 pair of earrings, less ₹300 coupon plus ₹49 shipping, total ₹3,746. Requote after edits or expiry. Explain any price change and require acceptance. Block unavailable lines and unsupported addresses.

**Payment.** Buy now creates an isolated checkout for one chosen SKU and leaves the regular bag unchanged. Persist a checkout attempt ID before submission. Reuse its idempotency key after timeout. Backend verifies gateway status and returns the canonical order. Reconcile unknown outcomes before allowing another attempt. A confirmed failure can start a new payment attempt for the same purchase. Clear only confirmed purchased bag quantities once. COD may be confirmed with payment due. Never store card details, CVV or UPI PIN.

**Fulfilment.** Normal sequence is confirmed → packed → shipped → out for delivery → delivered. Show cancellations, delays, returns and refunds separately from payment status. Use server-provided actions per line. Never assume earrings, personalized leather goods or any other category are automatically returnable or excluded. Surface policy before purchase. Display unavailable features with a reason or omit them when inapplicable.

**Every remote view.** Implement initial skeleton, loaded, empty, offline, recoverable error with Retry, expired session and refresh where relevant. Preserve usable stale content with a timestamp. Never accept an offline payment or simulate a successful production operation. Provide image fallback, prevent duplicate taps, roll back failed optimistic edits and keep validation near the field.

## 6. Flutter engineering blueprint

Use Flutter stable with compatible Dart, null safety and Material 3. Record SDK versions and commit the app lockfile. Prefer flutter_riverpod for injected dependencies and asynchronous state, go_router with StatefulShellRoute for tabs, Dio for HTTP, flutter_secure_storage for credentials, a local database for guest bag and wishlist, intl and Flutter localization for strings and money. Reuse compatible existing libraries. Keep generated files reproducible.

~~~text
lib/
  main.dart
  bootstrap.dart
  app/
    app.dart
    config/                # environment, brand, feature flags
    router/                # paths, guards, tab shell, deep links
    theme/                 # colour, typography, spacing, component themes
    l10n/                  # ARB strings and formatting
  core/
    network/               # client, interceptors, error mapping
    storage/               # secure session, scoped local persistence
    errors/
    analytics/
    utils/                 # money, validation, clock
  shared/
    widgets/               # buttons, inputs, skeletons, status views
    commerce/              # product tile, gallery, SKU picker, bill
  features/
    auth/
    home/
    catalog/
    search/
    product/
    wishlist/
    cart/
    addresses/
    checkout/
    payments/
    orders/
    returns/
    reviews/
    profile/
    notifications/
    support/
    policies/
  demo/                    # development-only repository implementations
assets/
  fonts/
  images/
  fixtures/
test/
  unit/
  widget/
  golden/
integration_test/
~~~

Within each feature, use the following pattern as needed. Example for product detail:

~~~text
product/
  domain/
    entities/product.dart
    repositories/product_repository.dart
    usecases/resolve_variant.dart
  data/
    datasources/product_remote_source.dart
    models/product_dto.dart
    mappers/product_mapper.dart
    repositories/product_repository_impl.dart
  presentation/
    controllers/product_controller.dart
    state/product_state.dart
    screens/product_screen.dart
    widgets/material_details.dart
~~~

- Widgets render immutable state and call controller methods. Controllers depend on domain contracts. Data adapters map transport objects to domain entities. No HTTP, persistence or pricing logic inside widgets. Avoid importing another feature’s internal UI state.
- Use typed route parameters, stable keys and scoped providers. Dispose listeners and cancel obsolete requests. Use lazy grids, thumbnail-sized decoding and bounded image caching. Keep a single bag state across tabs.
- Separate demo, staging and production configurations. Inject fixtures only in demo, show a demo indicator and document the test OTP there. Fail production configuration checks if demo auth, payment success shortcuts or embedded secrets are present. Use HTTPS and server-side authorization for all owned resources.

## 7. Proposed API contract for adapters

These paths are integration proposals. Map existing services through repositories without changing working endpoints. Use /v1, opaque string IDs, ISO 8601 UTC timestamps, cursor pagination and a consistent error object containing code, message, fieldErrors, retryAfterSeconds and requestId. Treat a missing optional value differently from zero.

| Operations | Minimum data and result |
|---|---|
| POST /auth/otp/request, /auth/otp/verify, /auth/refresh, /auth/logout | phone, purpose → challengeId, expiry, resendAt. Challenge plus code → session and isNewUser or scoped action proof |
| GET /home, /categories, /collections/:id, /search/suggestions, /products | query, facets, sort, cursor → modules, summaries, facets, total and nextCursor |
| GET /products/:id, /products/:id/reviews, /serviceability | Product includes department, gallery, attributes, sizeGuide, policy, rating and variants. Each variant includes skuId, options, pricePaise, stock, media. SKU, quantity and PIN → availability and estimate |
| GET /cart, /wishlist. POST /guest/merge. PUT or DELETE /cart/items/:sku, /wishlist/:product | Quantity, version and merge identifier as applicable → authoritative contents and conflicts |
| GET or PATCH /me. GET or POST /addresses. PATCH or DELETE /addresses/:id | Profile, validated address, default flag and owned IDs |
| GET /offers. POST /checkout/quote | Lines, addressId, coupon and purchase mode → quoteId, expiry, breakdown, eligible methods and restrictions |
| POST /checkout/attempts. GET /checkout/attempts/:id | Quote, method and Idempotency-Key → attemptId, provider action, status and orderId when confirmed |
| GET /orders, /orders/:id, /orders/:id/tracking | Line snapshots, shipment events, allowed actions, invoice URL and payment or refund state |
| POST /orders/:id/cancellations, /orders/:id/returns, /orders/:id/reviews. GET /requests/:id | Line IDs, quantities and relevant reason, evidence, replacement SKU or rating → acknowledgement and status |
| GET /notifications, /policies/:slug, /faqs. PATCH /notifications/:id, /me/preferences. POST /tickets, /me/deletion-requests | Read state, policy content, preferences, ticket reference or deletion status with proof |

Map validation errors to fields, 401 to session recovery, 403 to access denied, 404 to unavailable content, 409 to stock or quote refresh, 429 to timed retry and 5xx to safe recovery. Retry reads with bounded backoff. Retry financial writes only under the same protected operation identity.

## 8. Implementation sequence and verification

| Phase | Build | Exit evidence |
|---|---|---|
| 1 | Bootstrap, design system, router, model contracts, fixture store | Launch both phone and tablet layouts. Demonstrate reusable components and error states |
| 2 | Screens 01–04 and session guards | Valid, invalid, expired, throttled and edited-number OTP. Return to requested route after restart |
| 3 | Screens 05–11 | Both departments, working campaign links, search race test, combined filters, pagination and retained scroll |
| 4 | Screens 12–16 | Wallet colour, belt size and ring finish/size update correctly. Gallery and save survive navigation |
| 5 | Screens 17–22 | Guest merge, quantity changes, coupon math, address edits, unavailable PIN and quote expiry |
| 6 | Screens 23–26 | COD, online success, failure, pending restart, duplicate tap and isolated Buy now |
| 7 | Screens 27–40 | Orders, tracking, return, review, help, settings and deletion flows with protected navigation |
| 8 | Regression and handoff | Route matrix, accessibility review, screenshots, test logs, build artifacts where supported and live-integration gaps |

### Acceptance scenarios

1. Guest adds a tan wallet, starts checkout, edits the phone, resends OTP and signs in. Old challenge fails. Checkout resumes with exactly one wallet even after merge retry.
2. Search “ring”, choose a finish and size, then change finish to one without that size. Previous SKU clears. A sold-out size cannot be purchased. Returning from detail restores search and filters.
3. Add a belt and a handbag. Buy a necklace through Buy now. Both previous bag lines remain untouched after confirmation.
4. Reproduce the ₹3,746 example. Remove the coupon and verify ₹4,046. Change to an unsupported PIN and confirm payment is blocked.
5. Double-tap Pay, close the app while pending and reopen. Reconcile to one order and one bag update. A failed payment preserves the bag.
6. Open a delivered order with two items. Return only the eligible line. Show the other line’s restriction, pickup progress and refund amount. Prevent duplicate submission.
7. Sign out, use Back and open an old order link as another account. No previous customer details appear.
8. At 320 dp and 200% text, complete OTP, select a ring size and reach Pay with the keyboard open or dismissible. Verify screen-reader labels and no clipped totals.

### Definition of done

- Maintain a checklist mapping all 40 IDs to route or overlay, Dart file, test and status. All visible controls work. No empty callbacks, hardcoded success screens, broken images or unresolved placeholder routes.
- Unit-test variant resolution, validation, merge idempotency, money, quote expiry and payment state transitions. Widget-test loading, error, empty and success states. Capture golden tests for Home, both product types, bag and checkout. Run integration tests for the scenarios above.
- Run dart format --output=none --set-exit-if-changed lib test integration_test, flutter analyze, flutter test, flutter test integration_test on a device, and flutter build apk --release with appropriate configuration. On macOS run flutter build ios --release --no-codesign. Record actual results and explicitly list unavailable devices, SDKs or credentials. Unsigned builds do not prove store readiness.
- Profile scrolling on a representative 60 Hz device. Target at least 95% of frames within 16.7 ms during a warmed listing scroll. Record device and build mode. Check graceful recovery on slow connections and app backgrounding.
- Supply README with setup, environment selection, demo OTP, fixture scenarios, asset licences, test commands, screenshots and remaining service dependencies. Before public release verify real OTP, payment reconciliation, data deletion, approved terms, catalog accuracy and physical-device behaviour.

## 9. Copy-ready coding agent prompt

> Read this entire PRD and inspect the existing Flutter workspace. Build the customer app through all eight phases. Preserve unrelated projects and existing integrations. Start with a screen checklist and a runnable demo configuration. Implement every screen and sheet from 01 to 40, all navigation, validation, persistence, variant rules and recovery states. Use the design tokens, feature structure and repository contracts in this document. Make both departments feel like one premium store while respecting their different sizing and material needs. Use phone and OTP only. Keep provider-dependent behaviour behind adapters and isolate demo data. Proceed through all phases without stopping at a plan or a Home screen. Run the acceptance scenarios and available build checks, fix failures within scope, then deliver source, README, screenshots, coverage matrix, actual command results and a precise list of remaining production integrations. Never claim an unrun test, a live transaction or a verified certification.
