part of 'catalog.dart';

const _burgundy = Color(0xff650817);
const _gold = Color(0xffb27515);
const _paper = Color(0xfffff6ed);

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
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
                final inset = (12 * scale - top).clamp(0.0, 32.0);
                // Keep the first prices visible above the tab bar on notched phones.
                final bannerHeight = (bounds.maxHeight - inset - 552 * scale)
                    .clamp(218 * scale, 301 * scale);
                return SingleChildScrollView(
                  padding: EdgeInsets.only(top: inset, bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(scale, wordmark: _burgundy, bell: _gold),
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 14 * scale),
                        decoration: BoxDecoration(
                          color: const Color(0xfffffbf6),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(color: const Color(0xffd9b99d)),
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
                              height: 43 * scale,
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
                        padding: EdgeInsets.symmetric(horizontal: 11 * scale),
                        child: SizedBox(
                          height: bannerHeight,
                          child: _Campaigns(scale),
                        ),
                      ),
                      gap(11),
                      _CategoriesRow(scale),
                      gap(12),
                      for (final id in ['new', 'best', 'recent'])
                        if (id != 'recent' || s.list('recent').isNotEmpty)
                          _Shelf(id, scale),
                      for (final d in departments)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            12 * scale,
                            0,
                            12 * scale,
                            12 * scale,
                          ),
                          child: _DepartmentBanner(d, scale, onHome: true),
                        ),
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

class _CampaignsState extends State<_Campaigns> with WidgetsBindingObserver {
  static const ids = ['edit', 'new', 'best'];
  // Duplicate the end slides so that a swipe can wrap in either direction.
  final controller = PageController(initialPage: 1, keepPage: false);
  Timer? timer;
  int page = 1;
  bool active = false;
  bool paused = false;
  bool touching = false;
  bool reducedMotion = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reducedMotion = MediaQuery.disableAnimationsOf(context);
    active =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false;
    schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => schedule();

