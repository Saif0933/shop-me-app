import 'package:intl/intl.dart';
import '../app/config.dart';

typedef Json = Map<String, dynamic>;
typedef Bag = Map<String, int>;
typedef Facets = Map<String, Set<String>>;

String money(int paise) => NumberFormat.currency(
  locale: Config.locale,
  symbol: '₹',
  decimalDigits: paise % 100 == 0 ? 0 : 2,
).format(paise / 100);
String day(int ms) =>
    DateFormat('d MMM y').format(DateTime.fromMillisecondsSinceEpoch(ms));

// The store quotes three to five working days. Count from the next weekday.
String deliveryWindow(DateTime today) {
  var date = DateTime(today.year, today.month, today.day);
  late DateTime start;
  for (var days = 0; days < 5;) {
    date = DateTime(date.year, date.month, date.day + 1);
    if (date.weekday > DateTime.friday) continue;
    days++;
    if (days == 3) start = date;
  }
  final format = DateFormat('d MMM', Config.locale);
  final first = start.month == date.month
      ? '${start.day}'
      : format.format(start);
  return '$first–${format.format(date)}';
}

String? normalize(String input) {
  final digits = input.replaceAll(RegExp(r'[\s()-]'), '');
  final match = RegExp(r'^(?:\+?91|0)?([6-9]\d{9})$').firstMatch(digits);
  return match == null ? null : '${Config.prefix}${match[1]}';
}

bool validPin(String value) => RegExp(r'^[1-9]\d{5}$').hasMatch(value);
bool validEmail(String value) =>
    value.isEmpty || RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
const returnPeriod = Duration(days: 7);
const departments = ['Leather', 'Jewellery'];

class Sku {
  final String id, finish, size;
  final int price, stock, image;
  const Sku(
    this.id,
    this.finish,
    this.size,
    this.price,
    this.stock,
    this.image,
  );
  String get label => [finish, if (size.isNotEmpty) size].join(' · ');
  bool delivers(String pin) =>
      validPin(pin) &&
      !pin.startsWith('9') &&
      !(finish == 'Black' && pin.startsWith('7'));
  Map<String, String> get attributes => {
    'Finish': finish,
    if (size != '') 'Size': size,
    if (stock > 0) 'Availability': 'In stock',
  };
}

class Product {
  final String id,
      name,
      category,
      department,
      material,
      dimensions,
      details,
      care;
  final bool returns;
  final List<Sku> variants;
  final Map<String, String> guide;
  final int reviewCount;
  const Product(
    this.id,
    this.name,
    this.category,
    this.department,
    this.material,
    this.dimensions,
    this.details,
    this.care,
    this.returns,
    this.variants,
    this.guide,
    this.reviewCount,
  );
  bool get leather => department == departments.first;
  String get policy => returns
      ? 'Return or exchange within ${returnPeriod.inDays} days of delivery, unused with tags.'
      : 'Final sale · No returns or exchanges on this item.';
  int get price => variants.map((v) => v.price).reduce((a, b) => a < b ? a : b);
  int get image => variants.first.image;
  List<String> get finishes => variants.map((v) => v.finish).toSet().toList();
  List<String> get sizes =>
      variants.map((v) => v.size).where((e) => e.isNotEmpty).toSet().toList();
  Sku? resolve(String? finish, String? size) => variants
      .where((v) => v.finish == finish && v.size == (size ?? ''))
      .firstOrNull;
  double get rating => reviewCount == 0
      ? 0
      : reviewCount == 1
      ? 5
      : 4.5;
  Map<String, String> get attributes => {
    'Department': department,
    leather ? 'Material' : 'Metal': material,
    if (category == 'Earrings') 'Stone': 'Glass pearl',
    if (rating >= 4) 'Rating': '4 stars & up',
  };
  bool matches(String q) =>
      '$name $category $department $material ${finishes.join(' ')}'
          .toLowerCase()
          .contains(q.trim().toLowerCase());
  bool accepts(Facets facets, int min, int max) => variants.any((v) {
    final values = {
      ...attributes,
      ...v.attributes,
      if (leather) 'Colour': v.finish,
    };
    return v.price >= min &&
        v.price <= max &&
        facets.entries.every(
          (e) => e.value.isEmpty || e.value.contains(values[e.key]),
        );
  });
}

class Selection {
  final Product product;
  String? finish, size;
  Selection(this.product, [Sku? initial]) {
    finish =
        initial?.finish ??
        (product.finishes.length == 1 ? product.finishes.single : null);
    size =
        initial?.size ??
        (product.sizes.length == 1 ? product.sizes.single : null);
  }
  Sku? get selected => product.resolve(finish, size);
  Sku get preview =>
      selected ??
      product.variants.firstWhere((v) => finish == null || v.finish == finish);
  bool change(String value) {
    finish = value;
    if (size != null && (selected?.stock ?? 0) == 0) {
      size = null;
      return true;
    }
    return false;
  }
}

abstract interface class Catalogue {
  List<Product> get products;
  Map<String, List<String>> get collections;
}
