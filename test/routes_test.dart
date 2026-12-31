import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_me/app/app.dart';
import 'package:shop_me/features/catalog.dart' show Categories, Home;
import 'support.dart';
import 'flows.dart';

void main() {
  testWidgets('system back returns to Home from every other tab root', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/home'));
    await t.pumpAndSettle();
    for (final tab in tabs.skip(1)) {
      expect(find.byTooltip(tab), findsOneWidget, reason: tab);
      await t.tap(find.byTooltip(tab));
      await t.pumpAndSettle();
      expect(find.byType(Home), findsNothing, reason: tab);
      expect(await t.binding.handlePopRoute(), isTrue, reason: tab);
      await t.pumpAndSettle();
      expect(find.byType(Home), findsOneWidget, reason: tab);
    }
    expect(await t.binding.handlePopRoute(), isFalse);
  });

  testWidgets('system back pops nested pages before returning to Home', (
    t,
  ) async {
    final s = demo();
    login(s);
    await t.pumpWidget(
      StoreApp(s, initial: '/categories/products?category=Rings'),
    );
    await t.pumpAndSettle();
    expect(find.text('Twist Ring'), findsOneWidget);
    await tapText(t, 'Twist Ring');
    expect(find.text('Add to bag'), findsOneWidget);
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(find.text('Twist Ring'), findsOneWidget);
    expect(find.text('Add to bag'), findsNothing);
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(find.byType(Categories), findsOneWidget);
    expect(await t.binding.handlePopRoute(), isTrue);
    await t.pumpAndSettle();
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('address form keeps all required fields and deletes selection', (
    t,
  ) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/addresses'));
    await t.pumpAndSettle();
    await tapText(t, 'Add New Address');
    await tapText(t, 'Save address');
    expect(s.selected, isNull);
    const data = [
      'Demo shopper',
      '9876543210',
      '400001',
      '12 Sample Lane',
      'Centre',
      'Mumbai',
      'Maharashtra',
    ];
    for (final (i, value) in data.indexed) {
      final input = find.byType(TextFormField).at(i);
      await t.ensureVisible(input);
      await t.enterText(input, value);
      await t.pumpAndSettle();
    }
    await tapText(t, 'Save address');
    expect(s.selected?['PIN'], '400001');
    await tapText(t, 'Delete');
    await tapText(t, 'Delete');
    expect(s.selected, isNull);
  });
  testWidgets('fresh OTP and explicit account deletion', (t) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/account/delete'));
    await t.pumpAndSettle();
    await tapText(t, 'Request deletion OTP');
    await t.enterText(find.byKey(const Key('otp')), '123456');
    await t.pumpAndSettle();
    await tapText(t, 'Verify');
    expect(s.signed, true);
    await tapText(t, 'Delete account');
    expect(s.signed, false);
  });
  testWidgets(
    'route matrix, account, addresses, order actions, support and policies',
    (t) async {
      final s = demo();
      login(s);
      address(s);
      s.add(item(s, 'wallet'));
      s.begin();
      s.requote();
      final id = s.rows('orders').first['id'];
      for (final path in [
        '/account',
        '/account/edit',
        '/settings',
        '/account/delete',
        '/addresses',
        '/addresses/edit',
        '/orders',
        '/orders/$id',
        '/orders/$id/track',
        '/orders/$id/cancel',
        '/orders/$id/return',
        '/orders/$id/review',
        '/help',
        '/notifications',
        '/policies/privacy',
        '/product/wallet/reviews',
        '/product/wallet/gallery',
        '/offers',
        '/checkout/payment',
        '/collection/edit',
        '/products',
        '/categories',
      ]) {
        await t.pumpWidget(StoreApp(s, key: UniqueKey(), initial: path));
        await t.pumpAndSettle();
        expect(
          find.text('This page is unavailable'),
          findsNothing,
          reason: path,
        );
        expect(t.takeException(), isNull, reason: path);
      }
    },
  );
  testWidgets('wishlist variant, save, undo and bag edit', (t) async {
    Future<void> selectColour(String colour) async {
      final chip = find.widgetWithText(ChoiceChip, colour);
      await t.ensureVisible(chip);
      await t.pumpAndSettle();
      await t.tap(chip);
      await t.pumpAndSettle();
      expect(t.widget<ChoiceChip>(chip).selected, isTrue);
    }

    final s = demo();
    login(s);
    s.save('wallet');
    await t.pumpWidget(StoreApp(s, initial: '/wishlist'));
    await t.pumpAndSettle();
    await tapText(t, 'Move to bag');
    await selectColour('Tan');
    await tapText(t, 'Confirm');
    expect(s.count, 1);
    expect(s.list('saved'), isEmpty);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.text('Cart'));
    await t.pumpAndSettle();
    await tapText(t, 'Edit');
    await selectColour('Black');
    await tapText(t, 'Confirm');
    expect(s.sku(s.bag.keys.first).finish, 'Black');
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    final remove = find.byTooltip('Remove');
    await t.ensureVisible(remove);
    await t.pumpAndSettle();
    await t.tap(remove);
    await t.pumpAndSettle();
    expect(s.count, 0);
    await tapText(t, 'Undo');
    expect(s.count, 1);
  });
  testWidgets('filters, sorting, tab retention and pagination', (t) async {
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/home'));
    await t.pumpAndSettle();
    await tapText(t, 'Leather');
    await tapText(t, 'Filters');
    await tapText(t, 'In stock');
    final sheet = find.byType(BottomSheet);
    await t.scrollUntilVisible(
      find.text('Show results'),
      250,
      scrollable: find
          .descendant(of: sheet, matching: find.byType(Scrollable))
          .first,
    );
    await tapText(t, 'Show results');
    await tapText(t, 'Sort');
    await tapText(t, 'Price low to high');
    expect(find.textContaining('12 products'), findsOneWidget);
    await t.tap(find.text('Cart'));
    await t.pumpAndSettle();
    await t.tap(find.text('Home'));
    await t.pumpAndSettle();
    expect(find.textContaining('Price low to high'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Load more'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapText(t, 'Load more');
    await t.pumpAndSettle();
    expect(find.text('Load more'), findsNothing);
  });
  testWidgets(
    'support retains draft offline, inbox read, settings and sign-out',
    (t) async {
      final s = demo();
      login(s);
      await t.pumpWidget(StoreApp(s, initial: '/help'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byType(TextFormField).last,
        'Can you check my order?',
      );
      s.toggleOffline();
      await t.pumpAndSettle();
      await tapText(t, 'Submit');
      expect(find.textContaining('Reconnect and retry'), findsOneWidget);
      await tapText(t, 'Retry');
      await tapText(t, 'Submit');
      expect(s.rows('tickets'), hasLength(1));
      await t.pumpWidget(
        StoreApp(s, key: UniqueKey(), initial: '/notifications'),
      );
      await t.pumpAndSettle();
      await t.tap(find.textContaining('Delivered').first);
      await t.pumpAndSettle();
      expect(s.list('read'), hasLength(1));
      await t.pumpWidget(StoreApp(s, key: UniqueKey(), initial: '/settings'));
      await t.pumpAndSettle();
      await tapText(t, 'Sign out');
      await tapText(t, 'Sign out');
      expect(s.signed, false);
      expect(find.byKey(const Key('phone')), findsOneWidget);
      expect(find.text('New Arrivals'), findsNothing);
    },
  );
  test('split shipments, cancellation and revised line prices', () async {
    final s = demo();
    login(s);
    address(s);
    s.change(item(s, 'passport').id, 2);
    s.add(item(s, 'belt'));
    s.begin();
    s.update({'accepted': true});
    s.requote();
    expect(s.revisedSubtotal, 139900 * 2 + 189900);
    await s.submit('Success');
    final order = s.rows('orders').first;
    final id = order['id'];
    final belt = item(s, 'belt').id;
    s.advance(id, belt);
    expect(s.request(id, belt, 'cancel', 1, 'Other'), isNull);
    expect(
      s.request(id, item(s, 'passport').id, 'cancel', 2, 'Other'),
      isNotNull,
    );
    expect(order['status'], 'Packed');
    for (int i = 0; i < 3; i++) {
      s.advance(id, belt);
    }
    expect(order['status'], 'Delivered');
    expect(s.eligible(order, order['lines'][1], 'return'), true);
  });
}
