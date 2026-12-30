part of 'checkout.dart';

class Checkout extends StatelessWidget {
  const Checkout({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    if (s.pending != null) return Outcome('status', s.pending!);
    if (s.lines.isEmpty) {
      return Frame('Checkout', empty(context, 'Your bag is empty'));
    }
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: orderCream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                void cart() => context.go('/cart');
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: (23 * scale - top).clamp(0, 32),
                  ),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(
                        scale,
                        wordmark: orderWine,
                        leading: IconButton(
                          tooltip: 'Back',
                          onPressed: context.back,
                          icon: Icon(
                            CupertinoIcons.chevron_back,
                            color: orderWine,
                            size: 27 * scale,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Shopping bag',
                          onPressed: cart,
                          icon: Icon(
                            CupertinoIcons.bag,
                            color: orderWine,
                            size: 30 * scale,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 15 * scale),
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Checkout',
                            style: orderHeading(
                              35 * scale,
                            ).copyWith(height: 1.02),
                          ),
                        ),
                      ),
                      SizedBox(height: 12 * scale),
                      _Steps(scale, cart),
                      SizedBox(height: 18 * scale),
                      if (s.notice != null)
                        Padding(padding: pad, child: note(s.notice!)),
                      _ReviewCard(scale),
                      SizedBox(height: 15 * scale),
                      Padding(
                        padding: pad,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (Config.gift)
                              entry(
                                'Gift message (optional)',
                                (v) => s.update({'gift': v}),
                                initial: s.user['gift'],
                                required: false,
                                lines: 2,
                              ),
                            for (final id in s.lines.keys)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  '${s.owner(id).name} · ${s.owner(id).policy}',
                                  style: caption,
                                ),
                              ),
                            nav(
                              context,
                              'Shipping policy',
                              '/policies/shipping',
                            ),
                            nav(
                              context,
                              'Cancellations',
                              '/policies/cancellation',
                            ),
                            nav(context, 'Returns', '/policies/returns'),
                          ],
                        ),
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

