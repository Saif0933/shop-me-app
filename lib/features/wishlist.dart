part of 'product.dart';

class Wishlist extends StatefulWidget {
  const Wishlist({super.key});

  @override
  State<Wishlist> createState() => _WishlistState();
}

class _WishlistState extends State<Wishlist> {
  static const sorts = [
    'Recently saved',
    'Price low to high',
    'Price high to low',
  ];
  String department = 'All';
  String sort = sorts.first;

  void chooseSort() {
    sheet<void>(
      context,
      'Sort by',
      (c, _) => [
        for (final option in sorts)
          ListTile(
            title: Text(option),
            selected: sort == option,
            selectedColor: _wine,
            trailing: sort == option
                ? const Icon(CupertinoIcons.check_mark)
                : null,
            onTap: () {
              setState(() => sort = option);
              c.pop();
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final saved = s.list('saved').map(s.product).whereType<Product>().toList();
    final items = saved
        .where((p) => department == 'All' || p.department == department)
        .toList();
    if (sort != sorts.first) {
      final direction = sort == sorts[1] ? 1 : -1;
      items.sort((a, b) => direction * a.price.compareTo(b.price));
    }
    final columns = gridColumns(context);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: orderCream,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: columns * 245.0 + 60),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = (bounds.maxWidth / 426).clamp(.85, 1.1);
                final inset = 10 * scale;
                final spacing = 10 * scale;
                final width =
                    (bounds.maxWidth - 2 * inset - (columns - 1) * spacing) /
                    columns;
                return ListView(
                  padding: EdgeInsets.only(
                    top: (21 * scale - top).clamp(0, 26),
                    bottom: 25,
                  ),
                  children: [
                    Center(
                      child: SizedBox(
                        width: 530,
                        child: BrandHeader(
                          scale,
                          wordmark: _wine,
                          trailing: IconButton(
                            tooltip: 'Shopping bag',
                            onPressed: () => context.go('/cart'),
                            icon: Badge.count(
                              count: s.count,
                              backgroundColor: _wine,
                              isLabelVisible: s.count > 0,
                              child: Icon(
                                CupertinoIcons.bag,
                                color: _wine,
                                size: 29 * scale,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 15 * scale, right: inset),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'My Wishlist',
                                  style: orderHeading(32 * scale, color: _wine),
                                ),
                              ),
                              Text(
                                '(${itemCountLabel(items.length)})',
                                style: orderDetail(16 * scale),
                              ),
                            ],
                          ),
                          if (saved.isNotEmpty)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: _wine,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                              ),
                              icon: const Icon(
                                CupertinoIcons.slider_horizontal_3,
                                size: 20,
                              ),
                              onPressed: chooseSort,
                              label: Text('Sort', style: _heading(16 * scale)),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: inset),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (saved.isNotEmpty) ...[
                            SizedBox(height: 9 * scale),
                            _WishlistFilters(
                              selected: department,
                              onSelect: (value) =>
                                  setState(() => department = value),
                              scale: scale,
                            ),
                            SizedBox(height: 18 * scale),
                          ],
                          if (items.isEmpty)
                            _EmptyWishlist(
                              department: saved.isEmpty ? null : department,
                              showAll: () => setState(() => department = 'All'),
                            )
                          else
                            Wrap(
                              spacing: spacing,
                              runSpacing: 18 * scale,
                              children: [
                                for (final p in items)
                                  SizedBox(
                                    width: width,
                                    child: _WishlistItem(p, scale),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WishlistFilters extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  final double scale;
  const _WishlistFilters({
    required this.selected,
    required this.onSelect,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    Widget option(String label) {
      final active = label == selected;
      final color = active ? orderCream : _wine;
      return Semantics(
        selected: active,
        child: OutlinedButton(
          onPressed: () => onSelect(label),
          style: OutlinedButton.styleFrom(
            backgroundColor: active ? _wine : Colors.transparent,
            foregroundColor: color,
            side: BorderSide(color: active ? _wine : orderTan),
            shape: const StadiumBorder(),
            minimumSize: Size(0, 40 * scale),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != 'All') ...[
                Icon(
                  label == 'Leather'
                      ? CupertinoIcons.bag
                      : Icons.diamond_outlined,
                  size: 22 * scale,
                  color: label == 'Jewellery' && !active ? _gold : color,
                ),
                SizedBox(width: 7 * scale),
              ],
              Flexible(
                child: Text(
                  label,
                  style: orderHeading(16 * scale, color: color, weight: 600),
                ),
              ),
            ],
          ),
        ),
      );
    }

    const labels = ['All', ...departments];
    if (context.compact || context.scale > 1.1) {
      return Wrap(
        spacing: 8,
        runSpacing: 5,
        children: [for (final label in labels) option(label)],
      );
    }
    return Row(
      spacing: 8 * scale,
      children: [
        for (final (i, label) in labels.indexed)
          Expanded(flex: [7, 9, 10][i], child: option(label)),
      ],
    );
  }
}

class _WishlistItem extends StatelessWidget {
  final Product product;
  final double scale;
  const _WishlistItem(this.product, this.scale);

  @override
  Widget build(BuildContext context) {
    final soldOut = product.variants.every((sku) => sku.stock == 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => context.push('/product/${product.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13 * scale),
                      child: OrderPhoto(product.image, product.name),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton(
                        tooltip: 'Remove from wishlist',
                        onPressed: () => toggleSaved(context, product),
                        icon: const CircleAvatar(
                          radius: 16,
                          backgroundColor: _paper,
                          child: Icon(
                            CupertinoIcons.heart_fill,
                            color: _wine,
                            size: 19,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(6, 5 * scale, 2, 2),
                child: Text(product.name, style: _heading(18 * scale)),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  money(product.price),
                  style: orderHeading(21 * scale, color: _wine),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6 * scale),
        OutlinedButton.icon(
          onPressed: soldOut ? null : () => variants(context, product),
          style: OutlinedButton.styleFrom(
            foregroundColor: _wine,
            side: BorderSide(color: soldOut ? _border : _wine, width: 1.25),
            minimumSize: Size(0, 38 * scale),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          icon: Icon(CupertinoIcons.bag, size: 21 * scale),
          label: Text(
            soldOut ? 'Sold out' : 'Move to bag',
            textAlign: TextAlign.center,
            style: orderHeading(
              15.5 * scale,
              weight: 600,
              color: soldOut ? muted : _wine,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  final String? department;
  final VoidCallback showAll;
  const _EmptyWishlist({required this.department, required this.showAll});

  @override
  Widget build(BuildContext context) {
    final empty = department == null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          if (empty)
            AspectRatio(
              aspectRatio: 1.8,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: _wine,
                  image: const DecorationImage(
                    image: AssetImage('assets/images/edit.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: FractionallySizedBox(
                  alignment: const Alignment(-.76, -.15),
                  widthFactor: .48,
                  heightFactor: .72,
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 182 * context.scale,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            CupertinoIcons.heart,
                            size: 32,
                            color: Color(0xffffd59d),
                          ),
                          gap,
                          Text(
                            'Save your favourites',
                            style: orderHeading(32, color: _paper, weight: 550),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Text(
              'No saved ${department!.toLowerCase()} items',
              textAlign: TextAlign.center,
              style: _heading(24),
            ),
          space,
          Text(
            empty
                ? 'Tap the heart on a product to save it here.'
                : 'Your other favourites are still in your wishlist.',
            textAlign: TextAlign.center,
            style: orderDetail(15),
          ),
          space,
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _wine),
            onPressed: empty ? () => context.go('/categories') : showAll,
            icon: const Icon(CupertinoIcons.arrow_right),
            iconAlignment: IconAlignment.end,
            label: Text(
              empty ? 'Browse categories' : 'Show all items',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
