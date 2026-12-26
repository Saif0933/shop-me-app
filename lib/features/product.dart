import 'package:share_plus/share_plus.dart';
import '../shared/ui.dart';

void guide(BuildContext context, Product p) {
  final (icon, text, unit) = switch (p.category) {
    'Rings' => (
      Icons.radio_button_unchecked,
      'Measure across the inside of a ring or wrap a paper strip around your finger.',
      'India · inner diameter / circumference',
    ),
    'Belts' => (
      Icons.straighten,
      'Measure your waist at the belt loops and the strap from buckle to tip.',
      'Waist / strap length',
    ),
    'Bangles' => (
      Icons.circle_outlined,
      'Lay a bangle flat and measure across the inside.',
      'Inner diameter',
    ),
    _ => (
      Icons.linear_scale,
      'Lay your chain flat and measure end to end, including the clasp.',
      'Chain length',
    ),
  };
  sheet(
    context,
    'Size guide',
    (_, _) => [
      Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: 112, color: brass),
          const Icon(
            Icons.compare_arrows,
            size: 64,
            semanticLabel: 'Measure across',
          ),
        ],
      ),
      Text(text),
      gap,
      Text(unit, style: strong),
      for (final e in p.guide.entries) pair(e.key, e.value),
    ],
  );
}

class Picker extends StatelessWidget {
  final Selection selection;
  final VoidCallback refresh;
  const Picker(this.selection, this.refresh, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = selection, p = a.product;
    Sku? variant(String value) => p.resolve(a.finish, value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(p.leather ? 'Colour' : 'Finish · plated brass', style: strong),
        choices(p.finishes, a.finish, (v) {
          if (a.change(v)) {
            context.say(
              'Size unavailable in this finish. Choose another size.',
            );
          }
          refresh();
        }),
        if (p.sizes.isNotEmpty) ...[
          Row(
            children: [
              const Expanded(child: Text('Size', style: strong)),
              link('Size guide', () => guide(context, p)),
            ],
          ),
          choices(
            p.sizes,
            a.size,
            (v) {
              a.size = v;
              refresh();
            },
            disabled: p.sizes.where((v) => variant(v) == null).toSet(),
            sold: p.sizes.where((v) => variant(v)?.stock == 0).toSet(),
          ),
        ],
        Semantics(
          liveRegion: true,
          child: Text(
            a.selected == null
                ? 'Choose ${a.finish == null
                      ? p.leather
                            ? 'a colour'
                            : 'a finish'
                      : 'a size'} to continue'
                : a.selected!.stock == 0
                ? 'Sold out'
                : 'In stock · ${a.selected!.stock} available',
            style: TextStyle(
              color: a.selected == null
                  ? muted
                  : a.selected!.stock == 0
                  ? red
                  : green,
            ),
          ),
        ),
      ],
    );
  }
}

void variants(BuildContext context, Product product, {Sku? existing}) {
  final s = context.read;
  final a = Selection(product, existing);
  final qty = existing == null ? 1 : s.bag[existing.id]!;
  String? error;
  sheet(
    context,
    existing == null ? 'Move to bag' : 'Edit item',
    (c, set) => [
      Text(product.name, style: head),
      gap,
      Center(child: Photo(a.preview.image, product.name, size: 128)),
      gap,
      Picker(a, () => set(() => error = null)),
      gap,
      pair('Subtotal × $qty', money(a.preview.price * qty), bold: true),
      if (error != null) note(error!),
      primary(
        'Confirm',
        a.selected == null || a.selected!.stock < qty
            ? null
            : () {
                final ok = existing == null
                    ? s.add(a.selected!, move: true)
                    : s.change(a.selected!.id, qty, replace: existing.id);
                if (!ok) {
                  set(
                    () => error = 'Check available stock or pending payment.',
                  );
                  return;
                }
                c.pop();
                context.say('Bag updated');
              },
      ),
    ],
  );
}

