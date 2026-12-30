part of 'product.dart';

const _wine = Color(0xff700618);
const _gold = Color(0xff995f18);
const _border = Color(0xffdfb99a);
const _paper = Color(0xfffffbf6);

TextStyle _heading(double size) =>
    orderHeading(size, color: _wine, weight: 600);

class _ProductPhotos extends StatelessWidget {
  final Product product;
  final Sku variant;
  final PageController controller;
  final int index;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onOpen;
  final ValueChanged<BuildContext> onShare;
  const _ProductPhotos({
    required this.product,
    required this.variant,
    required this.controller,
    required this.index,
    required this.onPageChanged,
    required this.onOpen,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final saved = context.shop.list('saved').contains(product.id);
    Widget control(String tooltip, IconData icon, VoidCallback tap) =>
        IconButton(
          tooltip: tooltip,
          onPressed: tap,
          padding: EdgeInsets.zero,
          icon: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: _paper,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x1c431c07),
                  blurRadius: 9,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: _wine, size: 21),
          ),
        );
    return AspectRatio(
      aspectRatio: variant.image >= 25 ? 1.28 : 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: controller,
              onPageChanged: onPageChanged,
              itemCount: 3,
              itemBuilder: (context, i) => GestureDetector(
                onTap: onOpen,
                child: ProductView(variant, product, i),
              ),
            ),
            Positioned(
              top: 7,
              right: 7,
              child: Column(
                children: [
                  control(
                    saved ? 'Remove from wishlist' : 'Save to wishlist',
                    saved ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                    () => toggleSaved(context, product),
                  ),
                  Builder(
                    builder: (c) => control(
                      'Share',
                      CupertinoIcons.share,
                      () => onShare(c),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 5,
              right: 7,
              child: control('Open gallery', Icons.fullscreen_rounded, onOpen),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 5,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, name) in const [
                      'Full view',
                      'Detail',
                      'Measurements',
                    ].indexed)
                      Semantics(
                        selected: i == index,
                        button: true,
                        child: Tooltip(
                          message: name,
                          child: InkWell(
                            onTap: () => controller.jumpToPage(i),
                            child: SizedBox(
                              width: 28,
                              height: 44,
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: i == index ? 22 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _paper,
                                      width: .85,
                                    ),
                                    color: i == index ? _wine : _paper,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x573f210f),
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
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
          ],
        ),
      ),
    );
  }
}

class _ProductIntro extends StatelessWidget {
  final Product product;
  final Sku sku;
  const _ProductIntro(this.product, this.sku);

  @override
  Widget build(BuildContext context) {
    final ratings = reviews(context.shop, product);
    final count = ratings.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                product.category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 1.75,
                  color: _gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              InkWell(
                onTap: () => context.push('/product/${product.id}/reviews'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        count == 0
                            ? Icons.star_outline_rounded
                            : Icons.star_rounded,
                        color: const Color(0xffc17c12),
                        size: 19,
                      ),
                      const SizedBox(width: 3),
                      if (count > 0) ...[
                        Text(
                          _average(ratings),
                          style: orderDetail(
                            14,
                            ink,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        Container(
                          height: 13,
                          width: 1,
                          color: _border,
                          margin: const EdgeInsets.symmetric(horizontal: 9),
                        ),
                      ],
                      Flexible(
                        child: Text(
                          count == 0
                              ? 'No reviews yet'
                              : '$count ${count == 1 ? 'review' : 'reviews'}',
                          style: orderDetail(
                            13.5,
                            _wine,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Semantics(header: true, child: Text(product.name, style: _heading(28))),
        const SizedBox(height: 5),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(money(sku.price), style: orderHeading(24, color: _wine)),
            Text('Inclusive of all taxes', style: orderDetail(12.5, muted)),
          ],
        ),
      ],
    );
  }
}

class _ProductOption extends StatelessWidget {
  final String label;
  final bool selected, swatch, sold;
  final VoidCallback? onPressed;
  const _ProductOption({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.swatch = false,
    this.sold = false,
  });

  @override
  Widget build(BuildContext context) {
    const colours = {
      'Tan': Color(0xffa55725),
      'Black': Color(0xff281f1c),
      'Cognac': Color(0xff93431d),
      'Chestnut': Color(0xff6b371e),
      'Wine': Color(0xff721826),
      'Caramel': Color(0xffbb7139),
      'Espresso': Color(0xff42251b),
      'Gold': Color(0xffcf922b),
      'Silver': Color(0xffa7abb4),
    };
    final colour = colours[label];
    final enabled = onPressed != null && !sold;
    final title = Text(sold ? '$label · Sold out' : label);
    return ChoiceChip(
      selected: selected,
      onSelected: enabled ? (_) => onPressed!() : null,
      label: swatch && colour != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x25000000)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colour,
                        Color.lerp(
                          colour,
                          Colors.white,
                          label == 'Gold' || label == 'Silver' ? 0.76 : 0.26,
                        )!,
                        colour,
                      ],
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: label == 'Gold' || label == 'Silver'
                              ? ink
                              : Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Flexible(child: title),
              ],
            )
          : title,
      showCheckmark: false,
      backgroundColor: _paper,
      disabledColor: const Color(0xfff9f1e9),
      selectedColor: swatch ? const Color(0xffffe8de) : _wine,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(swatch ? 24 : 10),
      ),
      side: BorderSide(
        color: selected
            ? _wine
            : enabled
            ? _border
            : const Color(0xffe7d6c8),
        width: selected ? 1.4 : 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
      labelPadding: const EdgeInsets.symmetric(horizontal: 7),
      labelStyle: orderDetail(
        14.5,
        selected
            ? (swatch ? _wine : _paper)
            : enabled
            ? ink
            : muted,
      ),
    );
  }
}

