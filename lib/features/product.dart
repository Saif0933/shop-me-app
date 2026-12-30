import 'package:share_plus/share_plus.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/ui.dart';

part 'product_details.dart';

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
    final selected = a.selected;
    final message = selected == null
        ? 'Choose ${a.finish == null ? (p.leather ? 'a colour' : 'a finish') : 'a size'} to continue'
        : selected.stock == 0
        ? 'Sold out'
        : 'In stock · ${selected.stock} available';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          p.leather ? 'Colour' : 'Finish · plated brass',
          style: _heading(17.5),
        ),
        const SizedBox(height: 5),
        Wrap(
          spacing: 10,
          children: [
            for (final finish in p.finishes)
              _ProductOption(
                label: finish,
                selected: a.finish == finish,
                swatch: true,
                onPressed: () {
                  if (a.change(finish)) {
                    context.say(
                      'Size unavailable in this finish. Choose another size.',
                    );
                  }
                  refresh();
                },
              ),
          ],
        ),
        if (p.sizes.isNotEmpty) ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Size', style: _heading(17.5)),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: _wine,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => guide(context, p),
                icon: const Icon(Icons.straighten_outlined, size: 18),
                label: const Text(
                  'Size guide',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            children: [
              for (final size in p.sizes)
                _ProductOption(
                  label: size,
                  selected: a.size == size,
                  sold: p.resolve(a.finish, size)?.stock == 0,
                  onPressed: p.resolve(a.finish, size) == null
                      ? null
                      : () {
                          a.size = size;
                          refresh();
                        },
                ),
            ],
          ),
        ],
        const SizedBox(height: 5),
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            style: orderDetail(
              13.5,
              selected == null
                  ? muted
                  : selected.stock == 0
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

  Future<void> openGallery() async {
    final page = await context.push<int>(
      '/product/${widget.product.id}/gallery?sku=${a.preview.id}&image=$index',
    );
    if (mounted && page != null) controller.jumpToPage(page);
  }

  Future<void> share(BuildContext anchor) async {
    final box = anchor.findRenderObject()! as RenderBox;
    final p = widget.product;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text:
              '${Config.brand} · ${p.name} · ${money(a.preview.price)}\naurelle://store/product/${p.id}',
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (anchor.mounted) anchor.say('Sharing unavailable on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product, s = context.shop, v = a.preview;
    final wide = context.width >= 900;
    final photos = _ProductPhotos(
      product: p,
      variant: v,
      controller: controller,
      index: index,
      onPageChanged: (n) => setState(() => index = n),
      onOpen: openGallery,
      onShare: share,
    );
    final description = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProductIntro(p, v),
          const _ProductDivider(),
          Picker(a, () {
            setState(() => checked = false);
            controller.jumpToPage(0);
          }, key: options),
          const SizedBox(height: 18),
          _DeliveryCheck(
            product: p,
            sku: a.selected,
            pin: pin,
            checked: checked,
            onChanged: (value) => setState(() {
              pin = value;
              checked = false;
            }),
            onCheck: () {
              FocusScope.of(context).unfocus();
              setState(() => checked = true);
            },
          ),
          _ProductInfo(p, v),
        ],
      ),
    );
    final scale = (context.width / 426).clamp(.85, 1.12);
    return Scaffold(
      backgroundColor: orderCream,
      bottomNavigationBar: _PurchaseBar(purchase),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1120 : 590),
            child: Column(
              children: [
                Center(
                  child: SizedBox(
                    width: 500,
                    child: BrandHeader(
                      scale,
                      wordmark: _wine,
                      leading: IconButton(
                        tooltip: 'Back',
                        onPressed: context.back,
                        icon: const Icon(
                          CupertinoIcons.chevron_back,
                          color: _wine,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Shopping bag',
                        onPressed: () => context.go('/cart'),
                        icon: Badge.count(
                          count: s.count,
                          isLabelVisible: s.count > 0,
                          backgroundColor: _wine,
                          child: const Icon(
                            CupertinoIcons.bag,
                            color: _wine,
                            size: 27,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(12, 3, 12, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: photos),
                              const SizedBox(width: 28),
                              Expanded(child: description),
                            ],
                          )
                        else ...[
                          photos,
                          const SizedBox(height: 9),
                          description,
                        ],
                        const SizedBox(height: 23),
                        Text('You may also like', style: _heading(22)),
                        gap,
                        ProductsGrid(
                          s.products
                              .where(
                                (e) =>
                                    e.department == p.department &&
                                    p.id != e.id,
                              )
                              .take(2)
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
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
          color: _paper,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 51),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AspectRatio(
                    aspectRatio: variant.image >= 25 ? 1.28 : 1,
                    child: Photo(variant.image, product.name),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.straighten_outlined, color: _wine),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        product.dimensions,
                        textAlign: TextAlign.center,
                        style: orderDetail(15, _wine),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
String _average(List<Json> rows) =>
    (rows.fold<int>(0, (n, r) => n + (r['stars'] as int)) / rows.length)
        .toStringAsFixed(1);

String reviewSummary(Store s, Product p) {
  final rows = reviews(s, p);
  if (rows.isEmpty) return 'No reviews yet';
  return '★ ${_average(rows)} · ${rows.length} ${rows.length == 1 ? "review" : "reviews"}';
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
