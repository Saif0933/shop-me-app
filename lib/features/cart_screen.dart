part of 'cart.dart';

class Cart extends StatelessWidget {
  const Cart({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: orderCream,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                return _CartContent(scale, (25 * scale - top).clamp(0, 32));
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CartContent extends StatelessWidget {
  final double scale, top;
  const _CartContent(this.scale, this.top);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final bag = s.bag;
    final valid = s.valid(bag);
    final pending = s.pending;
    final pin = s.selected?['PIN'];
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget inset(Widget child, [double n = 13]) => Padding(
      padding: EdgeInsets.symmetric(horizontal: n * scale),
      child: child,
    );
    return SingleChildScrollView(
      padding: EdgeInsets.only(top: top, bottom: 22 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandHeader(
            scale,
            wordmark: orderWine,
            trailing: IconButton(
              tooltip: 'Wishlist',
              onPressed: () => context.go('/wishlist'),
              icon: Icon(
                CupertinoIcons.heart,
                color: orderWine,
                size: 31 * scale,
              ),
            ),
          ),
          inset(
            Wrap(
              spacing: 9 * scale,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text('My Cart', style: orderHeading(35 * scale)),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10 * scale),
                  child: Text(
                    '(${itemCountLabel(s.count)})',
                    style: orderDetail(16.5 * scale),
                  ),
                ),
              ],
            ),
            16,
          ),
          gap(15),
          if (bag.isEmpty) ...[
            gap(45),
            Icon(CupertinoIcons.bag, size: 54 * scale, color: orderWine),
            gap(12),
            Center(
              child: Text('Your bag is empty', style: orderHeading(22 * scale)),
            ),
            gap(14),
            Center(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: orderWine),
                onPressed: () => context.go('/home'),
                child: const Text('Go home'),
              ),
            ),
          ] else ...[
            inset(
              Material(
                color: const Color(0xfffae2da),
                borderRadius: BorderRadius.circular(16 * scale),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/addresses'),
                  child: Container(
                    constraints: BoxConstraints(minHeight: 40 * scale),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14 * scale,
                      vertical: 5 * scale,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: orderWine,
                          size: 24 * scale,
                        ),
                        SizedBox(width: 15 * scale),
                        Expanded(
                          child: Text(
                            pin == null
                                ? 'Delivery address'
                                : 'Deliver to  •  $pin',
                            style: orderDetail(16 * scale, orderWine),
                          ),
                        ),
                        Text(
                          pin == null ? 'Add' : 'Change',
                          style: orderHeading(15.5 * scale, weight: 600),
                        ),
                        SizedBox(width: 5 * scale),
                        Icon(
                          CupertinoIcons.arrow_right,
                          color: orderWine,
                          size: 19 * scale,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              10,
            ),
            if (pending != null)
              inset(
                nav(
                  context,
                  'Payment in progress',
                  "/checkout/status/${pending['id']}",
                ),
              ),
            gap(21),
            for (final (index, line) in bag.entries.indexed) ...[
              if (index != 0)
                inset(
                  Divider(
                    height: 21 * scale,
                    thickness: .8 * scale,
                    color: orderTan,
                  ),
                ),
              inset(_BagLine(line.key, line.value, scale), 12.5),
            ],
            gap(19.5),
            inset(CouponTile(scale)),
            gap(13),
            inset(PriceDetails(scale)),
            if (!valid) inset(note('Resolve stock issues before checkout.')),
            gap(20),
            inset(
              FilledButton(
                onPressed: !valid || s.busy || pending != null
                    ? null
                    : () {
                        s.begin();
                        context.push('/checkout');
                      },
                style: FilledButton.styleFrom(
                  minimumSize: Size(0, 51 * scale),
                  backgroundColor: orderWine,
                  foregroundColor: orderCream,
                  padding: EdgeInsets.symmetric(
                    horizontal: 10 * scale,
                    vertical: 6 * scale,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14 * scale),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.bag, size: 31 * scale),
                    SizedBox(width: 12 * scale),
                    Flexible(
                      child: Text(
                        'Proceed to Checkout',
                        textAlign: TextAlign.center,
                        style: orderHeading(
                          19 * scale,
                          color: orderCream,
                          weight: 600,
                        ),
                      ),
                    ),
                    SizedBox(width: 9 * scale),
                    Icon(CupertinoIcons.arrow_right, size: 22 * scale),
                  ],
                ),
              ),
              10,
            ),
          ],
        ],
      ),
    );
  }
}