class Wishlist extends StatelessWidget {
  const Wishlist({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final items = s.list('saved').map(s.product).whereType<Product>().toList();
    return Frame(
      'Wishlist',
      items.isEmpty
          ? empty(
              context,
              'Save your favourites',
              button: 'Browse categories',
              path: '/categories',
            )
          : ListView(
              padding: pad,
              children: [
                ProductsGrid(
                  items,
                  footer: (p) =>
                      secondary('Move to bag', () => variants(context, p)),
                ),
              ],
            ),
      root: true,
    );
  }
}

class Detail extends StatefulWidget {
  final Product product;
  const Detail(this.product, {super.key});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  late final a = Selection(widget.product);
  final options = GlobalKey();
  final controller = PageController();
  int index = 0;
  String pin = '';
  bool checked = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read.viewProduct(widget.product.id);
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void purchase(bool buy) {
    final s = context.read, v = a.selected;
    if (v == null || v.stock == 0) {
      Scrollable.ensureVisible(options.currentContext!, alignment: .1);
      context.say(
        v == null ? 'Complete the options first' : 'This item is sold out',
      );
      return;
    }
    if (s.pending != null) {
      context.push('/checkout/status/${s.pending!['id']}');
      return;
    }
    if (buy) {
      s.begin(v.id);
      context.push('/checkout');
    } else if (s.add(v)) {
      sheet(
        context,
        'Added to bag',
        (c, _) => [
          Text('${widget.product.name} · ${v.label}'),
          gap,
          primary('View bag', () {
            c.pop();
            context.go('/cart');
          }),
          link('Continue shopping', () => c.pop()),
        ],
      );
    } else {
      context.say('No more stock available.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product, s = context.shop, v = a.preview;
    final wide = context.width >= 900;
    final photos = Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: PageView.builder(
            controller: controller,
            onPageChanged: (n) => setState(() => index = n),
            itemCount: 3,
            itemBuilder: (c, i) => GestureDetector(
              onTap: () async {
                final n = await context.push<int>(
                  '/product/${p.id}/gallery?sku=${v.id}&image=$index',
                );
                if (mounted && n != null) controller.jumpToPage(n);
              },
              child: ProductView(v, p, i),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              action(
                ['Full view', 'Detail', 'Measurements'][i],
                i == index
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                () => controller.jumpToPage(i),
              ),
          ],
        ),
      ],
    );
    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(p.name, style: title),
        Text(money(v.price), style: head),
        Align(
          alignment: Alignment.centerLeft,
          child: link(
            reviewSummary(s, p),
            () => context.push('/product/${p.id}/reviews'),
          ),
        ),
        Picker(a, () {
          setState(() {
            checked = false;
          });
          controller.jumpToPage(0);
        }, key: options),
        space,
        panel([
          const Text('Delivery & returns', style: strong),
          gap,
          TextField(
            key: const Key('pin'),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Delivery PIN',
              suffixIcon: link('Check', () => setState(() => checked = true)),
            ),
            onChanged: (v) => setState(() {
              pin = v;
              checked = false;
            }),
          ),
          if (checked)
            note(
              !validPin(pin)
                  ? 'Enter a six-digit PIN'
                  : a.selected == null
                  ? 'Select your options first'
                  : v.stock == 0 || !v.delivers(pin)
                  ? 'Delivery unavailable'
                  : 'Demo estimate · 3–5 working days',
              good: a.selected != null && v.stock > 0 && v.delivers(pin),
            ),
          gap,
          Text(p.policy),
          nav(context, 'Return policy', '/policies/returns'),
        ]),
        Text(p.details),
        ExpansionTile(
          title: const Text('Specifications'),
          children: [
            pair('Material', p.material),
            pair('Dimensions', p.dimensions),
            pair(p.leather ? 'Colour' : 'Plating', v.finish),
          ],
        ),
        ExpansionTile(
          title: const Text('Care & warranty'),
          children: [
            Text(p.care),
            const Text(
              'Warranty details unavailable in this demo.',
              style: caption,
            ),
          ],
        ),
        space,
        const Text('You may also like', style: title),
        gap,
        ProductsGrid(
          s.products
              .where((e) => e.department == p.department && p.id != e.id)
              .take(2)
              .toList(),
        ),
      ],
    );
    final buttons = [
      secondary('Add to bag', () => purchase(false)),
      primary('Buy now', () => purchase(true)),
    ];
    return Frame(
      p.category,
      SingleChildScrollView(
        padding: pad,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: photos),
                  const SizedBox(width: 32),
                  Expanded(child: description),
                ],
              )
            else ...[
              photos,
              description,
            ],
            space,
          ],
        ),
      ),
      actions: [
        heart(context, p),
        Builder(
          builder: (c) => action('Share', Icons.ios_share, () async {
            final box = c.findRenderObject()! as RenderBox;
            try {
              await SharePlus.instance.share(
                ShareParams(
                  text:
                      '${Config.brand} · ${p.name} · ${money(v.price)}\naurelle://store/product/${p.id}',
                  sharePositionOrigin:
                      box.localToGlobal(Offset.zero) & box.size,
                ),
              );
            } catch (_) {
              if (c.mounted) c.say('Sharing unavailable on this device.');
            }
          }),
        ),
      ],
      bottom: context.compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: buttons,
            )
          : Row(
              children: [
                Expanded(child: buttons.first),
                gap,
                Expanded(child: buttons.last),
              ],
            ),
    );
  }
}

