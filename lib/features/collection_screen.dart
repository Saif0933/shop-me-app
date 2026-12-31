part of 'catalog.dart';

class _CollectionScreen extends StatelessWidget {
  final String? campaign, category, department;
  final ScrollController controller;
  final List<Product> products, original;
  final int total;
  final String sort;
  final VoidCallback onSort, onFilter, clearFilters;
  final Widget? filters;
  final List<Widget> pagination;

  const _CollectionScreen({
    required this.campaign,
    this.category,
    this.department,
    required this.controller,
    required this.products,
    required this.original,
    required this.total,
    required this.sort,
    required this.onSort,
    required this.onFilter,
    required this.filters,
    required this.clearFilters,
    required this.pagination,
  });

  @override
  Widget build(BuildContext context) {
    final isCategory = department != null;
    final columns = isCategory && products.length == 2
        ? gridColumns(context).clamp(1, 2)
        : gridColumns(context);
    final highlightFirst =
        isCategory &&
        (products.length == 1 || (columns == 2 && products.length == 3)) &&
        columns > 1 &&
        !context.compact;
    final scale = (context.width / 410).clamp(.92, 1.1);
    final noHistory = campaign == 'recent' && original.isEmpty;
    final defaultSort = sort == 'Featured';
    final ribbons = <String, String>{
      if (campaign == 'best')
        for (final (i, product) in original.take(3).indexed)
          product.id: '#${i + 1}',
    };
    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: columns * 255.0 + 100),
            child: Column(
              children: [
                SizedBox(
                  width: 530,
                  child: BrandHeader(
                    scale,
                    wordmark: _burgundy,
                    leading: BackButton(
                      color: _burgundy,
                      onPressed: context.back,
                    ),
                    trailing: IconButton(
                      tooltip: 'Search',
                      icon: const Icon(CupertinoIcons.search, color: _burgundy),
                      onPressed: () => context.push('/search'),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(12, 3, 12, 28),
                    children: [
                      if (isCategory)
                        _CategoryBanner(department!, category)
                      else if (campaign == 'new')
                        const _ArrivalsBanner()
                      else
                        _CollectionBanner(campaign == 'recent'),
                      if (!noHistory) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [
                            Text(
                              isCategory
                                  ? '$total ${total == 1 ? 'product' : 'products'}'
                                  : '$total ${total == 1 ? 'item' : 'items'}',
                              style: orderDetail(14, muted),
                            ),
                            Wrap(
                              spacing: 8,
                              children: [
                                _CollectionAction(
                                  'Sort',
                                  CupertinoIcons.arrow_up_arrow_down,
                                  onSort,
                                  active: !defaultSort,
                                ),
                                _CollectionAction(
                                  'Filters',
                                  CupertinoIcons.slider_horizontal_3,
                                  onFilter,
                                  active: filters != null,
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (!defaultSort)
                          Text(sort, style: orderDetail(13, _burgundy)),
                        ?filters,
                        const SizedBox(height: 8),
                      ],
                      if (products.isEmpty)
                        _EmptyCollection(noHistory, clearFilters)
                      else
                        LayoutBuilder(
                          builder: (_, bounds) {
                            const spacing = 12.0;
                            final width =
                                (bounds.maxWidth - spacing * (columns - 1)) /
                                columns;
                            return Wrap(
                              runSpacing: 16,
                              spacing: spacing,
                              children: [
                                for (final (i, product) in products.indexed)
                                  SizedBox(
                                    width: highlightFirst && i == 0
                                        ? bounds.maxWidth
                                        : width,
                                    child: _ProductCard(
                                      product,
                                      scale,
                                      inCollection: true,
                                      featured: highlightFirst && i == 0,
                                      badge: ribbons[product.id],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ...pagination,
                      if (category != null && products.isNotEmpty) ...[
                        const Divider(
                          height: 38,
                          color: Color(0xffe0bfa0),
                          thickness: .75,
                        ),
                        _CategoriesRow(scale, relatedTo: category),
                      ],
                    ],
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

class _ArrivalsBanner extends StatelessWidget {
  const _ArrivalsBanner();

  @override
  Widget build(BuildContext context) {
    const blush = Color(0xfff8ded2);
    return AspectRatio(
      aspectRatio: 3.1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: blush),
            FractionallySizedBox(
              widthFactor: .66,
              alignment: Alignment.centerRight,
              child: Image.asset(
                'assets/images/category-sets.jpg',
                fit: BoxFit.cover,
                alignment: const Alignment(-.80, 0),
                excludeFromSemantics: true,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [blush, blush, Color(0x00f8ded2)],
                  stops: [0, .35, .49],
                ),
              ),
            ),
            FractionallySizedBox(
              alignment: const Alignment(-.82, 0),
              widthFactor: .43,
              heightFactor: .78,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomPaint(size: Size.square(14), painter: _Sparkle()),
                        SizedBox(width: 6),
                        Text(
                          'JUST IN',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff854b11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Semantics(
                      header: true,
                      child: Text(
                        'New\nArrivals',
                        style: orderHeading(
                          39,
                          color: _burgundy,
                          weight: 600,
                        ).copyWith(height: 1.02),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBanner extends StatelessWidget {
  final String department;
  final String? category;
  const _CategoryBanner(this.department, this.category);

  @override
  Widget build(BuildContext context) {
    final leather = department == 'Leather';
    return AspectRatio(
      aspectRatio: 3.45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: _burgundy,
          image: DecorationImage(
            image: AssetImage(
              leather
                  ? 'assets/images/category-leather.jpg'
                  : 'assets/images/category-jewellery.jpg',
            ),
            fit: BoxFit.cover,
            alignment: leather
                ? const Alignment(.55, 0)
                : const Alignment(.15, 0),
          ),
        ),
        child: FractionallySizedBox(
          alignment: const Alignment(-.8, 0),
          widthFactor: .51,
          heightFactor: .72,
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.contain,
            child: SizedBox(
              width: 195 * context.scale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 1,
                        child: ColoredBox(color: Color(0xffffd393)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category == null
                            ? 'SHOP ALL'
                            : department.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xffffd393),
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Semantics(
                    header: true,
                    child: Text(
                      category ?? department,
                      style: orderHeading(
                        36,
                        weight: 550,
                        color: _paper,
                      ).copyWith(height: 1.07),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionBanner extends StatelessWidget {
  final bool recent;
  const _CollectionBanner(this.recent);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: (context.width * .305).clamp(106, 260),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: _burgundy,
        image: DecorationImage(
          image: AssetImage(
            recent
                ? 'assets/images/category-jewellery.jpg'
                : 'assets/images/payment-banner.jpg',
          ),
          fit: BoxFit.cover,
          alignment: recent ? const Alignment(.12, 0) : Alignment.topCenter,
        ),
      ),
      child: FractionallySizedBox(
        widthFactor: .5,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 13, 0, 13),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Semantics(
              header: true,
              child: Text(
                recent ? 'Recently\nViewed' : 'Best\nSellers',
                style: orderHeading(
                  41,
                  color: _paper,
                  weight: 550,
                ).copyWith(height: 1.04),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  const _CollectionAction(
    this.label,
    this.icon,
    this.onTap, {
    required this.active,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: active ? _paper : _burgundy,
      backgroundColor: active ? _burgundy : const Color(0xfffffbf6),
      side: BorderSide(color: active ? _burgundy : const Color(0xffdeb591)),
      minimumSize: const Size(0, 38),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

class _EmptyCollection extends StatelessWidget {
  final bool noHistory;
  final VoidCallback clear;
  const _EmptyCollection(this.noHistory, this.clear);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 16),
    child: Column(
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: const Color(0xfff9ddd5),
          child: Icon(
            noHistory ? Icons.history : CupertinoIcons.search,
            color: _burgundy,
            size: 32,
          ),
        ),
        space,
        Text(
          noHistory ? 'No recently viewed items' : 'No matches',
          textAlign: TextAlign.center,
          style: orderHeading(22),
        ),
        gap,
        Text(
          noHistory
              ? 'Open a product to find it here later.'
              : 'Try a different filter or price range.',
          textAlign: TextAlign.center,
          style: orderDetail(15),
        ),
        space,
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _burgundy),
          onPressed: noHistory ? () => context.go('/categories') : clear,
          child: Text(
            noHistory ? 'Browse categories' : 'Clear filters',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