class _Steps extends StatelessWidget {
  final double scale;
  final VoidCallback onCart;
  final VoidCallback? onReview;
  const _Steps(this.scale, this.onCart, {this.onReview});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xffce9c65);
    final payment = onReview != null;
    final color = payment ? _payWine : orderWine;
    Widget step(int index, String label) {
      final pending = index == 3 && !payment;
      final complete = index == 1 || payment && index == 2;
      return SizedBox(
        width: 100 * scale,
        child: Column(
          children: [
            Container(
              width: (payment ? 27 : 26) * scale,
              height: (payment ? 27 : 26) * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pending ? orderCream : color,
                border: pending
                    ? Border.all(color: gold, width: 1.25 * scale)
                    : null,
              ),
              child: complete
                  ? Icon(
                      Icons.check_rounded,
                      size: (payment ? 20 : 17) * scale,
                      color: orderCream,
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$index',
                        style: payment
                            ? orderDetail(16 * scale, orderCream)
                            : orderHeading(
                                16 * scale,
                                color: pending
                                    ? const Color(0xffa17c59)
                                    : orderCream,
                              ),
                      ),
                    ),
            ),
            SizedBox(height: 3 * scale),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: payment && complete
                    ? orderDetail(13.5 * scale, Colors.black)
                    : orderHeading(
                        (payment ? 14.5 : 15.5) * scale,
                        color: pending ? const Color(0xff866956) : color,
                      ),
              ),
            ),
          ],
        ),
      );
    }

    Widget connector() => Expanded(
      child: Divider(
        height: 1.5 * scale,
        thickness: 1.5 * scale,
        color: payment ? color : gold,
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: (payment ? 32 : 17.5) * scale),
      child: Stack(
        children: [
          Positioned(
            top: 13 * scale,
            left: (payment ? 65.5 : 67) * scale,
            right: (payment ? 65.5 : 67) * scale,
            child: Row(
              children: [
                connector(),
                SizedBox(width: (payment ? 32 : 36) * scale),
                connector(),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(onTap: onCart, child: step(1, 'Cart')),
              if (payment)
                InkWell(onTap: onReview, child: step(2, 'Review'))
              else
                Semantics(selected: true, child: step(2, 'Review')),
              Semantics(selected: payment, child: step(3, 'Payment')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final double scale;
  const _ReviewCard(this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final lines = s.lines;
    final count = lines.values.fold(0, (sum, qty) => sum + qty);
    final address = s.selected;
    final block = s.block;
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget inset(Widget child, [double n = 5]) => Padding(
      padding: EdgeInsets.symmetric(horizontal: n * scale),
      child: child,
    );
    Widget section(
      String label,
      String action,
      VoidCallback onTap, {
      bool location = false,
    }) => inset(
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: 46.5 * scale),
        child: Row(
          children: [
            if (location) ...[
              Icon(
                Icons.location_on_rounded,
                size: 25 * scale,
                color: orderWine,
              ),
              SizedBox(width: 10 * scale),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  label,
                  style: orderHeading((location ? 20.5 : 21.5) * scale),
                ),
              ),
            ),
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 9 * scale),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action,
                      style: orderHeading(15.5 * scale).copyWith(
                        decoration: location ? null : TextDecoration.underline,
                      ),
                    ),
                    SizedBox(width: 5 * scale),
                    Icon(
                      Icons.edit_outlined,
                      color: orderWine,
                      size: 22 * scale,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      location ? 10 : 6,
    );
    Widget rule() =>
        Divider(height: scale, thickness: .65 * scale, color: orderTan);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8 * scale),
      padding: EdgeInsets.symmetric(horizontal: 8.5 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: const Color(0xffda9e65), width: .9 * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          section(
            'Delivery address',
            address == null ? 'Select' : 'Change',
            () => context.push('/addresses'),
            location: true,
          ),
          if (address != null) ...[
            inset(rule(), 8),
            _Recipient(address, scale),
          ],
          inset(rule()),
          section('Order summary ($count)', 'Edit', () {
            if (s.isolated) {
              context.push('/product/${s.owner(lines.keys.single).id}');
            } else {
              context.go('/cart');
            }
          }),
          for (final (index, line) in lines.entries.indexed) ...[
            if (index != 0) ...[gap(6), inset(rule()), gap(3)],
            inset(
              OrderItemRow(
                name: s.owner(line.key).name,
                options: s.sku(line.key).label,
                image: s.sku(line.key).image,
                qty: line.value,
                unitPrice: s.currentPrice(line.key),
                scale: scale,
              ),
              3,
            ),
          ],
          if (address != null &&
              lines.keys.every((id) => s.sku(id).delivers(address['PIN']))) ...[
            gap(10),
            _DeliveryEstimate(scale),
          ],
          gap(9.5),
          CouponTile(scale, checkout: true),
          if (s.priceChange)
            CheckboxListTile(
              title: const Text('Accept updated passport cover price'),
              subtitle: const Text('Demo price change · ₹100 more per cover'),
              value: s.user['accepted'] == true,
              onChanged: (v) => s.update({'accepted': v}),
            ),
          gap(10),
          inset(PriceDetails(scale, checkout: true), 1),
          if (block != null) inset(note(block)),
          gap(13),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: Size(0, 46 * scale),
              backgroundColor: const Color(0xff72000e),
              foregroundColor: orderCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13 * scale),
              ),
              padding: EdgeInsets.symmetric(
                vertical: 7 * scale,
                horizontal: 10 * scale,
              ),
            ),
            onPressed: block != null || s.busy
                ? null
                : () {
                    s.requote();
                    context.push('/checkout/payment');
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Continue to Payment',
                    textAlign: TextAlign.center,
                    style: orderHeading(
                      19.5 * scale,
                      color: orderCream,
                      weight: 600,
                    ),
                  ),
                ),
                SizedBox(width: 10 * scale),
                Icon(CupertinoIcons.arrow_right, size: 22 * scale),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 9.5 * scale),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.checkmark_shield,
                  color: orderWine,
                  size: 25 * scale,
                ),
                SizedBox(width: 7 * scale),
                Flexible(
                  child: Text(
                    'Secure checkout',
                    style: orderDetail(14 * scale),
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

class _Recipient extends StatelessWidget {
  final Json address;
  final double scale;
  const _Recipient(this.address, this.scale);

  @override
  Widget build(BuildContext context) {
    final phone = maskedAddressPhone(address);
    final street = [
      address['House and street'],
      address['Locality'],
      address['Landmark'],
      address['City'],
      address['State'],
    ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 6, 9, 10) * scale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12 * scale,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                address['Recipient'],
                style: orderDetail(
                  17.5 * scale,
                  ink,
                ).copyWith(fontVariations: const [FontVariation('wght', 590)]),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10 * scale,
                  vertical: 2.5 * scale,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xfff8d6cb),
                  borderRadius: BorderRadius.circular(10 * scale),
                ),
                child: Text(
                  address['Type'],
                  style: orderDetail(12 * scale, orderWine),
                ),
              ),
            ],
          ),
          SizedBox(height: 4 * scale),
          Text("$street ${address['PIN']}", style: orderDetail(14.3 * scale)),
          if (phone != null) ...[
            SizedBox(height: 4 * scale),
            Text(
              phone,
              style: orderDetail(14.5 * scale).copyWith(
                letterSpacing: 0,
                fontVariations: const [FontVariation('wght', 560)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryEstimate extends StatelessWidget {
  final double scale;
  const _DeliveryEstimate(this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final shipping = s.bill.shipping;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14 * scale,
        vertical: 5 * scale,
      ),
      constraints: BoxConstraints(minHeight: 36 * scale),
      decoration: BoxDecoration(
        color: const Color(0xffeae8d6),
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_shipping_outlined,
            color: orderWine,
            size: 25 * scale,
          ),
          SizedBox(width: 14 * scale),
          Expanded(
            child: Text(
              'Estimated delivery   •   ${deliveryWindow(s.clock())}',
              style: orderDetail(14 * scale, ink),
            ),
          ),
          SizedBox(width: 6 * scale),
          Text(
            shipping == 0 ? 'FREE' : money(shipping),
            style: orderDetail(
              14.5 * scale,
              shipping == 0 ? const Color(0xff36701b) : orderWine,
            ).copyWith(fontVariations: const [FontVariation('wght', 640)]),
          ),
        ],
      ),
    );
  }
}
