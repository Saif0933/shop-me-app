import '../core/catalog.dart';

class DemoCatalogue implements Catalogue {
  @override
  final collections = {
    'edit': ['satchel', 'hoops', 'chain', 'wallet', 'ring', 'tote'],
    'new': [
      'mira',
      'pearl',
      'ring',
      'satchel',
      'wallet',
      'drops',
      'crossbody',
      'cuff',
      'strap',
      'studs',
    ],
    'best': [
      'wallet',
      'drops',
      'belt',
      'necklace',
      'hoops',
      'tote',
      'ring',
      'bracelet',
    ],
  };
  static const _items = [
    (
      'wallet',
      'Alto Bifold Wallet',
      'Wallets',
      'Tan',
      1499,
      '11 × 9 cm',
      'Six card slots · two note pockets · cotton lining',
    ),
    (
      'belt',
      'Roma Belt',
      'Belts',
      'Chestnut',
      1899,
      '3.2 cm wide',
      'Brass pin buckle · five holes',
    ),
    (
      'satchel',
      'Siena Handbag',
      'Handbags',
      'Cognac',
      4599,
      '26 × 20 × 11 cm',
      'Cotton lining · zip closure · two inner pockets · 12 cm drop',
    ),
    (
      'tote',
      'Mira Tote',
      'Totes',
      'Espresso',
      3899,
      '38 × 31 × 12 cm',
      'Open top · 14 L · 25 cm drop · cotton lining',
    ),
    (
      'crossbody',
      'Iris Crossbody',
      'Crossbody bags',
      'Wine',
      2599,
      '20 × 16 × 6 cm',
      'Magnetic flap · 110 cm strap · one pocket',
    ),
    (
      'pack',
      'Terra Backpack',
      'Backpacks',
      'Caramel',
      4899,
      '28 × 36 × 12 cm',
      'Drawcord · 12 L · adjustable straps',
    ),
    (
      'card',
      'Slim Card Case',
      'Card holders',
      'Tan',
      799,
      '10 × 7 cm',
      'Four card slots · centre pocket',
    ),
    (
      'key',
      'Loop Key Fob',
      'Key holders',
      'Chestnut',
      499,
      '8 × 4 cm',
      'Brass split ring',
    ),
    (
      'passport',
      'Atlas Passport Cover',
      'Passport covers',
      'Wine',
      1299,
      '14 × 10 cm',
      'Two sleeves · folded spine',
    ),
    (
      'strap',
      'Classic Watch Strap',
      'Watch straps',
      'Chestnut',
      1199,
      '2 cm wide',
      'Brass buckle · contrast stitching',
    ),
    (
      'ring',
      'Twist Ring',
      'Rings',
      'Gold',
      1799,
      '5 mm wide · 4 g',
      'Sculpted band · polished',
    ),
    (
      'drops',
      'Pearl Drops',
      'Earrings',
      'Gold',
      999,
      '22 mm · 6 g',
      'Glass pearl · post backs · pair',
    ),
    (
      'studs',
      'Orb Studs',
      'Studs',
      'Gold',
      799,
      '6 mm · 2 g',
      'Push backs · pair',
    ),
    (
      'hoops',
      'Luna Hoops',
      'Hoops',
      'Gold',
      1299,
      '25 mm · 8 g',
      'Hinged clasp · pair',
    ),
    (
      'necklace',
      'Sol Necklace',
      'Necklaces',
      'Gold',
      1999,
      '420 mm · 5 g',
      'Round charm · spring clasp',
    ),
    (
      'chain',
      'Cable Chain',
      'Chains',
      'Gold',
      1599,
      '3 mm wide · 7 g',
      'Lobster clasp · single',
    ),
    (
      'pendant',
      'Dew Pendant',
      'Pendants',
      'Gold',
      1199,
      '18 mm · 3 g',
      'Teardrop charm · chain for display',
    ),
    (
      'bracelet',
      'Link Bracelet',
      'Bracelets',
      'Gold',
      1399,
      '180 mm · 5 g',
      'Lobster clasp · open links',
    ),
    (
      'cuff',
      'Halo Bangle',
      'Bangles',
      'Gold',
      1699,
      '5 mm wide · 14 g',
      'Slip-on · polished band',
    ),
    (
      'anklet',
      'Bead Anklet',
      'Anklets',
      'Gold',
      999,
      '245 mm · 4 g',
      'Adjustable clasp',
    ),
    (
      'set',
      'Flora Set',
      'Jewellery sets',
      'Gold',
      3299,
      '450 mm · 12 g',
      'Necklace with spring clasp and two studs',
    ),
    (
      'noir',
      'Noir Billfold',
      'Wallets',
      'Black',
      2099,
      '12 × 9 cm',
      'Eight slots · folded spine',
    ),
    (
      'wave',
      'Wave Band',
      'Rings',
      'Silver',
      1399,
      '4 mm wide · 3 g',
      'Polished curves · single',
    ),
    (
      'mini',
      'Siena Mini',
      'Handbags',
      'Espresso',
      3499,
      '20 × 14 × 9 cm',
      'Zip top · 8 cm drop · one pocket',
    ),
    (
      'mist',
      'Mist Drops',
      'Earrings',
      'Silver',
      1199,
      '21 mm · 5 g',
      'Glass pearl · post backs · pair',
    ),
    (
      'mira',
      'Mira Shoulder Bag',
      'Handbags',
      'Cognac',
      3499,
      '26 × 18 × 9 cm',
      'Quilted leather · chain strap · gold-tone clasp',
    ),
    (
      'pearl',
      'Pearl Drop Earrings',
      'Earrings',
      'Gold',
      1899,
      '25 mm · 7 g',
      'Glass pearl · gold-tone posts · pair',
    ),
  ];
  @override
  late final products = List.generate(_items.length, (i) {
    final (id, name, category, finish, price, dimensions, details) = _items[i];
    final leather = i < 10 || i == 21 || i == 23 || id == 'mira';
    final guide = switch (category) {
      'Rings' => {
        'IN 10': '15.9 mm / 50 mm',
        'IN 12': '16.5 mm / 52 mm',
        'IN 14': '17.2 mm / 54 mm',
      },
      'Belts' => {
        'S': '76 cm / 91 cm',
        'M': '84 cm / 99 cm',
        'L': '92 cm / 107 cm',
      },
      'Bangles' => {'S': '57 mm', 'M': '60 mm', 'L': '64 mm'},
      'Chains' => {'40 cm': '400 mm', '45 cm': '450 mm', '50 cm': '500 mm'},
      _ => <String, String>{},
    };
    final options = {
      finish: i,
      if (i == 0) 'Black': 21,
      if (i == 10) 'Silver': 22,
      if (i == 2) 'Espresso': 23,
      if (i == 11) 'Silver': 24,
    };
    final variants = <Sku>[];
    for (final opt in options.entries) {
      for (final size in guide.isEmpty ? [''] : guide.keys) {
        if (i == 10 && opt.key == 'Silver' && size == 'IN 10') continue;
        final stock = i == 7 || i == 10 && size == 'IN 14' && opt.key == 'Gold'
            ? 0
            : opt.key == finish
            ? 6
            : 2;
        variants.add(
          Sku(
            '$id-${opt.value}-${size.replaceAll(' ', '')}',
            opt.key,
            size,
            (price + (opt.key == finish ? 0 : 200)) * 100,
            stock,
            opt.value,
          ),
        );
      }
    }
    return Product(
      id,
      name,
      category,
      leather ? 'Leather' : 'Jewellery',
      leather ? 'Full-grain leather' : 'Brass',
      dimensions,
      details,
      leather
          ? 'Wipe with a dry soft cloth. Store away from moisture and direct heat.'
          : 'Avoid water and perfume. Wipe after wear and store separately.',
      i != 7 && category != 'Earrings',
      variants,
      guide,
      i == 8
          ? 0
          : i.isEven
          ? 2
          : 1,
    );
  });
}
