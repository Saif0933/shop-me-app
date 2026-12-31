import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'catalog.dart';
import 'commerce.dart';
import 'storage.dart';

Json _blank() => {
  'bag': <String, dynamic>{},
  'saved': [],
  'recent': [],
  'queries': [],
  'addresses': [],
  'orders': [],
  'requests': [],
  'reviews': [],
  'tickets': [],
  'read': [],
  'merged': [],
};

class Store extends ChangeNotifier {
  final Storage storage;
  final Catalogue catalogue;
  final CheckoutGateway gateway;
  final DateTime Function() clock;
  Store(
    this.storage,
    this.catalogue,
    this.gateway, {
    this.clock = DateTime.now,
  });
  int get now => clock().millisecondsSinceEpoch;
  Json _data = {
    'guest': _blank(),
    'accounts': <String, dynamic>{},
    'seq': 1000,
  };
  String id(String prefix) => '$prefix${++_data['seq']}';
  Json get guest => _data['guest'];
  String? get phone => _data['phone'];
  bool get signed => phone != null;
  Map<String, ({String path, Json? order})> get notices => {
    if (user['service'] != false)
      for (final o in rows('orders'))
        "${o['id']} · ${o['status']}": (path: "/orders/${o['id']}", order: o),
    if (user['marketing'] == true)
      'Demo offer · GIFT300': (path: '/offers?bag=true', order: null),
  };

  void markNoticesRead(Iterable<String> keys) {
    final read = list('read').toSet();
    final previous = read.length;
    read.addAll(keys);
    if (read.length != previous) update({'read': read.toList()});
  }

  // Guest browsing is opt-in for this launch only.
  bool browsingAsGuest = false;
  Json get user => signed ? _data['accounts'][phone] : guest;
  String get masked =>
      '••••••${(challenge?.phone ?? phone ?? '0000').substring((challenge?.phone ?? phone ?? '0000').length - 4)}';
  bool offline = false, busy = false;
  String? error, notice;
  Challenge? challenge;
  final metrics = <String, int>{};
  final viewed = <String>{};
  final converted = <String>{};
  void viewProduct(String product) {
    viewed.add(product);
    remember('recent', product);
  }

  void event(String name) =>
      metrics.update(name, (v) => v + 1, ifAbsent: () => 1);
  Future<void> restore() async {
    final saved = await storage.load();
    if (saved != null) {
      if (saved['guest'] is! Json ||
          saved['accounts'] is! Json ||
          saved['seq'] is! int) {
        throw const FormatException();
      }
      _data = saved..remove('resume');
      if (phone != null &&
          (normalize(phone!) != phone || _data['accounts'][phone] is! Json)) {
        _data.remove('phone');
      }
      if (user['orders'] is! List || user['bag'] is! Json) {
        throw const FormatException();
      }
    }
  }

  Future<void> _queue = Future.value();
  Future<bool> persist() {
    final snapshot = jsonDecode(jsonEncode(_data)) as Json;
    final task = _queue.then((_) => storage.write(snapshot));
    _queue = task.catchError((Object _) {});
    return task.then(
      (_) => true,
      onError: (Object _) {
        error = 'Could not save changes. Retry before leaving.';
        notifyListeners();
        return false;
      },
    );
  }

  void changed() {
    persist();
    notifyListeners();
  }

  void update(Json fields) {
    user.addAll(fields);
    changed();
  }

  void toggleOffline() {
    offline = !offline;
    notifyListeners();
  }

  void invalidate() {
    challenge = null;
  }

