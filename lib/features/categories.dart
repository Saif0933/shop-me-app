part of 'catalog.dart';

const _categoryWine = Color(0xff6a0617);
const _categoryGold = Color(0xffb77920);
const _ivory = Color(0xfffff9ef);

// In row order in category-tiles.jpg. Values are the catalogue filter keys.
const _leather = [
  'Wallets',
  'Belts',
  'Handbags',
  'Totes',
  'Crossbody bags',
  'Backpacks',
  'Card holders',
  'Key holders',
  'Passport covers',
  'Watch straps',
];
const _jewellery = [
  'Rings',
  'Earrings',
  'Studs',
  'Hoops',
  'Necklaces',
  'Chains',
  'Pendants',
  'Bracelets',
  'Bangles',
  'Anklets',
];

class Categories extends StatelessWidget {
  const Categories({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: _ivory,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 449;
                Widget gap(double height) => SizedBox(height: height * scale);
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    7 * scale,
                    (21 * scale - top).clamp(0, 32),
                    7 * scale,
                    9 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CategoryHeader(scale),
                      gap(11.5),
                      _DepartmentBanner('Leather', scale),
                      gap(11),
                      _CategoryGrid(_leather, 0, scale),
                      gap(13),
                      _DepartmentBanner('Jewellery', scale),
                      gap(8),
                      _CategoryGrid(_jewellery, 10, scale),
                      gap(11),
                      _JewellerySets(scale),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final double scale;
  const _CategoryHeader(this.scale);

  @override
  Widget build(BuildContext context) {
    final count = context.shop.count;
    Widget rule() => SizedBox(
      width: 1,
      height: 23 * scale,
      child: const ColoredBox(color: _categoryGold),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6 * scale),
      child: Column(
        children: [
          SizedBox(
            height: 54 * scale,
            child: Row(
              children: [
                Container(
                  width: 85 * scale,
                  padding: EdgeInsets.only(right: 6 * scale),
                  child: Center(
                    child: CustomPaint(
                      size: Size(50 * scale, 35 * scale),
                      painter: const _ScriptA(),
                    ),
                  ),
                ),
                rule(),
                Expanded(
                  child: Align(
                    alignment: const Alignment(-.11, 0),
                    child: SizedBox(
                      width: 192 * scale,
                      child: FittedBox(
                        child: Text(
                          Config.brand.toUpperCase(),
                          style: title.copyWith(
                            fontSize: 30,
                            letterSpacing: 8,
                            height: 1.1,
                            color: _categoryWine,
                            fontVariations: const [FontVariation('wght', 540)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                rule(),
                SizedBox(
                  width: 75 * scale,
                  child: IconButton(
                    padding: EdgeInsets.only(left: 10 * scale),
                    tooltip: 'Shopping bag',
                    onPressed: () => context.go('/cart'),
                    icon: Badge.count(
                      count: count,
                      backgroundColor: _categoryWine,
                      isLabelVisible: count > 0,
                      largeSize: 18,
                      offset: const Offset(4, -3),
                      child: Icon(
                        CupertinoIcons.bag,
                        size: 34 * scale,
                        color: _categoryWine,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 37.5 * scale,
            padding: EdgeInsets.only(left: 3 * scale, bottom: 3 * scale),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: _categoryGold, width: .75),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Categories',
                      style: title.copyWith(
                        color: _categoryWine,
                        fontSize: 22.5 * scale,
                        height: 1.15,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Search',
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerRight,
                  onPressed: () => context.push('/search'),
                  icon: Icon(
                    CupertinoIcons.search,
                    size: 26 * scale,
                    color: _categoryWine,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScriptA extends CustomPainter {
  const _ScriptA();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 50);
    final pen = Paint()
      ..color = _categoryGold
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(43, 1)
        ..cubicTo(35, 4, 22, 36, 7, 34)
        ..cubicTo(-4, 33, 0, 16, 15, 16)
        ..cubicTo(25, 16, 40, 25, 49, 15),
      pen,
    );
    canvas.drawPath(
      Path()
        ..moveTo(44, 1)
        ..cubicTo(38, 11, 35, 42, 44, 27)
        ..cubicTo(36, 46, 27, 26, 42, 1)
        ..close(),
      pen..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_ScriptA oldDelegate) => false;
}

class _DepartmentBanner extends StatelessWidget {
  final String department;
  final double scale;
  const _DepartmentBanner(this.department, this.scale);

  @override
  Widget build(BuildContext context) {
    final leather = department == 'Leather';
    return Semantics(
      button: true,
      label: 'View all $department',
      child: InkWell(
        onTap: () =>
            context.push('/categories/products?department=$department'),
        child: ExcludeSemantics(
          child: Container(
            height: (leather ? 102 : 82) * scale,
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.only(left: 26 * scale),
            decoration: BoxDecoration(
              color: leather ? _categoryWine : espresso,
              borderRadius: BorderRadius.circular(13 * scale),
              image: DecorationImage(
                image: AssetImage(
                  'assets/images/category-${department.toLowerCase()}.jpg',
                ),
                fit: BoxFit.fill,
              ),
            ),
            child: SizedBox(
              width: 200 * scale,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      leather ? 'Leather\nAccessories' : 'Jewellery',
                      style: title.copyWith(
                        color: _ivory,
                        fontSize: 25.5 * scale,
                        height: .95,
                        fontVariations: const [FontVariation('wght', 530)],
                      ),
                    ),
                    SizedBox(height: 9 * scale),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Shop all',
                          style: TextStyle(
                            color: _ivory,
                            fontSize: 13.5 * scale,
                            height: 1.16,
                            letterSpacing: -.35,
                          ),
                        ),
                        SizedBox(width: 4 * scale),
                        Icon(
                          CupertinoIcons.arrow_right,
                          color: _ivory,
                          size: 15 * scale,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<String> keys;
  final int offset;
  final double scale;
  const _CategoryGrid(this.keys, this.offset, this.scale);

  @override
  Widget build(BuildContext context) {
    final columns = context.scale > 1.6
        ? 2
        : context.scale > 1.15
        ? 3
        : 5;
    final diameter = (offset == 0 ? 82 : 80) * scale;
    return Wrap(
      runSpacing: (offset == 0 ? 11 : 7) * scale,
      children: [
        for (final (i, key) in keys.indexed)
          SizedBox(
            width: 435 * scale / columns,
            child: InkWell(
              onTap: () => context.push('/categories${categoryPath(key)}'),
              child: Column(
                children: [
                  ClipOval(
                    child: SizedBox.square(
                      dimension: diameter,
                      child: OverflowBox(
                        alignment: Alignment(
                          ((offset + i) % 5) / 2 - 1,
                          ((offset + i) ~/ 5) * 2 / 3 - 1,
                        ),
                        minWidth: diameter * 5,
                        maxWidth: diameter * 5,
                        minHeight: diameter * 4,
                        maxHeight: diameter * 4,
                        child: Image.asset(
                          'assets/images/category-tiles.jpg',
                          fit: BoxFit.fill,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3 * scale),
                  Text(
                    switch (key) {
                      'Crossbody bags' => 'Crossbody',
                      'Card holders' => 'Card\nHolders',
                      'Key holders' => 'Key\nHolders',
                      'Passport covers' => 'Passport\nCovers',
                      'Watch straps' => 'Watch\nStraps',
                      _ => key,
                    },
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12 * scale,
                      height: 1.09,
                      letterSpacing: -.28,
                      fontVariations: const [FontVariation('wght', 480)],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _JewellerySets extends StatelessWidget {
  final double scale;
  const _JewellerySets(this.scale);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push('/categories${categoryPath('Jewellery sets')}'),
    child: Container(
      height: 47 * scale,
      decoration: BoxDecoration(
        color: const Color(0xfff7dfd2),
        borderRadius: BorderRadius.circular(13 * scale),
        image: const DecorationImage(
          image: AssetImage('assets/images/category-sets.jpg'),
          fit: BoxFit.fill,
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 209 * scale),
          Container(width: .8, height: 29 * scale, color: _categoryGold),
          SizedBox(width: 16 * scale),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Jewellery Sets',
                style: title.copyWith(
                  fontSize: 19 * scale,
                  height: 1.15,
                  color: _categoryWine,
                ),
              ),
            ),
          ),
          Icon(
            CupertinoIcons.arrow_right,
            size: 18 * scale,
            color: _categoryWine,
          ),
          SizedBox(width: 18 * scale),
        ],
      ),
    ),
  );
}