  void schedule() {
    timer?.cancel();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!active ||
        reducedMotion ||
        paused ||
        touching ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }
    timer = Timer(const Duration(seconds: 5), () {
      if (!controller.hasClients ||
          controller.position.isScrollingNotifier.value) {
        return;
      }
      moveTo(page + 1);
    });
  }

  void moveTo(int target) {
    if (target == page) return;
    timer?.cancel();
    if (reducedMotion) {
      controller.jumpToPage(target);
    } else {
      controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  bool onSettled(ScrollEndNotification notification) {
    if (page == 0 || page == ids.length + 1) {
      // Let the scroll activity finish before moving to its identical slide.
      final edge = page;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            controller.hasClients &&
            page == edge &&
            !controller.position.isScrollingNotifier.value) {
          controller.jumpToPage(edge == 0 ? ids.length : 1);
        }
      });
    }
    schedule();
    return false;
  }

  void hold(bool value) {
    touching = value;
    schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;
    final selected = (page - 1) % ids.length;
    final dotColor = ids[selected] == 'new' ? _burgundy : _paper;
    return ClipRRect(
      borderRadius: BorderRadius.circular(19 * scale),
      child: Listener(
        onPointerDown: (_) => hold(true),
        onPointerUp: (_) => hold(false),
        onPointerCancel: (_) => hold(false),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NotificationListener<ScrollEndNotification>(
              onNotification: onSettled,
              child: PageView.builder(
                key: const Key('home-banner'),
                controller: controller,
                onPageChanged: (i) => setState(() => page = i),
                itemCount: ids.length + 2,
                itemBuilder: (_, i) =>
                    _CampaignSlide(ids[(i - 1) % ids.length], scale),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, id) in ids.indexed)
                      Semantics(
                        button: true,
                        selected: i == selected,
                        label: 'Show ${campaigns[id]}',
                        child: GestureDetector(
                          onTap: () => moveTo(i + 1),
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 26 * scale,
                            height: 40 * scale,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: (i == selected ? 23 : 7) * scale,
                                height: 6.5 * scale,
                                decoration: BoxDecoration(
                                  color: i == selected
                                      ? dotColor
                                      : dotColor.withValues(alpha: .55),
                                  borderRadius: BorderRadius.circular(9),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black38,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!reducedMotion)
              Positioned(
                bottom: 0,
                right: 2,
                child: IconButton(
                  tooltip: paused ? 'Play banners' : 'Pause banners',
                  onPressed: () {
                    setState(() => paused = !paused);
                    schedule();
                  },
                  icon: CircleAvatar(
                    backgroundColor: const Color(0x660f0203),
                    radius: 13,
                    child: Icon(
                      paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      color: _paper,
                      size: 17,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CampaignSlide extends StatelessWidget {
  final String id;
  final double scale;
  const _CampaignSlide(this.id, this.scale);

  @override
  Widget build(BuildContext context) {
    final arrivals = id == 'new';
    return Semantics(
      button: true,
      label: 'Shop now · ${campaigns[id]}',
      child: GestureDetector(
        onTap: () => context.push('/collection/$id'),
        child: ExcludeSemantics(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: _burgundy),
              if (arrivals) ...[
                const ColoredBox(color: Color(0xfff4e1cb)),
                Positioned.fill(
                  left: 110 * scale,
                  right: -52 * scale,
                  child: const FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: 128,
                      height: 100,
                      child: ArrivalPhoto(6),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xfff4e1cb),
                        Color(0xfff4e1cb),
                        Color(0x00f4e1cb),
                      ],
                      stops: [0, .34, .62],
                    ),
                  ),
                ),
              ] else
                Image.asset(
                  'assets/images/${id == 'edit' ? 'luxe' : 'edit'}.png',
                  alignment: id == 'edit'
                      ? const Alignment(0, -.22)
                      : const Alignment(.83, 0),
                  fit: BoxFit.cover,
                ),
              if (id != 'edit')
                Align(
                  alignment: const Alignment(-.80, -.18),
                  child: FractionallySizedBox(
                    widthFactor: .45,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            arrivals ? 'JUST IN' : 'MOST LOVED',
                            style: TextStyle(
                              color: arrivals
                                  ? const Color(0xff88500f)
                                  : const Color(0xfff6c878),
                              fontSize: 11 * scale,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.7 * scale,
                            ),
                          ),
                          SizedBox(height: 9 * scale),
                          Text(
                            arrivals ? 'New\nArrivals' : 'Best\nSellers',
                            style: title.copyWith(
                              color: arrivals ? _burgundy : _paper,
                              fontSize: 43 * scale,
                              height: 1,
                              letterSpacing: -1.2,
                              fontVariations: const [
                                FontVariation('wght', 500),
                              ],
                            ),
                          ),
                          SizedBox(height: 18 * scale),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 15 * scale,
                              vertical: 7 * scale,
                            ),
                            decoration: BoxDecoration(
                              color: arrivals ? _burgundy : _paper,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Shop now',
                                  style: title.copyWith(
                                    fontSize: 15 * scale,
                                    color: arrivals ? _paper : _burgundy,
                                  ),
                                ),
                                SizedBox(width: 5 * scale),
                                Icon(
                                  CupertinoIcons.arrow_up_right,
                                  size: 16 * scale,
                                  color: arrivals ? _paper : _burgundy,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesRow extends StatelessWidget {
  final double scale;
  const _CategoriesRow(this.scale);

  @override
  Widget build(BuildContext context) {
    const featured = ['Handbags', 'Rings', 'Wallets', 'Earrings', 'Belts'];
    const tiles = [..._leather, ..._jewellery];
    final categories = {...featured, ...tiles, 'Jewellery sets'};
    final diameter = 75 * scale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14 * scale),
          child: _SectionTitle(
            'Shop by category',
            scale,
            () => context.go('/categories'),
          ),
        ),
        SizedBox(height: 6 * scale),
        SingleChildScrollView(
          key: const PageStorageKey('home-categories'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 8 * scale),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, name) in categories.indexed)
                InkWell(
                  onTap: () => context.push(categoryPath(name)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5 * scale),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.5 * scale),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xffd8a35d),
                              width: .9,
                            ),
                          ),
                          child: ClipOval(
                            child: SizedBox.square(
                              dimension: diameter,
                              child: i < featured.length
                                  ? ArrivalPhoto(i)
                                  : name == 'Jewellery sets'
                                  ? Photo(20, name)
                                  : _CategoryPhoto(
                                      tiles.indexOf(name),
                                      diameter,
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(height: 4 * scale),
                        Text(
                          switch (name) {
                            'Handbags' => 'Bags',
                            'Crossbody bags' => 'Crossbody',
                            _ => name,
                          },
                          style: TextStyle(
                            color: _burgundy,
                            fontSize: 13.5 * scale,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -.25,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  final double scale;
  final VoidCallback onTap;
  const _SectionTitle(this.label, this.scale, this.onTap);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CustomPaint(size: Size.square(16 * scale), painter: const _Sparkle()),
      SizedBox(width: 6 * scale),
      Expanded(
        child: Text(
          label,
          style: title.copyWith(
            fontSize: 23.5 * scale,
            color: _burgundy,
            letterSpacing: -.6,
            fontVariations: const [FontVariation('wght', 650)],
          ),
        ),
      ),
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 7 * scale),
          child: Row(
            children: [
              Text(
                'View all',
                style: TextStyle(
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w600,
                  color: _burgundy,
                ),
              ),
              SizedBox(width: 5 * scale),
              Icon(
                CupertinoIcons.arrow_right,
                size: 16 * scale,
                color: _burgundy,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Shelf extends StatelessWidget {
  final String id;
  final double scale;
  const _Shelf(this.id, this.scale);
  @override
  Widget build(BuildContext context) {
    final products = collection(context.shop, id).take(6);
    return Padding(
      padding: EdgeInsets.fromLTRB(14 * scale, 0, 14 * scale, 22 * scale),
      child: Column(
        children: [
          _SectionTitle(
            campaigns[id]!,
            scale,
            () => context.push('/collection/$id'),
          ),
          SizedBox(height: 6 * scale),
          SingleChildScrollView(
            key: PageStorageKey(id),
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, p) in products.indexed) ...[
                  if (i > 0) SizedBox(width: 12 * scale),
                  SizedBox(width: 193 * scale, child: _HomeProduct(p, scale)),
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
            aspectRatio: p.image >= 25 ? 1.28 : 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15 * scale),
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
                      radius: 15 * scale,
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
            padding: EdgeInsets.fromLTRB(3 * scale, 6 * scale, 2 * scale, 0),
            child: Text(
              p.name,
              style: title.copyWith(
                color: _burgundy,
                fontSize: 15.5 * scale,
                letterSpacing: -.25,
                fontVariations: const [FontVariation('wght', 550)],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3 * scale),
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
                      radius: 15 * scale,
                      backgroundColor: _burgundy,
                      child: Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 20 * scale,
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
