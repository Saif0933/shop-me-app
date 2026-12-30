import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_me/app/app.dart';
import 'package:shop_me/features/catalog.dart';
import 'package:shop_me/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'support.dart';

Future<void> tapText(WidgetTester t, String label) async {
  final target = find.text(label);
  if (target.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
      maxScrolls: 18,
    );
  }
  final finder = target.last;
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void runFlows({bool device = false}) {
  testWidgets('splash, mobile, OTP, dashboard, checkout and pending restart', (
    t,
  ) async {
    var time = DateTime(2026, 12, 26);
    final disk = Memory(), s = demo(disk: disk, clock: () => time);
    if (!device) {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 800);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        t.view.resetPhysicalSize();
        t.view.resetDevicePixelRatio();
        t.platformDispatcher.clearTextScaleFactorTestValue();
      });
    }
    s.add(item(s, 'wallet'));
    await t.pumpWidget(
      ProviderScope(
        overrides: [repository.overrideWith((_) => s)],
        child: const Bootstrap(),
      ),
    );
    expect(find.byKey(const Key('splash')), findsOneWidget);
    expect(find.byKey(const Key('phone')), findsNothing);
    await t.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    await t.enterText(find.byKey(const Key('phone')), '9876543210');
    await tapText(t, 'Send OTP');
    final old = s.challenge!.id;
    await tapText(t, 'Edit');
    await t.enterText(find.byKey(const Key('phone')), '8765432109');
    await tapText(t, 'Send OTP');
    expect(s.challenge!.id, isNot(old));
    final edited = s.challenge!.id;
    time = time.add(const Duration(seconds: 31));
    await t.pump(const Duration(seconds: 1));
    await tapText(t, 'Resend code');
    expect(s.verify(edited, '123456', 'login'), isNotNull);
    await t.enterText(find.byKey(const Key('otp')), '000000');
    await t.pumpAndSettle();
    await tapText(t, 'Verify & Continue');
    expect(s.signed, false);
    expect(find.textContaining('Incorrect code'), findsOneWidget);
    await t.enterText(find.byKey(const Key('otp')), '123456');
    await t.pumpAndSettle();
    await tapText(t, 'Verify & Continue');
    expect(find.text('Skip'), findsNothing);
    expect(s.signed, true);
    expect(find.byType(Home), findsOneWidget);
    expect(GoRouter.of(t.element(find.byType(Home))).canPop(), isFalse);
    expect(s.count, 1);
    await t.tap(find.byTooltip('Cart').first);
    await t.pumpAndSettle();
    expect(find.text('₹1,548'), findsOneWidget);
    await tapText(t, 'Proceed to Checkout');
    expect(find.text('Checkout'), findsOneWidget);
    address(s);
    await t.pumpAndSettle();
    await tapText(t, 'Continue to Payment');
    await tapText(t, 'View details');
    await tapText(t, 'Pending');
    await tapText(t, 'Pay ₹1,548');
    expect(s.pending, isNotNull);
    final restored = demo(disk: disk);
    await restored.restore();
    await t.pumpWidget(StoreApp(restored, key: UniqueKey()));
    await t.pumpAndSettle();
    await tapText(t, 'Check status');
    expect(restored.count, 0);
    await tapText(t, 'View order');
    expect(find.text('Confirmed'), findsWidgets);
  });
  testWidgets('search a ring, clear incompatible size and open gallery', (
    t,
  ) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/search'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'ring');
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    await tapText(t, 'Twist Ring');
    final gold = find.widgetWithText(ChoiceChip, 'Gold');
    await t.ensureVisible(gold);
    await t.pumpAndSettle();
    await t.tap(gold);
    await t.pumpAndSettle();
    await tapText(t, 'IN 10');
    await tapText(t, 'Silver');
    await tapText(t, 'Buy now');
    expect(s.count, 0);
    expect(find.text('Choose a size to continue'), findsOneWidget);
    await t.ensureVisible(find.byType(PageView).first);
    await t.pumpAndSettle();
    await t.tap(find.byType(PageView).first);
    await t.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    await t.tap(find.byType(BackButton).first);
    await t.pumpAndSettle();
    expect(find.text('Twist Ring'), findsOneWidget);
  });
  testWidgets('price example, coupon removal and blocked PIN', (t) async {
    final s = demo();
    login(s);
    address(s);
    s.change(item(s, 'wallet').id, 2);
    s.add(item(s, 'drops'));
    s.begin();
    await t.pumpWidget(StoreApp(s, initial: '/offers'));
    await t.pumpAndSettle();
    await tapText(t, 'Apply GIFT300');
    expect(s.bill.total, 374600);
    s.coupon('');
    address(s, '999999');
    expect(s.bill.total, 404600);
    await t.pumpWidget(StoreApp(s, key: UniqueKey(), initial: '/checkout'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Delivery unavailable for this PIN.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(s.block, contains('PIN'));
    expect(await s.submit('Success'), isNull);
  });
  testWidgets('failed attempt retains bag and retry confirms once', (t) async {
    final s = demo();
    login(s);
    address(s);
    s.add(item(s, 'wallet'));
    s.begin();
    s.requote();
    await t.pumpWidget(StoreApp(s, initial: '/checkout/payment'));
    await t.pumpAndSettle();
    await tapText(t, 'View details');
    await tapText(t, 'Failure');
    await tapText(t, 'Pay ₹1,548');
    expect(s.count, 1);
    await tapText(t, 'Retry or change method');
    await tapText(t, 'Pay ₹1,548');
    expect(s.count, 0);
    expect(s.rows('orders'), hasLength(3));
  });
  testWidgets('owned order return and sign out isolation', (t) async {
    final s = demo();
    login(s);
    final id = s.rows('orders').first['id'];
    await t.pumpWidget(StoreApp(s, initial: '/orders/$id'));
    await t.pumpAndSettle();
    await tapText(t, 'Return or exchange');
    await tapText(t, 'Alto Bifold Wallet');
    await tapText(t, 'Other');
    await tapText(t, 'Submit request');
    await tapText(t, 'Confirm');
    expect(s.rows('requests'), hasLength(1));
    expect(find.text('Approved'), findsOneWidget);
    s.logout();
    login(s, '8765432109');
    await t.pumpWidget(StoreApp(s, key: UniqueKey(), initial: '/orders/$id'));
    await t.pumpAndSettle();
    expect(find.text('This page is unavailable'), findsOneWidget);
  });
  testWidgets('isolated buy now and COD', (t) async {
    final s = demo();
    login(s);
    address(s);
    s.add(item(s, 'belt'));
    s.add(item(s, 'satchel'));
    await t.pumpWidget(StoreApp(s, initial: '/product/necklace'));
    await t.pumpAndSettle();
    await tapText(t, 'Buy now');
    await tapText(t, 'Continue to Payment');
    await tapText(t, 'Cash on Delivery');
    await tapText(t, 'Place COD order');
    expect(find.text('Due on delivery'), findsOneWidget);
    expect(s.count, 2);
  });
}