class _BagLine extends StatelessWidget {
  final String id;
  final int qty;
  final double scale;
  const _BagLine(this.id, this.qty, this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop, p = s.owner(id), v = s.sku(id);
    final locked = s.pending != null || s.busy;
    void remove() {
      if (!s.change(id, 0)) return;
      context.say(
        'Removed from bag',
        undo: () {
          if (!s.change(id, (s.bag[id] ?? 0) + qty) && context.mounted) {
            context.say('Stock has changed.');
          }
        },
      );
    }

    void save() {
      if (!s.list('saved').contains(p.id)) s.save(p.id);
      s.change(id, 0);
    }

    Widget step(String label, IconData icon, int next) => IconButton(
      tooltip: label,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      color: orderWine,
      disabledColor: orderWine,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(
        width: 35 * scale,
        height: 40 * scale,
      ),
      icon: Icon(icon, size: 21 * scale),
      onPressed: locked || next < 1 || next > v.stock
          ? null
          : () => s.change(id, next),
    );
    final controls = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 32 * scale,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              top: 4 * scale,
              bottom: 4 * scale,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: orderTan, width: scale),
                  borderRadius: BorderRadius.circular(10 * scale),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                step('Decrease', Icons.remove_rounded, qty - 1),
                SizedBox(
                  width: 28 * scale,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$qty',
                      style: orderDetail(16 * scale, orderWine).copyWith(
                        fontVariations: const [FontVariation("wght", 600)],
                      ),
                    ),
                  ),
                ),
                step('Increase', Icons.add_rounded, qty + 1),
              ],
            ),
          ],
        ),
        InkWell(
          onTap: locked ? null : save,
          child: SizedBox(
            height: 40 * scale,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.heart, color: orderWine, size: 24 * scale),
                SizedBox(width: 7 * scale),
                Text('Save', style: orderHeading(15 * scale, weight: 600)),
              ],
            ),
          ),
        ),
      ],
    );
    final photo = InkWell(
      onTap: () => context.push('/product/${p.id}'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5 * scale),
        child: SizedBox(
          width: 161 * scale,
          height: 150 * scale,
          child: OrderPhoto(v.image, p.name),
        ),
      ),
    );
    final large = context.scale > 1.25;
    final details = Container(
      constraints: BoxConstraints(minHeight: 150 * scale),
      padding: EdgeInsets.symmetric(vertical: 7 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => context.push('/product/${p.id}'),
                      child: Text(p.name, style: orderHeading(19.6 * scale)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    constraints: BoxConstraints.tightFor(
                      width: 30 * scale,
                      height: 28 * scale,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      CupertinoIcons.trash,
                      size: 25 * scale,
                      shadows: const [Shadow(color: orderWine)],
                    ),
                    color: orderWine,
                    onPressed: locked ? null : remove,
                  ),
                ],
              ),
              SizedBox(height: 4 * scale),
              Wrap(
                spacing: 10 * scale,
                children: [
                  Text(
                    "${p.leather ? 'Colour' : 'Finish'}: ${v.label}",
                    style: orderDetail(14.5 * scale),
                  ),
                  if (p.variants.length > 1)
                    InkWell(
                      onTap: locked
                          ? null
                          : () => variants(context, p, existing: v),
                      child: Text(
                        'Edit',
                        style: orderHeading(
                          14 * scale,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6 * scale),
              Text(money(v.price * qty), style: orderHeading(22.5 * scale)),
              if (qty > v.stock)
                note('Only ${v.stock} available. Edit or remove this item.'),
            ],
          ),
          controls,
        ],
      ),
    );
    return large
        ? Column(children: [photo, details])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              photo,
              SizedBox(width: 13 * scale),
              Expanded(child: details),
            ],
          );
  }
}
