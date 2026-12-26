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

  testWidgets('restore error and retry', (t) async {
    final disk = Memory()..data = {};
    await t.pumpWidget(
      ProviderScope(
        overrides: [repository.overrideWith((_) => demo(disk: disk))],
        child: const Bootstrap(),
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    disk.data = null;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(find.text('AURELLE'), findsOneWidget);
  });
  for (final width in [320, 390, 430, 768, 1024]) {
    testWidgets('layout $width', (t) async {
      setup(t, width.toDouble(), width == 320 ? 2 : 1);
      final s = demo();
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
      await t.pumpWidget(StoreApp(s, initial: e.value));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${e.key}.png'),
      );
    });
  }
  testWidgets('guest tabs, empty and missing views', (t) async {
    final s = demo();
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
    await t.pumpWidget(StoreApp(demo(), initial: '/search'));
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