class ProductView extends StatelessWidget {
  final Sku variant;
  final Product product;
  final int index;
  const ProductView(this.variant, this.product, this.index, {super.key});
  @override
  Widget build(BuildContext context) => index == 2
      ? ColoredBox(
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FractionallySizedBox(
                  heightFactor: .65,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Photo(variant.image, product.name),
                  ),
                ),
              ),
              const Icon(Icons.straighten),
              Text(
                product.dimensions,
                textAlign: TextAlign.center,
                style: caption,
              ),
            ],
          ),
        )
      : Photo(
          variant.image,
          '${product.name}, ${variant.label}',
          close: index == 1,
        );
}

class Gallery extends StatefulWidget {
  final Product product;
  final Sku variant;
  final int initial;
  const Gallery(this.product, this.variant, this.initial, {super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  late int index = widget.initial;
  late final pages = PageController(initialPage: index);
  final zoom = TransformationController();
  @override
  void dispose() {
    pages.dispose();
    zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<int>(
    canPop: false,
    onPopInvokedWithResult: (did, _) {
      if (!did) context.backWithImage(index);
    },
    child: Frame(
      '${index + 1} / 3',
      PageView.builder(
        controller: pages,
        itemCount: 3,
        onPageChanged: (i) => setState(() {
          index = i;
          zoom.value = Matrix4.identity();
        }),
        itemBuilder: (c, i) => Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: GestureDetector(
              onDoubleTap: () {
                zoom.value = zoom.value.getMaxScaleOnAxis() > 1
                    ? Matrix4.identity()
                    : Matrix4.diagonal3Values(2, 2, 1);
              },
              child: InteractiveViewer(
                transformationController: zoom,
                child: ProductView(widget.variant, widget.product, i),
              ),
            ),
          ),
        ),
      ),
      onBack: () => context.backWithImage(index),
    ),
  );
}

extension on BuildContext {
  void backWithImage(int i) {
    if (canPop()) {
      pop(i);
    } else {
      go('/home');
    }
  }
}

List<Json> reviews(Store s, Product p) => [
  for (final r in s.rows('reviews').reversed)
    if (s.owner(r['sku']) == p) {...r, 'help': 0},
  if (p.reviewCount > 0)
    {
      'stars': 5,
      'text': p.leather
          ? 'The stitching is very neat.'
          : 'The finish catches the light beautifully.',
      'help': 2,
    },
  if (p.reviewCount == 2)
    {'stars': 4, 'text': 'Matched the measurements shown.', 'help': 8},
];
String reviewSummary(Store s, Product p) {
  final rows = reviews(s, p);
  if (rows.isEmpty) return 'No reviews yet';
  return '★ ${(rows.fold<int>(0, (n, r) => n + (r['stars'] as int)) / rows.length).toStringAsFixed(1)} · ${rows.length} reviews';
}

class Reviews extends StatefulWidget {
  final Product product;
  const Reviews(this.product, {super.key});
  @override
  State<Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<Reviews> {
  String sort = 'Recent';
  @override
  Widget build(BuildContext context) {
    final s = context.shop, p = widget.product;
    final rows = reviews(s, p);
    if (sort == 'Helpful') rows.sort((a, b) => b['help'].compareTo(a['help']));
    return Frame(
      'Reviews',
      page([
        Text(reviewSummary(s, p), style: title),
        if (rows.isNotEmpty) ...[
          for (int n = 5; n >= 1; n--)
            pair('$n stars', '${rows.where((r) => r['stars'] == n).length}'),
          choices(['Recent', 'Helpful'], sort, (v) => setState(() => sort = v)),
          for (final r in rows)
            panel([
              Text("${r['stars']} ★ · Verified demo purchase", style: strong),
              Text(r['text']),
              Text("${r['help']} found this helpful", style: caption),
            ]),
        ],
      ]),
    );
  }
}
