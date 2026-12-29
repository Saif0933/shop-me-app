part of 'catalog.dart';

const _burgundy = Color(0xff46060c);
const _gold = Color(0xffb27515);
const _paper = Color(0xfffff6ed);

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final read = s.list('read');
    final unread = s.notices.keys.any((key) => !read.contains(key));
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                Widget gap(double n) => SizedBox(height: n * scale);
                final inset = (24 * scale - top).clamp(0.0, 32.0);
                // Keep the first prices visible above the tab bar on notched phones.
                final bannerHeight = (bounds.maxHeight - inset - 500 * scale)
                    .clamp(265 * scale, 324 * scale);
                return SingleChildScrollView(
                  padding: EdgeInsets.only(top: inset, bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 63 * scale,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 19 * scale,
                              child: CustomPaint(
                                size: Size(39 * scale, 28 * scale),
                                painter: const _Monogram(),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: .425,
                              child: FittedBox(
                                child: Text(
                                  Config.brand.toUpperCase(),
                                  style: title.copyWith(
                                    fontSize: 30,
                                    letterSpacing: 6,
                                    height: 1.15,
                                    color: _burgundy,
                                    fontVariations: const [
                                      FontVariation('wght', 590),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 9 * scale,
                              child: IconButton(
                                tooltip: 'Inbox',
                                onPressed: () => context.push('/notifications'),
                                icon: Badge(
                                  isLabelVisible: unread,
                                  backgroundColor: const Color(0xffce8c19),
                                  smallSize: 9 * scale,
                                  child: Icon(
                                    CupertinoIcons.bell,
                                    color: _gold,
                                    size: 27 * scale,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 10 * scale),
                        decoration: BoxDecoration(
                          color: const Color(0xfff9eee5),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(color: const Color(0xffe1c9b8)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => context.push('/search'),
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 17 * scale,
                                    top: 6,
                                    bottom: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        CupertinoIcons.search,
                                        size: 23 * scale,
                                        color: _burgundy,
                                      ),
                                      SizedBox(width: 9 * scale),
                                      Expanded(
                                        child: Text(
                                          'Search bags, rings and more',
                                          style: TextStyle(
                                            fontSize: 15.4 * scale,
                                            fontVariations: const [
                                              FontVariation('wght', 470),
                                            ],
                                            letterSpacing: -.4,
                                            color: const Color(0xff51433f),
                                            height: 1.3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 22 * scale,
                              color: const Color(0xffd4b69a),
                            ),
                            SizedBox(
                              width: 52 * scale,
                              height: 39 * scale,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                tooltip: 'Filters',
                                onPressed: () =>
                                    context.push('/products?filters=open'),
                                icon: Icon(
                                  CupertinoIcons.slider_horizontal_3,
                                  size: 23 * scale,
                                  color: _burgundy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      gap(12),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5.5 * scale),
                        child: SizedBox(
                          height: bannerHeight,
                          child: _Campaigns(scale),
                        ),
                      ),
                      gap(15),
                      _CategoriesRow(scale),
                      gap(20),
                      for (final id in ['new', 'best', 'recent'])
                        if (id != 'recent' || s.list('recent').isNotEmpty)
                          _Shelf(id, scale),
                      for (final d in departments)
                        nav(context, d, '/products?department=$d'),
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

class _Campaigns extends StatefulWidget {
  final double scale;
  const _Campaigns(this.scale);
  @override
  State<_Campaigns> createState() => _CampaignsState();
}

class _CampaignsState extends State<_Campaigns> {
  int selected = 0;
  final controller = PageController();
  static const ids = ['edit', 'new', 'best'];
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;
    return ClipRRect(
      borderRadius: BorderRadius.circular(17 * scale),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView(
            controller: controller,
            onPageChanged: (i) => setState(() => selected = i),
            children: [
              for (final id in ids)
                Semantics(
                  button: true,
                  label: 'Shop now · ${campaigns[id]}',
                  child: GestureDetector(
                    onTap: () => context.push('/collection/$id'),
                    child: id == 'edit'
                        ? Image.asset(
                            'assets/images/luxe.png',
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              if (id == 'new')
                                const ArrivalPhoto(5)
                              else
                                Image.asset(
                                  'assets/images/edit.png',
                                  fit: BoxFit.cover,
                                ),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black87,
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Align(
                                alignment: const Alignment(-.8, 0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      campaigns[id]!,
                                      style: title.copyWith(
                                        color: _paper,
                                        fontSize: 26 * scale,
                                      ),
                                    ),
                                    const Text(
                                      'Shop now ↗',
                                      style: TextStyle(color: _paper),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
            ],
          ),
          Positioned(
            bottom: 9 * scale,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < ids.length; i++)
                  GestureDetector(
                    onTap: () => controller.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    ),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(3.5 * scale),
                      child: CircleAvatar(
                        radius: 3.5 * scale,
                        backgroundColor: i == selected
                            ? _paper
                            : Colors.white38,
                      ),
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

class _CategoriesRow extends StatelessWidget {
  final double scale;
  const _CategoriesRow(this.scale);
  @override
  Widget build(BuildContext context) {
    const labels = ['Bags', 'Rings', 'Wallets', 'Earrings', 'Belts'];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, name) in labels.indexed)
            Expanded(
              child: InkWell(
                onTap: () =>
                    context.push(categoryPath(i == 0 ? 'Handbags' : name)),
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 1.6 * scale),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _gold, width: .6),
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ClipOval(child: ArrivalPhoto(i)),
                      ),
                    ),
                    SizedBox(height: 2 * scale),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: title.copyWith(
                        fontSize: 13.2 * scale,
                        letterSpacing: -.25,
                        color: _burgundy,
                        fontVariations: const [FontVariation('wght', 500)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  final String id;
  final double scale;
  const _Shelf(this.id, this.scale);
  @override
  Widget build(BuildContext context) {
    final products = collection(context.shop, id).take(6);
    return Padding(
      padding: EdgeInsets.fromLTRB(10 * scale, 0, 10 * scale, 24 * scale),
      child: Column(
        children: [
          Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 3 * scale),
                child: CustomPaint(
                  size: Size.square(17 * scale),
                  painter: const _Sparkle(),
                ),
              ),
              SizedBox(width: 6 * scale),
              Expanded(
                child: Text(
                  campaigns[id]!,
                  style: title.copyWith(
                    fontSize: 23.5 * scale,
                    color: _burgundy,
                    letterSpacing: -.6,
                    fontVariations: const [FontVariation('wght', 700)],
                  ),
                ),
              ),
              InkWell(
                onTap: () => context.push('/collection/$id'),
                child: Row(
                  children: [
                    Text(
                      'View all',
                      style: title.copyWith(
                        fontSize: 13.5 * scale,
                        color: _burgundy,
                      ),
                    ),
                    SizedBox(width: 6 * scale),
                    Icon(
                      CupertinoIcons.arrow_right,
                      size: 16 * scale,
                      color: _burgundy,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          SingleChildScrollView(
            key: PageStorageKey(id),
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, p) in products.indexed) ...[
                  if (i > 0) SizedBox(width: 7 * scale),
                  SizedBox(width: 199.5 * scale, child: _HomeProduct(p, scale)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeProduct extends StatelessWidget {
  final Product p;
  final double scale;
  const _HomeProduct(this.p, this.scale);
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final saved = s.list('saved').contains(p.id);
    void open() => context.push('/product/${p.id}');
    void add() {
      if (p.variants.length != 1) {
        open();
        return;
      }
      context.say(
        s.add(p.variants.first) ? 'Added to bag' : 'No more stock available.',
      );
    }

    return InkWell(
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1.3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10 * scale),
                  child: p.image >= 25
                      ? ArrivalPhoto(p.image - 20)
                      : Photo(p.image, p.name),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    tooltip: saved
                        ? 'Remove from wishlist'
                        : 'Save to wishlist',
                    onPressed: () => toggleSaved(context, p),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 42 * scale,
                      height: 40 * scale,
                    ),
                    icon: CircleAvatar(
                      radius: 13.5 * scale,
                      backgroundColor: Colors.white,
                      child: Icon(
                        saved
                            ? CupertinoIcons.heart_fill
                            : CupertinoIcons.heart,
                        size: 17 * scale,
                        color: _burgundy,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(7 * scale, 4 * scale, 2 * scale, 0),
            child: Text(
              p.name,
              style: title.copyWith(
                color: _burgundy,
                fontSize: 15 * scale,
                letterSpacing: -.25,
                fontVariations: const [FontVariation('wght', 550)],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 7 * scale),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    money(p.price),
                    style: TextStyle(
                      fontSize: 18 * scale,
                      height: 1.3,
                      color: _burgundy,
                      fontVariations: const [FontVariation('wght', 720)],
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Add ${p.name}',
                  child: InkWell(
                    onTap: add,
                    child: CircleAvatar(
                      radius: 12 * scale,
                      backgroundColor: _burgundy,
                      child: Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 18 * scale,
                      ),
                    ),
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

class _Sparkle extends CustomPainter {
  const _Sparkle();
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(r, 0)
        ..quadraticBezierTo(r, r, size.width, r)
        ..quadraticBezierTo(r, r, r, size.height)
        ..quadraticBezierTo(r, r, 0, r)
        ..quadraticBezierTo(r, r, r, 0),
      Paint()..color = const Color(0xffc38925),
    );
  }

  @override
  bool shouldRepaint(_Sparkle oldDelegate) => false;
}

class _Monogram extends CustomPainter {
  const _Monogram();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 78);
    final paint = Paint()..color = const Color(0xffab6813);
    canvas.drawPath(
      Path()
        ..moveTo(44, 2)
        ..lineTo(47, 2)
        ..lineTo(65, 45)
        ..quadraticBezierTo(69, 54, 77, 49)
        ..quadraticBezierTo(77, 54, 57, 53)
        ..lineTo(54, 51)
        ..quadraticBezierTo(62, 51, 58, 44)
        ..lineTo(44, 10)
        ..lineTo(34, 32)
        ..cubicTo(14, 78, -11, 43, 7, 39)
        ..lineTo(7, 41)
        ..cubicTo(-6, 46, 15, 71, 32, 31)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(9, 35)
        ..quadraticBezierTo(22, 25, 57, 37),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );
  }

  @override
  bool shouldRepaint(_Monogram oldDelegate) => false;
}
