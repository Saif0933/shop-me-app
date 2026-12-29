import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_me/app/app.dart';
import 'package:shop_me/features/product.dart';
import 'package:shop_me/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/cupertino_icons/CupertinoIcons')..addFont(
          rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'),
        ))
        .load();
    for (final family in ['Inter', 'Lora']) {
      final loader = FontLoader(family)
        ..addFont(rootBundle.load('assets/fonts/$family.ttf'));
      await loader.load();
    }
  });
  void setup(WidgetTester t, double width, [double scale = 1]) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      t.platformDispatcher.clearTextScaleFactorTestValue();
    });
  }

  testWidgets('signed out launch and OTP screens', (t) async {
    setup(t, 390);
    var now = DateTime(2026, 12, 26);
    final store = demo(clock: () => now);
    await t.pumpWidget(
      ProviderScope(
        overrides: [repository.overrideWith((_) => store)],
        child: const Bootstrap(),
      ),
    );
    await t.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/splash.png'),
        t.element(find.byKey(const Key('splash'))),
      ),
    );
    await t.pump(const Duration(milliseconds: 750));
    expect(find.byKey(const Key('splash')), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/splash.png'),
    );
    await t.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/login.png'),
        t.element(find.byKey(const Key('splash'))),
      ),
    );
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/login.png'),
    );
    await t.tap(find.text('Send OTP'));
    await t.pumpAndSettle();
    expect(store.challenge, isNull);
    await t.enterText(find.byKey(const Key('phone')), '9876544821');
    await t.tap(find.text('Send OTP'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('otp')), '48');
    now = now.add(const Duration(seconds: 6));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('00:24'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/otp.png'),
    );
    expect(find.text('+91 •••••• 4821'), findsOneWidget);
    await t.tap(find.text('Get help'));
    await t.pumpAndSettle();
    expect(find.textContaining('Demo OTP · 123456'), findsOneWidget);
    await t.tap(find.text('Got it'));
    await t.pumpAndSettle();
    await t.tap(find.text('Verify & Continue'));
    await t.pumpAndSettle();
    expect(find.text('Enter all six digits.'), findsOneWidget);
    expect(store.challenge!.attempts, 0);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(store.challenge, isNull);
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
  testWidgets('login keeps branding and actions clear of system insets', (
    t,
  ) async {
    setup(t, 390);
    t.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(t.view.resetViewPadding);
    await t.pumpWidget(StoreApp(demo()));
    await t.pumpAndSettle();
    final photo = t.getRect(find.byType(Image));
    expect(photo.top + photo.height * .052, greaterThan(47));
    expect(
      t.getBottomRight(find.text('Privacy Policy')).dy,
      lessThanOrEqualTo(810),
    );
  });
  testWidgets('login policies and guest access keep checkout private', (
    t,
  ) async {
    setup(t, 390);
    final store = demo();
    await t.pumpWidget(StoreApp(store));
    await t.pumpAndSettle();
    for (final label in ['Terms of Use', 'Privacy Policy']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
      expect(find.text('Demo policy'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
    }
    await t.tap(find.text('Continue as guest'));
    await t.pumpAndSettle();
    expect(find.text('New Arrivals'), findsOneWidget);
    expect(store.signed, isFalse);
    store.add(item(store, 'wallet'));
    await t.tap(find.text('Cart'));
    await t.pumpAndSettle();
    final checkout = find.textContaining('Checkout ·');
    await t.ensureVisible(checkout);
    await t.tap(checkout);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
    expect(store.signed, isFalse);
    expect(store.count, 1);
  });
  testWidgets('signed out deep links cannot bypass verification', (t) async {
    for (final path in [
      '/home',
      '/verify',
      '/account',
      '/orders',
      '/product/wallet',
      '/login?next=https://example.org',
    ]) {
      await t.pumpWidget(StoreApp(demo(), key: UniqueKey(), initial: path));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('phone')), findsOneWidget, reason: path);
      expect(find.byType(NavigationBar), findsNothing);
    }
  });
  testWidgets('valid session opens dashboard after splash', (t) async {
    final disk = Memory(), s = demo(disk: disk);
    login(s);
    await s.persist();
    await t.pumpWidget(
      ProviderScope(
        overrides: [repository.overrideWith((_) => demo(disk: disk))],
        child: const Bootstrap(),
      ),
    );
    expect(find.byKey(const Key('splash')), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('New Arrivals'), findsOneWidget);
    expect(find.text('Send OTP'), findsNothing);
  });
  testWidgets('restore error and retry', (t) async {
    final disk = Memory()..data = {};
    await t.pumpWidget(
      ProviderScope(
        overrides: [repository.overrideWith((_) => demo(disk: disk))],
        child: const Bootstrap(),
      ),
    );
    expect(find.byKey(const Key('splash')), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    disk.data = null;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
  });
  for (final width in [320, 390, 430, 768, 1024]) {
    testWidgets('layout $width', (t) async {
      setup(t, width.toDouble(), width == 320 ? 2 : 1);
      final s = demo();
      login(s);
      await t.pumpWidget(StoreApp(s));
      await t.pumpAndSettle();
      expect(find.text('AURELLE'), findsOneWidget);
      await t.tap(find.byIcon(Icons.grid_view_outlined));
      await t.pumpAndSettle();
      expect(find.text('View all Leather'), findsOneWidget);
      await t.tap(find.text('Jewellery'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Rings'));
      await t.tap(find.text('Rings'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Twist Ring'));
      await t.pumpAndSettle();
      await t.tap(find.text('Twist Ring'));
      await t.pumpAndSettle();
      expect(find.byType(Picker), findsOneWidget);
      await t.ensureVisible(find.widgetWithText(ChoiceChip, 'Gold'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'Gold'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('IN 10'));
      await t.pumpAndSettle();
      await t.tap(find.text('IN 10'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add to bag'));
      await t.pumpAndSettle();
      expect(s.count, 1);
    });
  }
  for (final e in {
    'home': '/home',
    'wallet': '/product/wallet',
    'ring': '/product/ring',
    'bag': '/cart',
    'checkout': '/checkout',
  }.entries) {
    testWidgets('golden ${e.key}', (t) async {
      setup(t, 390);
      final s = demo();
      login(s);
      address(s);
      s.add(item(s, 'wallet'));
      s.begin();
      if (e.key == 'home') s.add(item(s, 'pearl'));
      await t.pumpWidget(StoreApp(s, initial: e.value));
      if (e.key == 'home') {
        final context = t.element(find.byType(MaterialApp));
        await t.runAsync(() async {
          for (final asset in ['luxe', 'arrivals']) {
            await precacheImage(
              AssetImage('assets/images/$asset.png'),
              context,
            );
          }
        });
      }
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${e.key}.png'),
      );
    });
  }
  testWidgets('home shortcuts, wishlist, quick add and filters', (t) async {
    setup(t, 390);
    t.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(t.view.resetPadding);
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Save to wishlist').first);
    await t.pumpAndSettle();
    expect(s.list('saved'), contains('mira'));
    await t.tap(find.byTooltip('Add Pearl Drop Earrings'));
    await t.pumpAndSettle();
    expect(s.bag[item(s, 'pearl').id], 1);
    expect(s.bagBill.items, 189900);
    await t.tap(find.text('Bags'));
    await t.pumpAndSettle();
    expect(find.text('Handbags'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Filters'));
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });
  testWidgets('signed-in tabs, empty and missing views', (t) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/wishlist'));
    await t.pumpAndSettle();
    expect(find.text('Save your favourites'), findsOneWidget);
    await t.tap(find.text('Cart'));
    await t.pumpAndSettle();
    expect(find.text('Your bag is empty'), findsOneWidget);
    await t.pumpWidget(StoreApp(s, initial: '/product/gone', key: UniqueKey()));
    await t.pumpAndSettle();
    expect(find.text('Go home'), findsOneWidget);
  });
  testWidgets('search uses most recent debounce value', (t) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/search'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'wallet');
    await t.pump(const Duration(milliseconds: 200));
    await t.enterText(find.byType(TextField), 'ring');
    await t.pump(const Duration(milliseconds: 310));
    await t.pumpAndSettle();
    expect(find.text('Twist Ring'), findsOneWidget);
    expect(find.text('Alto Bifold Wallet'), findsNothing);
  });
}
