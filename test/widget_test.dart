import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_me/app/app.dart';
import 'package:shop_me/core/commerce.dart';
import 'package:shop_me/demo/gateway.dart';
import 'package:shop_me/features/edit_profile.dart';
import 'package:shop_me/features/product.dart';
import 'package:shop_me/shared/profile_photo.dart';
import 'package:shop_me/shared/ui.dart' show GoRoute, GoRouter, Scope, theme;
import 'package:shop_me/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'support.dart';

class _FreeDelivery extends DemoGateway {
  @override
  Bill bill(int amount, String code, int now) =>
      Bill(amount, super.bill(amount, code, now).savings, 0);
}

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

  testWidgets('edit profile layout and save changes', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final disk = Memory();
    final s = demo(disk: disk);
    login(s, '9876544821');
    s.update({'name': 'Ananya Roy', 'email': 'ananya@example.com'});
    await t.pumpWidget(StoreApp(s, initial: '/account'));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['portrait', 'satin']) {
        await precacheImage(
          AssetImage('assets/images/account-$asset.jpg'),
          context,
        );
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/edit_profile.png'),
    );
    expect(find.text('+91 •••••• 4821'), findsOneWidget);
    expect(find.textContaining('9876544821'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(2));
    await t.enterText(find.byType(TextFormField).first, '   ');
    await t.enterText(find.byType(TextFormField).last, 'invalid');
    await t.tap(find.text('Save Changes'));
    await t.pumpAndSettle();
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Check your email address'), findsOneWidget);
    expect(s.user['name'], 'Ananya Roy');
    await t.enterText(find.byType(TextFormField).first, ' Ananya Rao ');
    await t.enterText(find.byType(TextFormField).last, '');
    await t.pumpAndSettle();
    await t.tap(find.text('Save Changes'));
    await t.pumpAndSettle();
    expect(find.text('Ananya Rao'), findsOneWidget);
    await s.persist();
    final restored = demo(disk: disk);
    await restored.restore();
    expect(restored.user['name'], 'Ananya Rao');
    expect(restored.user['email'], '');
    expect(restored.phone, '+919876544821');
  });

  testWidgets('edit profile photo preview, save, restore and reset', (t) async {
    setup(t, 390);
    final disk = Memory();
    final s = demo(disk: disk);
    login(s);
    s.update({'name': 'Ananya Roy'});
    final photo = await t.runAsync(() async {
      final data = await rootBundle.load('assets/images/account-portrait.jpg');
      return profileThumbnail(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    });
    expect(photo, isNotNull);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => EditProfile(pickPhoto: (_) async => photo),
        ),
        GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      Scope(
        s,
        child: MaterialApp.router(theme: theme(), routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
    Future<void> tap(String text) async {
      final target = find.text(text);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('Change photo');
    await tap('Choose photo');
    expect(s.user['photo'], isNull);
    expect(
      t
          .widgetList<Image>(find.byType(Image))
          .any((i) => i.image is MemoryImage),
      isTrue,
    );
    await tap('Save Changes');
    await s.persist();
    final restored = demo(disk: disk);
    await restored.restore();
    expect(restored.user['photo'], photo);
    router.go('/');
    await t.pumpAndSettle();
    await tap('Change photo');
    await tap('Use default photo');
    await tap('Cancel');
    expect(s.user['photo'], photo);
    router.go('/');
    await t.pumpAndSettle();
    await tap('Change photo');
    await tap('Use default photo');
    await tap('Save Changes');
    expect(s.user['photo'], isNull);
  });

  testWidgets('edit profile cancel on small screens', (t) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    s.update({'name': 'Demo shopper', 'email': 'old@example.com'});
    await t.pumpWidget(StoreApp(s, initial: '/account'));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Change profile photo'));
    await t.pumpAndSettle();
    expect(find.text('Choose photo'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Discard this');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Cancel'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('My Account'), findsOneWidget);
    expect(s.user['name'], 'Demo shopper');
    expect(s.user['email'], 'old@example.com');
    expect(t.takeException(), isNull);
  });

  testWidgets('categories layout and shopping links', (t) async {
    setup(t, 449);
    t.view.physicalSize = const Size(449, 876);
    final s = demo();
    login(s);
    s.add(item(s, 'wallet'));
    s.add(item(s, 'belt'));
    await t.pumpWidget(StoreApp(s, initial: '/categories'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['tiles', 'leather', 'jewellery', 'sets']) {
        await precacheImage(
          AssetImage('assets/images/category-$asset.jpg'),
          context,
        );
      }
    });
    await t.pumpAndSettle();
    expect(
      t.getBottomLeft(find.text('Jewellery Sets')).dy,
      lessThan(t.getTopLeft(find.text('Cart')).dy),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/categories.png'),
    );
    for (final (target, heading) in [
      (find.text('Shop all').first, 'Leather'),
      (find.text('Shop all').last, 'Jewellery'),
      (find.text('Crossbody'), 'Crossbody bags'),
      (find.text('Jewellery Sets'), 'Jewellery sets'),
    ]) {
      await t.tap(target);
      await t.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
      await t.pageBack();
      await t.pumpAndSettle();
    }
    await t.tap(find.byTooltip('Search'));
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Shopping bag'));
    await t.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
  });

  for (final (label, file) in [
    ('Write a review', 'order_review'),
    ('Return or exchange', 'return_order'),
    ('Get help', 'order_help'),
  ]) {
    testWidgets('order service $label', (t) async {
      setup(t, 426);
      t.view.physicalSize = const Size(426, 923);
      final s = demo();
      login(s);
      final o = s.rows('orders').first;
      await t.pumpWidget(StoreApp(s, initial: "/orders/${o['id']}"));
      final context = t.element(find.byType(MaterialApp));
      await t.runAsync(() async {
        for (final asset in [
          'catalog.png',
          'order-delivered.jpg',
          'account-satin.jpg',
        ]) {
          await precacheImage(AssetImage('assets/images/$asset'), context);
        }
      });
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.text(label));
      if (file == 'order_review') {
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.text('Order Details'), findsOneWidget);
        await tap(find.text('Submit review'));
        expect(s.rows('reviews'), isEmpty);
        await tap(find.byTooltip('1 star'));
        await tap(find.byTooltip('Change item'));
        await tap(find.textContaining(o['lines'][1]['name']).last);
        expect(find.text('Tap a star to rate'), findsOneWidget);
        await tap(find.byTooltip('5 stars'));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$file.png'),
      );
      if (file == 'order_review') {
        await tap(find.text('Submit review'));
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text('Order Details'), findsOneWidget);
        expect(s.rows('reviews').single['stars'], 5);
        expect(s.rows('reviews').single['sku'], o['lines'][1]['id']);
      }
    });
  }

  testWidgets('order service exchange with large text on a narrow phone', (
    t,
  ) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    final order = s.rows('orders').last;
    await t.pumpWidget(StoreApp(s, initial: "/orders/${order['id']}/return"));
    await t.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    final replacement = item(s, 'belt');
    await tap(find.text('Exchange · ${replacement.size}'));
    await tap(find.text('Wrong size'));
    await tap(find.text('Submit request'));
    await tap(find.text('Confirm'));
    final request = s.rows('requests').single;
    expect(request['kind'], 'Exchange');
    expect(request['replacement'], replacement.id);
    expect(request['refund'], 0);
  });

  testWidgets('order service hides expired return while details stay open', (
    t,
  ) async {
    setup(t, 426);
    var now = DateTime(2026, 12, 26);
    final s = demo(clock: () => now);
    login(s);
    final o = s.rows('orders').first;
    o['lines'][0]['delivered'] = now
        .subtract(const Duration(days: 7))
        .add(const Duration(seconds: 5))
        .millisecondsSinceEpoch;
    await t.pumpWidget(StoreApp(s, initial: "/orders/${o['id']}"));
    await t.pumpAndSettle();
    expect(find.text('Return or exchange'), findsOneWidget);
    now = now.add(const Duration(seconds: 5));
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(find.text('Return or exchange'), findsNothing);
    expect(find.text('Write a review'), findsOneWidget);
  });
  testWidgets('delivered order details from View Details', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo();
    login(s);
    final order = s.rows('orders').first;
    await t.pumpWidget(StoreApp(s, initial: '/orders'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['catalog.png', 'order-delivered.jpg']) {
        await precacheImage(AssetImage('assets/images/$asset'), context);
      }
    });
    await t.pumpAndSettle();
    await t.tap(find.text('View Details').first);
    await t.pumpAndSettle();
    expect(find.text('Order Details'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/delivered.png'),
    );
    expect(find.text('₹2,547'), findsOneWidget);
    expect(find.text('+91 •••••• 3210'), findsOneWidget);
    expect(find.textContaining('9876543210'), findsNothing);
    await t.tap(find.text('Track order'));
    await t.pumpAndSettle();
    expect(find.text('Tracking'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Write a review'));
    await t.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await t.tap(find.byTooltip('Close review'));
    await t.pumpAndSettle();
    await t.tap(find.text('Buy again').first);
    await t.pumpAndSettle();
    expect(
      find.text('Add Alto Bifold Wallet (Tan) for ₹1,499?'),
      findsOneWidget,
    );
    expect(s.count, 0);
    await t.tap(find.text('Add to bag'));
    await t.pumpAndSettle();
    expect(s.bag[order['lines'][0]['id']], 1);
    expect(find.text('₹2,547'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Order support'));
    await t.pumpAndSettle();
    expect(find.text('Help'), findsOneWidget);
    expect(find.text(order['id']), findsOneWidget);
  });

  testWidgets(
    'delivered order details adapt to large text and cancelled lines',
    (t) async {
      setup(t, 320, 2);
      final s = demo();
      login(s);
      final order = s.rows('orders').first;
      order['lines'][0]['stage'] = 'Cancelled';
      order['lines'][0]['used'] = 1;
      order['lines'][0]['price'] = 139900;
      order['gift'] = 'Happy birthday!';
      await t.pumpWidget(StoreApp(s, initial: "/orders/${order['id']}"));
      await t.pumpAndSettle();
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Buy again at ₹1,499'), findsOneWidget);
      expect(find.text('Return or exchange'), findsNothing);
      expect(find.textContaining('Happy birthday!'), findsOneWidget);
      await t.ensureVisible(find.text('Get help'));
      await t.pumpAndSettle();
      expect(find.text('Get help').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('orders list, search, filters, details, tracking and ratings', (
    t,
  ) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo(
      gateway: _FreeDelivery(),
      clock: () => DateTime(2026, 12, 28),
    );
    login(s);
    address(s);
    final past = s.rows('orders').first;
    past['id'] = 'AU1014';
    past['time'] = DateTime(2026, 12, 14).millisecondsSinceEpoch;
    past['delivered'] = DateTime(2026, 12, 18).millisecondsSinceEpoch;
    past['lines'] = [
      {
        ...past['lines'].first as Map<String, dynamic>,
        'name': 'Clara Wallet',
        'options': 'Cognac',
        'price': 129900,
      },
    ];
    past['bill'] = const Bill(129900, 0, 0).json;
    s.update({
      'orders': [past],
    });
    s.add(item(s, 'mira'));
    s.add(item(s, 'pearl'));
    s.begin();
    s.requote();
    await s.submit('Success');
    final active = s.rows('orders').first;
    active['id'] = 'AU1028';
    active['status'] = 'Shipped';
    await t.pumpWidget(StoreApp(s, initial: '/orders'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['catalog', 'arrivals']) {
        await precacheImage(AssetImage('assets/images/$asset.png'), context);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/orders.png'),
    );
    Future<void> tap(Finder target) async {
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap(find.text('Track Order'));
    expect(find.text('Tracking'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.text('Active'));
    expect(find.text('Clara Wallet'), findsNothing);
    await tap(find.text('View Details'));
    expect(find.text('#AU1028'), findsOneWidget);
    expect(find.text('31 Dec–4 Jan'), findsOneWidget);
    expect(find.text('Cancel items'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.text('Delivered').first);
    expect(find.text('Track Order'), findsNothing);
    await tap(find.text('Rate Order'));
    expect(find.byType(BottomSheet), findsOneWidget);
    await t.tap(find.byTooltip('Close review'));
    await t.pumpAndSettle();
    await tap(find.text('Cancelled'));
    expect(find.text('No matching orders.'), findsOneWidget);
    await tap(find.text('All'));
    await tap(find.byTooltip('Search orders'));
    await t.enterText(find.byType(TextField), 'hoULder');
    await t.pumpAndSettle();
    expect(find.text('Track Order'), findsOneWidget);
    expect(find.text('Rate Order'), findsNothing);
    await t.enterText(find.byType(TextField), '#AU1014');
    await t.pumpAndSettle();
    expect(find.text('Clara Wallet'), findsOneWidget);
    expect(find.text('Track Order'), findsNothing);
    await tap(find.byTooltip('Close search'));
    await tap(find.byTooltip('Filter orders'));
    await tap(find.text('Oldest first'));
    await tap(find.text('Apply filters'));
    expect(
      t.getTopLeft(find.text('Clara Wallet')).dy,
      lessThan(t.getTopLeft(find.text('Mira Shoulder Bag')).dy),
    );
  });

  testWidgets('orders list with large text, cancelled and reviewed items', (
    t,
  ) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    final orders = s.rows('orders');
    orders.first['status'] = 'Out for delivery';
    final past = orders.last;
    expect(s.review(past, past['lines'].first, 5, 'Very good'), isTrue);
    await t.pumpWidget(StoreApp(s, initial: '/orders'));
    await t.pumpAndSettle();
    expect(find.text('Out for delivery'), findsOneWidget);
    await t.tap(find.text('Delivered').first);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('View Details'));
    await t.pumpAndSettle();
    expect(find.text('Rate Order'), findsNothing);
    await t.ensureVisible(find.text('Cancelled'));
    await t.pumpAndSettle();
    orders.first['status'] = 'Cancelled';
    await t.tap(find.text('Cancelled'));
    await t.pumpAndSettle();
    expect(find.text('Order #${orders.first['id']}'), findsOneWidget);
    expect(find.text('Rate Order'), findsNothing);
    expect(find.text('Track Order'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'saved addresses select a delivery address independently of default',
    (t) async {
      setup(t, 426);
      t.view.physicalSize = const Size(426, 923);
      final s = demo();
      login(s);
      const common = {
        'Recipient': 'Ananya Roy',
        'Mobile': '+919876544821',
        'City': 'Kolkata',
        'State': 'West Bengal',
      };
      s.address({
        ...common,
        'Type': 'Work',
        'House and street': 'Tower B, Sector V',
        'Locality': 'Salt Lake',
        'PIN': '700091',
      });
      s.address({
        ...common,
        'Type': 'Home',
        'House and street': '24 Strand Road',
        'PIN': '700001',
        'default': true,
      });
      final home = s.selected!['id'];
      s.add(item(s, 'mira'));
      s.begin();
      await t.pumpWidget(StoreApp(s, initial: '/checkout'));
      await t.pumpAndSettle();
      await t.tap(find.text('Change'));
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/addresses.png'),
      );
      expect(find.text('SAVED ADDRESSES (2)'), findsOneWidget);
      expect(find.text('+91 •••••• 4821'), findsNWidgets(2));
      expect(find.textContaining('9876544821'), findsNothing);
      await t.tap(find.text('Work'));
      await t.pumpAndSettle();
      expect(s.selected?['id'], home);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(s.selected?['id'], home);
      await t.tap(find.text('Change'));
      await t.pumpAndSettle();
      await t.tap(find.text('Work'));
      await t.pumpAndSettle();
      await t.tap(find.text('Deliver to this address'));
      await t.pumpAndSettle();
      expect(s.selected?['PIN'], '700091');
      expect(s.user['default'], home);
      expect(
        find.textContaining('Kolkata, West Bengal 700091'),
        findsOneWidget,
      );
    },
  );

  testWidgets('saved addresses support large text and editing', (t) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    address(s);
    await t.pumpWidget(StoreApp(s, initial: '/addresses'));
    await t.pumpAndSettle();
    expect(find.text('Deliver to this address').hitTestable(), findsOneWidget);
    await t.ensureVisible(find.text('Edit'));
    await t.pumpAndSettle();
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(find.text('Delivery address'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'Edited recipient');
    await t.pumpAndSettle();
    final locality = find.widgetWithText(TextFormField, 'Locality');
    await t.ensureVisible(locality);
    await t.pumpAndSettle();
    await t.enterText(locality, 'Fort');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Save address'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save address'));
    await t.pumpAndSettle();
    expect(s.selected?['Recipient'], 'Edited recipient');
    expect(find.text('Delivery address'), findsNothing);
    expect(find.text('Edited recipient'), findsOneWidget);
  });

  testWidgets(
    'order confirmation shows purchased items, delivery and payment',
    (t) async {
      setup(t, 426);
      t.view.physicalSize = const Size(426, 923);
      final s = demo(
        gateway: _FreeDelivery(),
        clock: () => DateTime(2028, 12, 28),
      );
      login(s);
      s.address({
        'Recipient': 'Ananya Roy',
        'Type': 'Home',
        'House and street': '24 Strand Road',
        'City': 'Kolkata',
        'State': 'West Bengal',
        'PIN': '700001',
        'Mobile': '9876543210',
      });
      s.add(item(s, 'mira'));
      s.add(item(s, 'pearl'));
      s.begin();
      s.requote();
      final path = await s.submit('Success');
      final id = s.rows('orders').first['id'];
      expect(s.count, 0);
      await t.pumpWidget(StoreApp(s, initial: path));
      final context = t.element(find.byType(MaterialApp));
      await t.runAsync(() async {
        for (final asset in ['order-confirmed.jpg', 'arrivals.png']) {
          await precacheImage(AssetImage('assets/images/$asset'), context);
        }
      });
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/order_confirmed.png'),
      );
      expect(find.text('Order #$id'), findsOneWidget);
      expect(find.textContaining('2 items'), findsOneWidget);
      expect(find.text('₹5,398'), findsOneWidget);
      expect(find.text('2–4 Jan'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.textContaining('9876543210'), findsNothing);
      final messenger = t.binding.defaultBinaryMessenger;
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await t.tap(find.byTooltip('Copy order ID'));
      await t.pumpAndSettle();
      expect(copied, id);
      expect(find.text('Order ID copied'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await t.tap(find.text('Track order'));
      await t.pumpAndSettle();
      expect(find.text('Tracking'), findsOneWidget);
      expect(find.textContaining('SH-$id-'), findsNWidgets(2));
      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Order support'));
      await t.pumpAndSettle();
      expect(find.text(id), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.text('Continue shopping'));
      await t.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
    },
  );

  testWidgets('active order details from View order', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo(
      gateway: _FreeDelivery(),
      clock: () => DateTime(2028, 12, 28),
    );
    login(s);
    s.address({
      'Recipient': 'Ananya Roy',
      'Type': 'Home',
      'House and street': '24 Strand Road',
      'City': 'Kolkata',
      'State': 'West Bengal',
      'PIN': '700001',
      'Mobile': '9876544821',
    });
    s.add(item(s, 'mira'));
    s.add(item(s, 'pearl'));
    s.begin();
    s.requote();
    final path = await s.submit('Success');
    final order = s.rows('orders').first;
    final id = order['id'];
    await t.pumpWidget(StoreApp(s, initial: path));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['order-progress.jpg', 'arrivals.png']) {
        await precacheImage(AssetImage('assets/images/$asset'), context);
      }
    });
    await t.pumpAndSettle();
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('View order'));
    expect(find.text('Order Details'), findsOneWidget);
    expect(find.text('#$id'), findsOneWidget);
    expect(find.text('2–4 Jan'), findsOneWidget);
    expect(find.text('₹5,398'), findsNWidgets(2));
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.textContaining('9876544821'), findsNothing);
    expect(find.text('+91 •••••• 4821'), findsOneWidget);
    expect(find.text('Return or exchange'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/order_details.png'),
    );
    await tap(find.text('Track order'));
    expect(find.textContaining('SH-$id-'), findsNWidgets(2));
    await tap(find.text('Advance demo shipment').first);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Packed'), findsNWidgets(2));
    await tap(find.text('Cancel items'));
    expect(find.text('Cancellation'), findsOneWidget);
    expect(find.text('No eligible items remaining'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.text('Get help'));
    expect(find.text(id), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    for (int i = 0; i < 3; i++) {
      s.advance(id, order['lines'][0]['id']);
    }
    await t.pumpAndSettle();
    expect(find.text('Return or exchange'), findsOneWidget);
    await tap(find.text('Write a review'));
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('order confirmation supports COD and large text', (t) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    address(s);
    s.add(item(s, 'wallet'));
    s.begin();
    s.update({'method': 'COD'});
    s.requote();
    final path = await s.submit('Success');
    await t.pumpWidget(StoreApp(s, initial: path));
    await t.pumpAndSettle();
    expect(find.text('Due on delivery'), findsOneWidget);
    expect(find.text('Paid'), findsNothing);
    expect(find.text('₹1,548'), findsOneWidget);
    await t.ensureVisible(find.text('View order'));
    await t.tap(find.text('View order'));
    await t.pumpAndSettle();
    expect(find.text('Confirmed'), findsWidgets);
    expect(find.text('Order total'), findsOneWidget);
    expect(find.text('Total paid'), findsNothing);
    expect(find.textContaining('Due on delivery'), findsOneWidget);
    final o = s.rows('orders').first;
    final line = o['lines'].first;
    line['delay'] = 'Delivery delayed';
    s.changed();
    await t.pumpAndSettle();
    expect(find.text('Delivery delayed'), findsOneWidget);
    final ref = s.request(o['id'], line['id'], 'cancel', 1, 'Other');
    expect(ref, isNotNull);
    await t.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancel items'), findsNothing);
    expect(find.textContaining('Due on delivery'), findsNothing);
    expect(find.textContaining(ref!), findsOneWidget);
  });

  testWidgets('payment layout, details, payment methods and UPI app', (
    t,
  ) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 924);
    final s = demo(gateway: _FreeDelivery());
    login(s);
    address(s, '700001');
    s.add(item(s, 'mira'));
    s.add(item(s, 'pearl'));
    s.begin();
    s.requote();
    await t.pumpWidget(StoreApp(s, initial: '/checkout/payment'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final name in [
        'banner.jpg',
        'upi.png',
        'google.png',
        'phonepe.png',
        'paytm.png',
        'visa.png',
        'mastercard.png',
        'rupay.png',
      ]) {
        await precacheImage(AssetImage('assets/images/payment-$name'), context);
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/payment.png'),
    );
    expect(find.text('Pay ₹5,398'), findsOneWidget);
    expect(find.text('Cash on Delivery').hitTestable(), findsOneWidget);
    Future<void> tap(String label) async {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }

    await tap('View details');
    expect(find.text('Mira Shoulder Bag'), findsOneWidget);
    expect(find.text('Pearl Drop Earrings'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
    await t.tap(find.byType(CloseButton));
    await t.pumpAndSettle();
    await tap('Cash on Delivery');
    expect(s.user['method'], 'UPI');
    expect(find.text('COD unavailable above ₹5,000.'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    for (final (label, value) in [
      ('Credit / Debit Card', 'Cards'),
      ('Net Banking', 'Net banking'),
      ('Wallets', 'Wallets'),
      ('EMI', 'EMI'),
      ('UPI', 'UPI'),
    ]) {
      await tap(label);
      expect(s.user['method'], value);
    }
    for (final app in ['Paytm', 'Other UPI', 'Google Pay', 'PhonePe']) {
      await tap(app);
      expect(s.user['upiApp'], app);
    }
    await tap('Pay ₹5,398');
    expect(find.text('Order confirmed'), findsWidgets);
    expect(s.rows('orders').first['upiApp'], 'PhonePe');
  });

  testWidgets('payment expiry blocks payment and returns to review', (t) async {
    setup(t, 390);
    var now = DateTime(2026, 12, 26);
    final s = demo(clock: () => now);
    login(s);
    address(s);
    s.add(item(s, 'wallet'));
    s.begin();
    s.requote();
    await t.pumpWidget(StoreApp(s, initial: '/checkout/payment'));
    await t.pumpAndSettle();
    now = now.add(const Duration(minutes: 5));
    await t.pump(const Duration(seconds: 1));
    final button = find.widgetWithText(FilledButton, 'Pay ₹1,548');
    expect(t.widget<FilledButton>(button).onPressed, isNull);
    await t.ensureVisible(find.text('Review order'));
    await t.tap(find.text('Review order'));
    await t.pumpAndSettle();
    expect(find.text('Continue to Payment'), findsOneWidget);
    expect(s.count, 1);
  });

  testWidgets('checkout review with free delivery', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo(
      gateway: _FreeDelivery(),
      clock: () => DateTime(2028, 12, 28),
    );
    login(s);
    s.address({
      'Recipient': 'Ananya Roy',
      'Type': 'Home',
      'House and street': '24 Strand Road',
      'City': 'Kolkata',
      'State': 'West Bengal',
      'PIN': '700001',
      'Mobile': '+919876544821',
    });
    s.add(item(s, 'mira'));
    s.add(item(s, 'pearl'));
    s.begin();
    await t.pumpWidget(StoreApp(s, initial: '/checkout'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/arrivals.png'),
        context,
      ),
    );
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/checkout_review.png'),
    );
    expect(find.text('Secure checkout'), findsOneWidget);
    for (final label in [
      'Gift message (optional)',
      'Shipping policy',
      'Cancellations',
      'Returns',
      'Return or exchange within',
      'No returns or exchanges',
    ]) {
      expect(find.textContaining(label), findsNothing);
    }
    expect(find.text('+91 •••••• 4821'), findsOneWidget);
    expect(find.textContaining('9876544821'), findsNothing);
    expect(find.textContaining('2–4 Jan'), findsOneWidget);
    expect(find.text('₹5,398'), findsNWidgets(2));
    await t.tap(find.text('Change'));
    await t.pumpAndSettle();
    expect(find.text('My Addresses'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Apply coupon'));
    await t.pumpAndSettle();
    await t.tap(find.text('Apply GIFT300'));
    await t.pumpAndSettle();
    expect(find.text('₹5,098'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.text('Continue to Payment'));
    await t.pumpAndSettle();
    expect(find.text('Pay ₹5,098'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
  });

  testWidgets('checkout requires acceptance after a price change', (t) async {
    setup(t, 320, 2);
    final s = demo();
    login(s);
    address(s);
    s.add(item(s, 'passport'));
    s.begin();
    await t.pumpWidget(StoreApp(s, initial: '/checkout'));
    await t.pumpAndSettle();
    expect(find.text('Accept the revised price to continue.'), findsOneWidget);
    expect(find.text('₹1,448'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Continue to Payment');
    expect(t.widget<FilledButton>(button).onPressed, isNull);
    final accept = find.byType(Checkbox);
    await t.ensureVisible(accept);
    await t.pumpAndSettle();
    await t.tap(accept);
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(button).onPressed, isNotNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('cart with free delivery', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo(gateway: _FreeDelivery());
    login(s);
    address(s, '700001');
    s.add(item(s, 'mira'));
    s.add(item(s, 'pearl'));
    await t.pumpWidget(StoreApp(s, initial: '/cart'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/arrivals.png'),
        context,
      ),
    );
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/cart.png'),
    );
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('₹5,398'), findsNWidgets(2));
    await t.tap(find.byTooltip('Increase').first);
    await t.pumpAndSettle();
    expect(find.text('Subtotal (3 items)'), findsOneWidget);
    expect(find.text('₹8,897'), findsNWidgets(2));
    await t.tap(find.byTooltip('Decrease').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Save').last);
    await t.pumpAndSettle();
    expect(s.count, 1);
    expect(s.list('saved'), ['pearl']);
    await t.tap(find.text('Change'));
    await t.pumpAndSettle();
    expect(find.text('My Addresses'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Apply Coupon'));
    await t.pumpAndSettle();
    await t.tap(find.text('Apply GIFT300'));
    await t.pumpAndSettle();
    expect(find.text('₹3,199'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Wishlist').first);
    await t.pumpAndSettle();
    expect(find.text('Pearl Drop Earrings'), findsOneWidget);
  });

  testWidgets('account layout and profile shortcuts', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo();
    login(s, '9876544821');
    s.update({'name': 'Ananya Roy'});
    s.add(item(s, 'wallet'));
    s.add(item(s, 'belt'));
    await t.pumpWidget(StoreApp(s, initial: '/account'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['portrait', 'satin']) {
        await precacheImage(
          AssetImage('assets/images/account-$asset.jpg'),
          context,
        );
      }
    });
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/account.png'),
    );
    expect(find.text('Ananya Roy'), findsOneWidget);
    expect(find.text('+91 ••••• 4821'), findsOneWidget);
    await t.tap(find.text('Edit'));
    await t.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Wishlist').first);
    await t.pumpAndSettle();
    expect(find.text('My Account'), findsNothing);
  });

  testWidgets('account shortcuts, policies and sign out', (t) async {
    setup(t, 390);
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/account'));
    await t.pumpAndSettle();
    Future<void> open(String label) async {
      final target = find.text(label).last;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    for (final entry in {
      'My Orders': 'My Orders',
      'Addresses': 'Add New Address',
      'My Coupons': 'Offers',
      'Help Centre': 'Help',
      'Account Settings': 'Settings',
      'Notifications': 'Notification settings',
      'My Reviews': 'Write a review',
      'Returns & Refunds': 'Return or exchange',
      'Privacy & Policies': 'Privacy',
    }.entries) {
      await open(entry.key);
      expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }
    await open('Log Out');
    expect(s.signed, isTrue);
    await open('Sign out');
    expect(s.signed, isFalse);
  });

  testWidgets('small account screen supports guests and large text', (t) async {
    setup(t, 320, 2);
    final s = demo()..browsingAsGuest = true;
    await t.pumpWidget(StoreApp(s, initial: '/account'));
    await t.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Log Out'), findsNothing);
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('phone')), findsOneWidget);
    login(s);
    s.update({'name': 'A very long full name for the profile'});
    await t.pumpWidget(StoreApp(s, key: UniqueKey(), initial: '/account'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Log Out'));
    await t.pumpAndSettle();
    expect(find.text('Log Out').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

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
    final checkout = find.text('Proceed to Checkout');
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
  testWidgets('product details gallery, wishlist, reviews and bag', (t) async {
    setup(t, 426);
    t.view.physicalSize = const Size(426, 923);
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/product/mira'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/arrivals.png'),
        context,
      );
    });
    await t.pumpAndSettle();
    final back = find.byTooltip('Back');
    final brand = find.text('AURELLE');
    final cart = find.byTooltip('Shopping bag');
    expect(t.getTopRight(back).dx, lessThan(t.getTopLeft(brand).dx));
    expect(t.getTopRight(brand).dx, lessThan(t.getTopLeft(cart).dx));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/product_mira.png'),
    );
    Future<void> tap(Finder target) async {
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('Save to wishlist').first);
    expect(s.list('saved'), contains('mira'));
    await tap(find.byTooltip('Measurements'));
    expect(find.text('26 × 18 × 9 cm'), findsOneWidget);
    await tap(find.byTooltip('Open gallery'));
    expect(find.text('3 / 3'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.byTooltip('Full view'));
    await tap(find.text('1 review'));
    expect(find.text('Reviews'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(find.text('Add to bag'));
    expect(s.count, 1);
    await tap(find.text('Continue shopping'));
    await tap(cart);
    expect(find.text('My Cart'), findsOneWidget);
  });

  testWidgets(
    'product details update price, delivery and specifications with colour',
    (t) async {
      setup(t, 390);
      final s = demo();
      login(s);
      await t.pumpWidget(StoreApp(s, initial: '/product/wallet'));
      await t.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap(find.widgetWithText(ChoiceChip, 'Black'));
      expect(find.text('₹1,699'), findsOneWidget);
      final pin = find.byKey(const Key('pin'));
      await t.ensureVisible(pin);
      await t.enterText(pin, '700001');
      await tap(find.text('Check'));
      expect(find.text('Delivery unavailable'), findsOneWidget);
      await tap(find.widgetWithText(ChoiceChip, 'Tan'));
      expect(find.text('Delivery unavailable'), findsNothing);
      expect(find.text('₹1,499'), findsOneWidget);
      await tap(find.text('Check'));
      expect(find.textContaining('3–5 working days'), findsOneWidget);
      await tap(find.text('Specifications'));
      expect(find.text('Full-grain leather'), findsOneWidget);
      expect(find.text('Buy now').hitTestable(), findsOneWidget);
    },
  );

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
      expect(find.text('Shop all'), findsNWidgets(2));
      expect(find.text('Jewellery'), findsOneWidget);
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
      if (e.key != 'home') {
        final context = t.element(find.byType(MaterialApp));
        await t.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/catalog.png'),
            context,
          ),
        );
      }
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
  testWidgets('home banner loops, pauses, swipes and opens its collection', (
    t,
  ) async {
    setup(t, 390);
    final s = demo();
    login(s);
    await t.pumpWidget(StoreApp(s, initial: '/home'));
    final context = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final asset in ['luxe', 'arrivals', 'edit']) {
        await precacheImage(AssetImage('assets/images/$asset.png'), context);
      }
    });
    await t.pumpAndSettle();
    final banner = find.byKey(const Key('home-banner'));
    Future<void> waitForSlide(String name) async {
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Shop now · $name'), findsOneWidget);
    }

    await waitForSlide('New Arrivals');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_new.png'),
    );
    await waitForSlide('Best sellers');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_best.png'),
    );
    await waitForSlide('The Luxe Edit');
    await t.tap(find.byTooltip('Pause banners'));
    await t.pumpAndSettle();
    await waitForSlide('The Luxe Edit');
    await t.drag(banner, const Offset(310, 0));
    await t.pumpAndSettle();
    await waitForSlide('Best sellers');
    await t.tap(find.byTooltip('Play banners'));
    await t.pumpAndSettle();
    await waitForSlide('The Luxe Edit');
    await t.tap(banner);
    await t.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'The Luxe Edit'), findsOneWidget);
  });

  testWidgets(
    'home category strip scrolls to more categories and preserves position',
    (t) async {
      setup(t, 390);
      final s = demo();
      login(s);
      await t.pumpWidget(StoreApp(s, initial: '/home'));
      await t.pumpAndSettle();
      final strip = find.byKey(const PageStorageKey('home-categories'));
      final target = find.text('Backpacks');
      expect(target.hitTestable(), findsNothing);
      await t.drag(strip, const Offset(-315, 0));
      await t.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
      final position = t.getCenter(target);
      await t.tap(target);
      await t.pumpAndSettle();
      expect(find.text('Backpacks'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(t.getCenter(target), position);
      await t.tap(find.text('View all').first);
      await t.pumpAndSettle();
      expect(find.text('Shop all'), findsNWidgets(2));
    },
  );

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
