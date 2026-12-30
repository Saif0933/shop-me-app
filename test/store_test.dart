import 'package:flutter_test/flutter_test.dart';
import 'package:shop_me/shared/ui.dart';
import 'support.dart';

void main() {
  test('catalogue coverage, variant, facets and incompatible size', () {
    final s = demo();
    expect(s.products.length, 27);
    expect(s.products.map((p) => p.category).toSet(), hasLength(21));
    final p = s.product('ring')!, a = Selection(p);
    a.change('Gold');
    a.size = 'IN 10';
    expect(a.selected!.stock, greaterThan(0));
    expect(a.change('Silver'), true);
    expect(a.selected, isNull);
    expect(p.resolve('Gold', 'IN 14')!.stock, 0);
    expect(
      p.accepts(
        {
          'Finish': {'Silver'},
          'Size': {'IN 10'},
        },
        0,
        999999,
      ),
      false,
    );
    expect(
      p.accepts(
        {
          'Finish': {'Gold', 'Silver'},
          'Size': {'IN 10'},
        },
        0,
        999999,
      ),
      true,
    );
    expect(s.product('key')!.variants.first.stock, 0);
    expect(Selection(s.product('belt')!).selected, isNull);
  });
  test('normalization, purpose, expiration, throttling and resend', () {
    var t = DateTime(2026);
    final s = demo(clock: () => t);
    expect(normalize('+91 98765-43210'), '+919876543210');
    expect(normalize('1234567890'), isNull);
    expect(validPin('012345'), false);
    expect(validEmail('a@b.in'), true);
    s.send('9876543210', 'login');
    final old = s.challenge!.id;
    expect(s.send('9876543210', 'login'), isNotNull);
    t = t.add(const Duration(seconds: 31));
    s.send('9876543210', 'login');
    expect(s.verify(old, '123456', 'login'), isNotNull);
    final id = s.challenge!.id;
    expect(s.verify(id, '123456', 'delete'), isNotNull);
    for (var i = 0; i < 5; i++) {
      expect(s.verify(id, '999999', 'login'), isNotNull);
    }
    expect(s.verify(id, '123456', 'login'), contains('Too many'));
    t = t.add(const Duration(minutes: 6));
    expect(s.verify(id, '123456', 'login'), contains('expired'));
    s.invalidate();
    expect(s.challenge, isNull);
    s.toggleOffline();
    expect(s.send('9876543210', 'login'), contains('Offline'));
  });
  test('guest merge is replay safe, stock capped and account isolated', () {
    final s = demo();
    s.add(item(s, 'wallet'));
    s.save('wallet');
    final guest = s.guest;
    login(s);
    s.merge(guest);
    expect(s.count, 1);
    expect(s.list('saved'), ['wallet']);
    final key = s.rows('orders').first['id'];
    s.logout();
    expect(s.count, 0);
    s.change(item(s, 'wallet').id, 6);
    login(s);
    expect(s.count, 6);
    expect(s.notice, isNotNull);
    s.logout();
    login(s, '8765432109');
    expect(s.find('orders', key), isNull);
  });
  test('INR, coupons, serviceability, price consent and expiry', () {
    var t = DateTime(2026);
    final s = demo(clock: () => t);
    login(s);
    address(s);
    s.change(item(s, 'wallet').id, 2);
    s.add(item(s, 'drops'));
    s.begin();
    s.coupon('GIFT300');
    expect(money(s.bill.total), '₹3,746');
    s.coupon('');
    expect(money(s.bill.total), '₹4,046');
    s.requote();
    expect(s.quoted, true);
    t = t.add(const Duration(minutes: 5));
    expect(s.quoted, false);
    address(s, '999999');
    expect(s.block, contains('PIN'));
    address(s);
    s.add(item(s, 'passport'));
    expect(s.block, contains('price'));
    s.update({'accepted': true});
    expect(s.block, isNull);
  });
  test('buy now, failure and COD leave regular bag intact', () async {
    final s = demo();
    login(s);
    address(s);
    s.add(item(s, 'belt'));
    s.add(item(s, 'satchel'));
    final before = s.bag;
    s.begin(item(s, 'necklace').id);
    s.requote();
    expect(await s.submit('Failure'), contains('failed'));
    expect(s.bag, before);
    s.update({'method': 'COD'});
    expect(await s.submit('Success'), contains('success'));
    expect(s.bag, before);
    expect(s.rows('orders').first['payment'], 'Due on delivery');
  });
  test(
    'duplicate pay, pending restart and reconciliation exactly once',
    () async {
      final disk = Memory(), s = demo(disk: disk);
      login(s);
      address(s);
      s.add(item(s, 'wallet'));
      s.begin();
      s.requote();
      final count = s.rows('orders').length;
      final first = s.submit('Pending');
      expect(await s.submit('Success'), isNull);
      expect(await first, contains('status'));
      final restored = demo(disk: disk);
      await restored.restore();
      final key = restored.pending!['id'];
      expect(restored.count, 1);
      restored.toggleOffline();
      expect(restored.reconcile(key), isNull);
      restored.toggleOffline();
      expect(restored.reconcile(key), contains('success'));
      expect(restored.reconcile(key), isNull);
      expect(restored.count, 0);
      expect(restored.rows('orders').length, count + 1);
    },
  );
  test('return eligibility, exchange, review and deletion proof', () {
    final s = demo();
    login(s);
    final o = s.rows('orders').first, l = o['lines'][0];
    expect(s.review(o, l, 5, 'OK'), true);
    expect(s.review(o, l, 4, ''), false);
    expect(
      s.request(o['id'], o['lines'][1]['id'], 'return', 1, 'Other'),
      isNull,
    );
    expect(s.request(o['id'], l['id'], 'return', 1, 'Other'), isNotNull);
    expect(s.rows('requests').first['refund'], 149900);
    expect(s.request(o['id'], l['id'], 'return', 1, 'Other'), isNull);
    final belt = s.rows('orders').last;
    expect(
      s.request(
        belt['id'],
        belt['lines'][0]['id'],
        'return',
        1,
        'Wrong size',
        replacement: item(s, 'belt').id,
      ),
      isNotNull,
    );
    expect(s.delete(), false);
    s.send(s.phone!, 'delete');
    s.verify(s.challenge!.id, '123456', 'delete');
    expect(s.delete(), true);
    expect(s.signed, false);
  });
  test(
    'return window starts at delivery and closes exactly seven days later',
    () {
      var now = DateTime(2026, 12, 26, 15, 35);
      final s = demo(clock: () => now);
      login(s);
      final order = s.rows('orders').first, line = order['lines'][0];
      final delivery = now;
      line['delivered'] = delivery.millisecondsSinceEpoch;
      bool eligible() => s.eligible(order, line, 'return');
      now = delivery.subtract(const Duration(milliseconds: 1));
      expect(eligible(), isFalse);
      now = delivery;
      expect(eligible(), isTrue);
      now = delivery
          .add(const Duration(days: 7))
          .subtract(const Duration(milliseconds: 1));
      expect(eligible(), isTrue);
      now = now.add(const Duration(milliseconds: 1));
      expect(eligible(), isFalse);
      expect(s.request(order['id'], line['id'], 'return', 1, 'Other'), isNull);
      expect(s.eligible(order, line, 'review'), isTrue);
    },
  );
}
