part of 'orders.dart';

class _OrderProgress extends StatelessWidget {
  final Json order;
  final double scale;
  const _OrderProgress(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final stage = steps.indexOf(order['status']);
    final cancelled = order['status'] == 'Cancelled';
    final delayed = List<Json>.from(order['lines']).any(
      (line) =>
          line['delay'] != null &&
          !['Delivered', 'Cancelled'].contains(s.lineStatus(order, line)),
    );
    final large = context.scale > 1.22;
    final placed = DateTime.fromMillisecondsSinceEpoch(order['time']);
    const gold = Color(0xffffe2ae);
    final headline = cancelled
        ? 'Cancelled'
        : delayed
        ? 'Delivery delayed'
        : deliveryWindow(placed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          borderRadius: BorderRadius.circular(16 * scale),
          color: orderWine,
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/images/order-progress.jpg'),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                opacity: large ? .26 : 1,
              ),
            ),
            child: InkWell(
              onTap: () => context.push("/orders/${order['id']}/track"),
              child: Container(
                constraints: BoxConstraints(minHeight: 134 * scale),
                padding:
                    EdgeInsets.fromLTRB(19, 12, large ? 16 : 177, 12) * scale,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      cancelled || delayed
                          ? 'Order status'
                          : 'Estimated delivery',
                      style: orderDetail(14.5 * scale, gold),
                    ),
                    SizedBox(height: 3 * scale),
                    Text(
                      headline,
                      style: orderHeading(
                        (delayed || headline.length > 10 ? 23 : 28) * scale,
                        color: orderCream,
                      ),
                    ),
                    SizedBox(height: 14 * scale),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ) *
                          scale,
                      decoration: BoxDecoration(
                        color: orderCream,
                        borderRadius: BorderRadius.circular(10 * scale),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Track order',
                              style: orderHeading(15 * scale, weight: 600),
                            ),
                          ),
                          SizedBox(width: 9 * scale),
                          Icon(
                            CupertinoIcons.arrow_right,
                            color: _wine,
                            size: 17 * scale,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (stage >= 0) ...[
          SizedBox(height: 19 * scale),
          _ShipmentSteps(stage, scale),
        ],
      ],
    );
  }
}

class _ShipmentSteps extends StatelessWidget {
  final int stage;
  final double scale;
  const _ShipmentSteps(this.stage, this.scale);

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.check_rounded,
      CupertinoIcons.cube_box,
      Icons.local_shipping_outlined,
      Icons.location_on_outlined,
      CupertinoIcons.house,
    ];
    final large = context.scale > 1.22;
    Widget connector(int index) => Expanded(
      child: Container(
        height: 1.2 * scale,
        color: index < 0 || index >= steps.length - 1
            ? Colors.transparent
            : index < stage
            ? _wine
            : const Color(0xffdfc1a7),
      ),
    );
    return Semantics(
      label:
          'Order status, ${steps[stage]}, step ${stage + 1} of ${steps.length}',
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, label) in steps.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          connector(i - 1),
                          Container(
                            width: 34 * scale,
                            height: 34 * scale,
                            decoration: BoxDecoration(
                              color: i <= stage
                                  ? _wine
                                  : const Color(0xfffffbf6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: i <= stage ? _wine : orderTan,
                                width: scale,
                              ),
                              boxShadow: i == stage
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xfff7dcd4),
                                        spreadRadius: 4 * scale,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              i < stage ? Icons.check_rounded : icons[i],
                              color: i <= stage
                                  ? orderCream
                                  : const Color(0xff875934),
                              size: 19.5 * scale,
                            ),
                          ),
                          connector(i),
                        ],
                      ),
                      if (!large) ...[
                        SizedBox(height: 9 * scale),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style:
                              orderDetail(
                                11.8 * scale,
                                i <= stage ? _wine : muted,
                              ).copyWith(
                                height: 1.12,
                                fontVariations: [
                                  FontVariation('wght', i == stage ? 700 : 500),
                                ],
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          if (large) ...[
            SizedBox(height: 10 * scale),
            Text(
              steps[stage],
              textAlign: TextAlign.center,
              style: orderHeading(17 * scale),
            ),
          ],
        ],
      ),
    );
  }
}