  String? send(String number, String purpose) {
    if (offline) return 'Offline. Reconnect to request a code.';
    final normalized = normalize(number);
    if (normalized == null) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }
    if (purpose == 'delete' && normalized != phone) return 'Sign in again.';
    final c = challenge;
    if (c != null &&
        normalized == c.phone &&
        purpose == c.purpose &&
        c.cooldown(now) > 0) {
      return 'Try again in ${c.cooldown(now)} seconds.';
    }
    challenge = Challenge(id('C'), normalized, purpose, now);
    event('challenge');
    return null;
  }

  String? verify(String challengeId, String code, String purpose) {
    if (offline) return 'Offline. Reconnect and try again.';
    final c = challenge;
    if (c == null) return 'Code expired.';
    final issue = c.check(code, now, challengeId, purpose);
    if (issue != null) return issue;
    challenge = null;
    event('verified');
    if (purpose == 'delete') {
      if (c.phone != phone) return 'Sign in again.';
      _proof = (phone!, now + 60000);
      return null;
    }
    browsingAsGuest = false;
    _data['phone'] = c.phone;
    if (_data['accounts'][phone] == null) {
      _data['accounts'][phone] = _blank();
      _seed();
    }
    guest['merge'] ??= id('M');
    merge(guest);
    if (guest['coupon'] != null && pending == null) {
      user['coupon'] = guest['coupon'];
    }
    _data['guest'] = _blank();
    changed();
    return null;
  }

  (String, int)? _proof;
  bool delete() {
    if (offline ||
        _proof?.$1 != phone ||
        (_proof?.$2 ?? 0) <= now ||
        pending != null) {
      return false;
    }
    _data['accounts'].remove(phone);
    logout();
    return true;
  }

  void logout() {
    browsingAsGuest = false;
    _proof = null;
    challenge = null;
    quote = null;
    notice = null;
    _data.remove('phone');
    viewed.clear();
    converted.clear();
    changed();
  }

  void merge(Json source) {
    final key = source['merge'];
    if (user['merged'].contains(key)) return;
    final bag = user['bag'] as Json;
    for (final e in (source['bag'] as Json).entries) {
      final stock = sku(e.key).stock;
      final qty = (bag[e.key] ?? 0) + e.value;
      if (qty > stock) {
        notice = stock == 0
            ? 'An unavailable item needs attention.'
            : 'Some quantities were reduced to available stock.';
      }
      bag[e.key] = stock > 0 && qty > stock ? stock : qty;
    }
    for (final name in ['saved', 'recent', 'queries']) {
      user[name] = [
        ...<String>{...source[name], ...user[name]},
      ];
    }
    user['merged'].add(key);
  }

  List<Product> get products => catalogue.products;
  Product? product(String? id) => products.where((p) => p.id == id).firstOrNull;
  Product owner(String key) => product(key.split('-').first)!;
  Sku sku(String key) => owner(key).variants.firstWhere((v) => v.id == key);
  List<Json> rows(String field) => List<Json>.from(user[field]);
  Json? find(String field, String? key) =>
      rows(field).where((v) => v['id'] == key).firstOrNull;
  List<String> list(String key) => List<String>.from(user[key]);
  void remember(String key, String value) {
    update({
      key: [value, ...list(key).where((e) => e != value).take(15)],
    });
  }

  void save(String key) {
    final values = list('saved');
    if (!values.remove(key)) values.insert(0, key);
    update({'saved': values});
  }

  Bag get bag => Map<String, int>.from(user['bag']);
  int get count => bag.values.fold(0, (a, b) => a + b);
  bool get isolated => user['buy'] != null;
  Bag get lines => isolated ? {user['buy']: 1} : bag;
  int subtotal(Bag lines) =>
      lines.entries.fold(0, (a, e) => a + sku(e.key).price * e.value);
  String get code => user[isolated ? 'quickCoupon' : 'coupon'] ?? '';
  void coupon(String code) {
    update({isolated ? 'quickCoupon' : 'coupon': code});
  }

  int currentPrice(String key) =>
      sku(key).price + (key.startsWith('passport-') ? 10000 : 0);
  int get revisedSubtotal =>
      lines.entries.fold(0, (sum, e) => sum + currentPrice(e.key) * e.value);
  Bill get bill => gateway.bill(revisedSubtotal, code, now);
  Bill get bagBill => gateway.bill(subtotal(bag), user['coupon'] ?? '', now);
  bool get priceChange => lines.keys.any((key) => key.startsWith('passport-'));
  bool valid(Bag items) =>
      items.isNotEmpty &&
      items.entries.every((e) => e.value > 0 && e.value <= sku(e.key).stock);
  bool change(String key, int quantity, {String? replace, bool move = false}) {
    if (pending != null || busy) return false;
    final next = bag;
    if (replace != null) next.remove(replace);
    final qty = replace != null ? (next[key] ?? 0) + quantity : quantity;
    if (qty > sku(key).stock && qty > 0) return false;
    if (qty <= 0) {
      next.remove(key);
    } else {
      next[key] = qty;
    }
    if (move) user['saved'].remove(owner(key).id);
    if ((bag[key] ?? 0) < qty) {
      event('add');
      if (viewed.contains(owner(key).id)) converted.add(owner(key).id);
    }
    update({'bag': next});
    return true;
  }

  bool add(Sku item, {bool move = false}) =>
      change(item.id, (bag[item.id] ?? 0) + 1, move: move);
  void begin([String? key]) {
    if (pending != null) return;
    quote = null;
    event('checkout');
    update({
      'buy': key,
      'quickCoupon': '',
      'gift': '',
      'accepted': false,
      'method': 'UPI',
      'upiApp': 'Google Pay',
    });
  }

  Json? get selected => find('addresses', user['selected']);
  void address(Json value) {
    final all = rows('addresses');
    final key = value['id'] ?? id('A');
    all.removeWhere((a) => a['id'] == key);
    if (value['default'] == true || all.isEmpty) {
      user['default'] = key;
    } else if (user['default'] == key) {
      user['default'] = all.first['id'];
    }
    all.insert(0, {...value, 'id': key}..remove('default'));
    update({'selected': key, 'addresses': all});
  }

  void removeAddress(String key) {
    if (user['selected'] == key) user['selected'] = null;
    if (user['default'] == key) user['default'] = null;
    update({
      'addresses': rows('addresses')..removeWhere((a) => a['id'] == key),
    });
  }

  String? get block {
    if (offline) return 'Offline. Reconnect to continue.';
    if (!valid(lines)) return 'Check item quantities and availability.';
    if (selected == null) return 'Select a delivery address.';
    if (lines.keys.any((k) => !sku(k).delivers(selected!['PIN']))) {
      return 'Delivery unavailable for this PIN.';
    }
    if (priceChange && user['accepted'] != true) {
      return 'Accept the revised price to continue.';
    }
    if (code != '' && bill.savings == 0) return 'Remove the ineligible coupon.';
    return null;
  }

  Quote? quote;
  String get fingerprint => jsonEncode([
    phone,
    lines,
    bill.json,
    selected,
    code,
    isolated,
    user['gift'],
  ]);
  bool get quoted => quote?.valid(fingerprint, now) == true;
  void requote() {
    quote = Quote(fingerprint, now + 300000);
  }

  bool get cod => bill.total <= 500000;
  Json? get pending => user['pending'];
  Json? get failed => user['failed'];
  List<Json> _snap(Bag items) => [
    for (final e in items.entries)
      {
        'id': e.key,
        'name': owner(e.key).name,
        'options': sku(e.key).label,
        'image': sku(e.key).image,
        'price': currentPrice(e.key),
        'qty': e.value,
        'returnable': owner(e.key).returns,
        'used': 0,
      },
  ];
  void _seed() {
    _sample({product('belt')!.variants[1].id: 1});
    _sample({
      product('wallet')!.variants.first.id: 1,
      product('drops')!.variants.first.id: 1,
    });
  }

  void _sample(Bag items) {
    user['orders'].insert(0, {
      'id': id('AU'),
      'time': now - 4 * 86400000,
      'delivered': now - 86400000,
      'status': 'Delivered',
      'method': 'UPI',
      'payment': 'Paid',
      'lines': _snap(items),
      'bill': gateway.bill(subtotal(items), '', now).json,
      'address': {
        'Recipient': 'Sample shopper',
        'House and street': '12 Demo Lane',
        'Locality': 'Centre',
        'City': 'Mumbai',
        'State': 'Maharashtra',
        'PIN': '400001',
        'Mobile': phone,
        'Type': 'Home',
      },
    });
  }

  Future<String?> submit(String scenario) async {
    if (busy || pending != null || !signed || !quoted || block != null) {
      return null;
    }
    final method = user['method'] ?? 'UPI';
    if (method == 'COD' && !cod) return null;
    busy = true;
    final key = id('AU');
    user['pending'] = {
      'id': key,
      'time': now,
      'method': method,
      if (method == 'UPI') 'upiApp': user['upiApp'] ?? 'Google Pay',
      'lines': _snap(lines),
      'bill': bill.json,
      'address': selected,
      'isolated': isolated,
      'scenario': method == 'COD' ? 'Success' : scenario,
      'gift': user['gift'],
    };
    user['failed'] = null;
    notifyListeners();
    final saved = await persist();
    busy = false;
    if (!saved) {
      user['pending'] = null;
      notifyListeners();
      return null;
    }
    event('attempt');
    if (pending?['id'] != key) return null;
    if (scenario == 'Pending' && method != 'COD') {
      notifyListeners();
      return '/checkout/status/$key';
    }
    return reconcile(key);
  }

  String? reconcile(String key) {
    final p = pending;
    if (offline || busy || p == null || p['id'] != key) return null;
    user['pending'] = null;
    if (gateway.reconcile(key, p['scenario']) == 'failed') {
      user['failed'] = p;
      changed();
      return '/checkout/failed/$key';
    }
    if (find('orders', key) == null) {
      user['orders'].insert(0, {
        ...p,
        'status': 'Confirmed',
        'payment': p['method'] == 'COD' ? 'Due on delivery' : 'Paid',
      });
      if (!p['isolated']) {
        final next = bag;
        for (final line in p['lines']) {
          final k = line['id'];
          final n = next[k]! - (line['qty'] as int);
          if (n <= 0) {
            next.remove(k);
          } else {
            next[k] = n;
          }
        }
        user['bag'] = next;
        user['coupon'] = '';
      }
      event('confirmed');
    }
    quote = null;
    user['buy'] = null;
    changed();
    return '/checkout/success/$key';
  }

  static const stages = [
    'Confirmed',
    'Packed',
    'Shipped',
    'Out for delivery',
    'Delivered',
  ];
  int available(Json line) => line['qty'] - line['used'];
  String lineStatus(Json order, Json line) => line['stage'] ?? order['status'];
  void advance(String orderId, String skuId) {
    final order = find('orders', orderId);
    if (order == null || offline) return;
    final lines = List<Json>.from(order['lines']);
    final line = lines.where((e) => e['id'] == skuId).firstOrNull;
    if (line == null || available(line) == 0) return;
    final index = stages.indexOf(lineStatus(order, line));
    if (index < 0 || index >= stages.length - 1) return;
    for (final other in lines) {
      other['stage'] ??= order['status'];
    }
    line['stage'] = stages[index + 1];
    (line['events'] ??= <dynamic>[]).add(now);
    if (line['stage'] == 'Delivered') line['delivered'] = now;
    _refreshShipment(order);
    changed();
  }

  void _refreshShipment(Json order) {
    final active = List<Json>.from(
      order['lines'],
    ).where((l) => l['stage'] != 'Cancelled');
    if (active.isEmpty) {
      order['status'] = 'Cancelled';
      return;
    }
    final earliest = active
        .map((l) => stages.indexOf(lineStatus(order, l)))
        .reduce((a, b) => a < b ? a : b);
    order['status'] = stages[earliest];
    if (order['status'] == 'Delivered') {
      order['delivered'] = now;
      order['payment'] = 'Paid';
    }
  }

  int? returnDeadline(Json order, Json line) {
    if (lineStatus(order, line) != 'Delivered' ||
        line['returnable'] != true ||
        available(line) <= 0) {
      return null;
    }
    final delivered = line['delivered'] ?? order['delivered'];
    return delivered is int ? delivered + returnPeriod.inMilliseconds : null;
  }

  bool eligible(Json order, Json line, String kind) {
    if (available(line) <= 0) return false;
    if (kind == 'cancel') return lineStatus(order, line) == 'Confirmed';
    if (lineStatus(order, line) != 'Delivered') return false;
    if (kind == 'review') {
      return !rows(
        'reviews',
      ).any((v) => v['order'] == order['id'] && v['sku'] == line['id']);
    }
    final deadline = returnDeadline(order, line);
    final time = now;
    return kind == 'return' &&
        deadline != null &&
        time >= deadline - returnPeriod.inMilliseconds &&
        time < deadline;
  }

  int refund(Json order, Json line, int qty) {
    final b = order['bill'];
    return (line['price'] * qty * (b['Items'] + b['Coupon']) / b['Items'])
        .round();
  }

  String? request(
    String key,
    String skuId,
    String kind,
    int qty,
    String reason, {
    String? replacement,
    Json? pickup,
  }) {
    final o = find('orders', key);
    if (offline ||
        o == null ||
        reason.isEmpty ||
        (kind != 'cancel' && kind != 'return') ||
        (replacement != null && kind != 'return')) {
      return null;
    }
    final l = List<Json>.from(
      o['lines'],
    ).where((e) => e['id'] == skuId).firstOrNull;
    if (l == null || !eligible(o, l, kind) || qty > available(l) || qty < 1) {
      return null;
    }
    if (replacement != null &&
        !owner(skuId).variants.any(
          (v) =>
              v.id == replacement &&
              v.finish == sku(skuId).finish &&
              v.size != sku(skuId).size &&
              v.stock >= qty,
        )) {
      return null;
    }
    final ref = id('R');
    user['requests'].insert(0, {
      'id': ref,
      'order': key,
      'sku': skuId,
      'kind': replacement != null
          ? 'Exchange'
          : kind == 'cancel'
          ? 'Cancellation'
          : 'Return',
      'qty': qty,
      'reason': reason,
      'pickup': pickup,
      'replacement': replacement,
      'refund': replacement == null && o['payment'] == 'Paid'
          ? refund(o, l, qty)
          : 0,
      'step': 1,
    });
    l['used'] += qty;
    if (kind == 'cancel' && available(l) == 0) {
      l['stage'] = 'Cancelled';
      _refreshShipment(o);
    }
    changed();
    return ref;
  }

  bool review(Json order, Json line, int stars, String text) {
    if (offline || stars < 1 || stars > 5 || !eligible(order, line, 'review')) {
      return false;
    }
    user['reviews'].add({
      'order': order['id'],
      'sku': line['id'],
      'stars': stars,
      'text': text,
    });
    changed();
    return true;
  }
}