class _ProductDivider extends StatelessWidget {
  const _ProductDivider();
  @override
  Widget build(BuildContext context) =>
      const Divider(color: _border, height: 27, thickness: .65);
}

class _DeliveryCheck extends StatelessWidget {
  final Product product;
  final Sku? sku;
  final String pin;
  final bool checked;
  final ValueChanged<String> onChanged;
  final VoidCallback onCheck;
  const _DeliveryCheck({
    required this.product,
    required this.sku,
    required this.pin,
    required this.checked,
    required this.onChanged,
    required this.onCheck,
  });

  @override
  Widget build(BuildContext context) {
    final available = sku != null && sku!.stock > 0 && sku!.delivers(pin);
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(11)),
      borderSide: BorderSide(color: _border),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 5),
      decoration: BoxDecoration(
        color: _paper,
        border: Border.all(color: _border, width: .8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 23, color: _wine),
              gap,
              Expanded(child: Text('Delivery & returns', style: _heading(18))),
            ],
          ),
          const SizedBox(height: 15),
          TextField(
            key: const Key('pin'),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Delivery PIN',
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: _wine),
              ),
              suffixIcon: TextButton(
                style: TextButton.styleFrom(foregroundColor: _wine),
                onPressed: onCheck,
                child: const Text('Check'),
              ),
            ),
            onChanged: onChanged,
            onSubmitted: (_) => onCheck(),
          ),
          if (checked)
            note(
              !validPin(pin)
                  ? 'Enter a six-digit PIN'
                  : sku == null
                  ? 'Select your options first'
                  : available
                  ? 'Demo estimate · 3–5 working days'
                  : 'Delivery unavailable',
              good: available,
            ),
          gap,
          Text(product.policy, style: orderDetail(14)),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: _wine,
              ),
              onPressed: () => context.push('/policies/returns'),
              iconAlignment: IconAlignment.end,
              icon: const Icon(CupertinoIcons.chevron_forward, size: 15),
              label: const Text('Return policy'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final Product product;
  final Sku sku;
  const _ProductInfo(this.product, this.sku);

  @override
  Widget build(BuildContext context) {
    Widget section(String name, IconData icon, List<Widget> content) =>
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 12),
          iconColor: _wine,
          collapsedIconColor: _wine,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Icon(icon, color: _wine, size: 22),
          title: Text(name, style: _heading(17)),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: content,
        );
    const line = Divider(height: 1, thickness: .6, color: _border);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Text('Product details', style: _heading(20)),
        const SizedBox(height: 6),
        Text(product.details, style: orderDetail(14.5)),
        const SizedBox(height: 16),
        line,
        section('Specifications', CupertinoIcons.list_bullet, [
          pair('Material', product.material),
          pair('Dimensions', product.dimensions),
          pair(product.leather ? 'Colour' : 'Plating', sku.finish),
        ]),
        line,
        section('Care & warranty', CupertinoIcons.checkmark_shield, [
          Text(product.care, style: orderDetail(14)),
          const Text(
            'Warranty details unavailable in this demo.',
            style: caption,
          ),
        ]),
        line,
      ],
    );
  }
}

class _PurchaseBar extends StatelessWidget {
  final ValueChanged<bool> purchase;
  const _PurchaseBar(this.purchase);

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(13),
    );
    const padding = EdgeInsets.symmetric(vertical: 10, horizontal: 8);
    final add = OutlinedButton.icon(
      onPressed: () => purchase(false),
      style: OutlinedButton.styleFrom(
        shape: shape,
        foregroundColor: _wine,
        side: const BorderSide(color: _wine, width: 1.2),
        padding: padding,
      ),
      icon: const Icon(CupertinoIcons.bag, size: 22),
      label: Text(
        'Add to bag',
        style: _heading(17),
        textAlign: TextAlign.center,
      ),
    );
    final buy = FilledButton.icon(
      onPressed: () => purchase(true),
      style: FilledButton.styleFrom(
        shape: shape,
        foregroundColor: _paper,
        backgroundColor: _wine,
        padding: padding,
      ),
      iconAlignment: IconAlignment.end,
      icon: const Icon(CupertinoIcons.arrow_right, size: 21),
      label: Text(
        'Buy now',
        style: orderHeading(17, color: _paper, weight: 600),
        textAlign: TextAlign.center,
      ),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: orderCream,
        border: Border(top: BorderSide(color: _border, width: .7)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 590),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 13),
              child: context.width / context.scale < 315
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [add, buy],
                    )
                  : Row(
                      spacing: 11,
                      children: [
                        Expanded(child: add),
                        Expanded(child: buy),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
