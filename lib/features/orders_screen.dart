part of 'orders.dart';

const _wine = Color(0xff790011);
const _gold = Color(0xffdfae82);
const _filters = ['All', 'Active', 'Delivered', 'Cancelled'];

bool _active(Json order) =>
    !['Delivered', 'Cancelled'].contains(order['status']);

class Orders extends StatefulWidget {
  const Orders({super.key});

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  String status = 'All', sort = 'Newest first', period = 'Any time';
  String? query;
  int limit = 8;

  void change(VoidCallback update) => setState(() {
    update();
    limit = 8;
  });

  void filters() {
    var nextSort = sort, nextPeriod = period;
    sheet<void>(
      context,
      'Filter orders',
      (c, refresh) => [
        const Text('Order date', style: strong),
        choices(
          ['Any time', 'Last 30 days', 'Last 90 days'],
          nextPeriod,
          (value) => refresh(() => nextPeriod = value),
        ),
        gap,
        const Text('Sort by', style: strong),
        choices(
          ['Newest first', 'Oldest first', 'Highest total', 'Lowest total'],
          nextSort,
          (value) => refresh(() => nextSort = value),
        ),
        gap,
        primary('Apply filters', () {
          change(() {
            sort = nextSort;
            period = nextPeriod;
          });
          c.pop();
        }),
        link('Reset filters', () {
          change(() {
            sort = 'Newest first';
            period = 'Any time';
            status = 'All';
          });
          c.pop();
        }),
      ],
    );
  }

  List<Json> results(Store s) {
    final term = (query ?? '').trim().toLowerCase();
    final days = switch (period) {
      'Last 30 days' => 30,
      'Last 90 days' => 90,
      _ => null,
    };
    final cutoff = days == null
        ? null
        : s.clock().subtract(Duration(days: days)).millisecondsSinceEpoch;
    final items = s.rows('orders').where((order) {
      if (status == 'Active' && !_active(order)) return false;
      if (status != 'All' && status != 'Active' && order['status'] != status) {
        return false;
      }
      if (cutoff != null && order['time'] < cutoff) return false;
      return term.isEmpty ||
          "order #${order['id']}".toLowerCase().contains(term) ||
          List<Json>.from(
            order['lines'],
          ).any((l) => l['name'].toLowerCase().contains(term));
    }).toList();
    int rank(Json order) => switch (sort) {
      'Highest total' => -order['bill']['Total'],
      'Lowest total' => order['bill']['Total'],
      'Oldest first' => order['time'],
      _ => -order['time'],
    };
    return items..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final items = results(s);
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
                Widget gap(double n) => SizedBox(height: n * scale);
                Widget inset(Widget child) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14 * scale),
                  child: child,
                );
                return ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: (25 * scale - top).clamp(0, 32),
                    bottom: 20 * scale,
                  ),
                  children: [
                    BrandHeader(
                      scale,
                      wordmark: _wine,
                      leading: IconButton(
                        tooltip: 'Back',
                        onPressed: context.back,
                        icon: Icon(
                          CupertinoIcons.chevron_back,
                          color: _wine,
                          size: 27 * scale,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: query == null
                            ? 'Search orders'
                            : 'Close search',
                        onPressed: () =>
                            change(() => query = query == null ? '' : null),
                        icon: Icon(
                          query == null
                              ? CupertinoIcons.search
                              : CupertinoIcons.xmark,
                          color: _wine,
                          size: 30 * scale,
                        ),
                      ),
                    ),
                    gap(2),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 17 * scale,
                        right: 7 * scale,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                'My Orders',
                                style: orderHeading(34.5 * scale, color: _wine),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Filter orders',
                            onPressed: filters,
                            icon: Badge(
                              isLabelVisible:
                                  period != 'Any time' ||
                                  sort != 'Newest first',
                              backgroundColor: const Color(0xffbb7818),
                              child: Icon(
                                CupertinoIcons.slider_horizontal_3,
                                size: 32 * scale,
                                shadows: const [Shadow(color: _wine)],
                                color: _wine,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (query != null) ...[
                      gap(8),
                      inset(
                        TextField(
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Search by order ID or product',
                            prefixIcon: Icon(CupertinoIcons.search),
                          ),
                          onChanged: (v) => change(() => query = v),
                        ),
                      ),
                    ],
                    gap(8),
                    inset(
                      _StatusFilters(
                        scale,
                        status,
                        (v) => change(() => status = v),
                      ),
                    ),
                    gap(11),
                    inset(
                      Divider(
                        height: scale,
                        thickness: .9 * scale,
                        color: _gold,
                      ),
                    ),
                    gap(22),
                    if (s.pending != null)
                      inset(
                        nav(
                          context,
                          'Check pending payment',
                          "/checkout/status/${s.pending!['id']}",
                        ),
                      ),
                    if (s.failed != null)
                      inset(
                        nav(
                          context,
                          'Payment failed',
                          "/checkout/failed/${s.failed!['id']}",
                        ),
                      ),
                    if (items.isEmpty)
                      inset(
                        Text(
                          s.rows('orders').isEmpty
                              ? 'No orders yet.'
                              : 'No matching orders.',
                          style: orderDetail(16 * scale),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final (index, order) in items.take(limit).indexed) ...[
                      if (index > 0) gap(20),
                      _OrderCard(order, scale),
                    ],
                    if (items.length > limit) ...[
                      gap(16),
                      inset(
                        secondary(
                          'More orders',
                          () => setState(() => limit += 8),
                        ),
                      ),
                    ],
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

class _StatusFilters extends StatelessWidget {
  final double scale;
  final String selected;
  final ValueChanged<String> onSelect;
  const _StatusFilters(this.scale, this.selected, this.onSelect);

  @override
  Widget build(BuildContext context) {
    Widget chip(String label) {
      final active = selected == label;
      return Semantics(
        selected: active,
        button: true,
        child: InkWell(
          onTap: () => onSelect(label),
          borderRadius: BorderRadius.circular(30 * scale),
          child: Container(
            constraints: BoxConstraints(minHeight: 48 * scale),
            alignment: Alignment.center,
            child: Container(
              alignment: Alignment.center,
              constraints: BoxConstraints(minHeight: 34 * scale),
              padding: EdgeInsets.symmetric(
                horizontal: 6 * scale,
                vertical: 4 * scale,
              ),
              decoration: BoxDecoration(
                color: active ? _wine : null,
                border: Border.all(color: _wine, width: scale),
                borderRadius: BorderRadius.circular(24 * scale),
              ),
              child: Text(
                label,
                style: orderHeading(
                  16 * scale,
                  color: active ? orderCream : _wine,
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (context.scale > 1.15) {
      return Wrap(
        spacing: 10 * scale,
        children: [
          for (final label in _filters)
            SizedBox(width: 194 * scale, child: chip(label)),
        ],
      );
    }
    return Row(
      spacing: 10 * scale,
      children: [
        for (final (i, label) in _filters.indexed)
          Expanded(flex: const [79, 86, 100, 103][i], child: chip(label)),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Json order;
  final double scale;
  const _OrderCard(this.order, this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final lines = List<Json>.from(order['lines']);
    final active = _active(order);
    final delivered = order['status'] == 'Delivered';
    final review =
        delivered && lines.any((line) => s.eligible(order, line, 'review'));
    final path = "/orders/${order['id']}";
    final total = money(order['bill']['Total']);
    final placed = DateTime.fromMillisecondsSinceEpoch(order['time']);
    final date = delivered && order['delivered'] != null
        ? "Delivered ${day(order['delivered'])}"
        : "Placed ${day(order['time'])}";
    final single = lines.length == 1;
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget inset(Widget child, [double n = 5]) => Padding(
      padding: EdgeInsets.symmetric(horizontal: n * scale),
      child: child,
    );
    void open() => context.push(path);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * scale),
      padding: const EdgeInsets.fromLTRB(10, 14.5, 10, 17) * scale,
      decoration: BoxDecoration(
        border: Border.all(color: _gold, width: scale),
        borderRadius: BorderRadius.circular(14 * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          inset(
            InkWell(
              onTap: open,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6 * scale,
                      runSpacing: 5 * scale,
                      children: [
                        Text(
                          "Order #${order['id']}",
                          style: orderHeading(23.5 * scale, color: _wine),
                        ),
                        _StatusBadge(order['status'], scale),
                      ],
                    ),
                  ),
                  gap(1),
                  Text(date, style: orderDetail(14.5 * scale)),
                ],
              ),
            ),
            6,
          ),
          gap(9.5),
          inset(
            Divider(height: scale, thickness: .8 * scale, color: orderTan),
            6,
          ),
          gap(11),
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) ...[
              gap(5),
              Divider(
                height: scale,
                indent: 119 * scale,
                endIndent: 5 * scale,
                thickness: .6 * scale,
                color: orderTan,
              ),
              gap(3),
            ],
            inset(
              InkWell(
                onTap: open,
                child: OrderItemRow(
                  name: line['name'],
                  options: line['options'],
                  image: line['image'],
                  unitPrice: line['price'],
                  qty: line['qty'],
                  scale: scale,
                  photoSize: single
                      ? const Size(111, 97)
                      : const Size(104, 87.5),
                ),
              ),
            ),
          ],
          gap(13),
          if (active) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(14, 7, 11, 7) * scale,
              constraints: BoxConstraints(minHeight: 41 * scale),
              decoration: BoxDecoration(
                color: const Color(0xfffbe2dc),
                borderRadius: BorderRadius.circular(11 * scale),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    color: _wine,
                    size: 26 * scale,
                    shadows: const [Shadow(color: _wine)],
                  ),
                  SizedBox(width: 13 * scale),
                  Expanded(
                    child: Text(
                      lines.any((line) => line['delay'] != null)
                          ? 'Delivery delayed'
                          : 'Arriving ${deliveryWindow(placed)}',
                      style: orderHeading(17 * scale, color: _wine),
                    ),
                  ),
                  SizedBox(width: 5 * scale),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 145 * scale),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        total,
                        style: orderHeading(21.5 * scale, color: _wine),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            gap(16),
          ],
          inset(
            _OrderActions(
              scale,
              path,
              active: active,
              onRate: review ? () => showOrderReview(context, order) : null,
            ),
            2,
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final double scale;
  const _StatusBadge(this.status, this.scale);

  @override
  Widget build(BuildContext context) {
    final (icon, foreground, background) = switch (status) {
      'Delivered' => (
        Icons.check_rounded,
        const Color(0xff215608),
        const Color(0xffe4e9ce),
      ),
      'Cancelled' => (Icons.close_rounded, _wine, const Color(0xfffbe2dc)),
      'Confirmed' || 'Packed' => (
        CupertinoIcons.cube,
        const Color(0xff764210),
        const Color(0xfff6e5cb),
      ),
      _ => (
        Icons.local_shipping_outlined,
        const Color(0xff183b58),
        const Color(0xffdae6f3),
      ),
    };
    return Container(
      constraints: BoxConstraints(minWidth: 116 * scale, minHeight: 31 * scale),
      padding: EdgeInsets.symmetric(horizontal: 9 * scale, vertical: 3 * scale),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: foreground,
            size: 24 * scale,
            shadows: [Shadow(color: foreground)],
          ),
          SizedBox(width: 9 * scale),
          Flexible(
            child: Text(
              status,
              style: orderHeading(15 * scale, color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderActions extends StatelessWidget {
  final double scale;
  final String path;
  final bool active;
  final VoidCallback? onRate;
  const _OrderActions(
    this.scale,
    this.path, {
    required this.active,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    Widget button(
      String label,
      VoidCallback action, {
      bool primary = false,
      bool star = false,
    }) => Material(
      color: primary ? _wine : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10 * scale),
        side: BorderSide(color: _wine, width: scale),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action,
        child: Container(
          constraints: BoxConstraints(minHeight: 39.5 * scale),
          padding: EdgeInsets.symmetric(
            horizontal: 6 * scale,
            vertical: 6 * scale,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (star) ...[
                Icon(
                  CupertinoIcons.star,
                  size: 23 * scale,
                  color: _wine,
                  shadows: const [Shadow(color: _wine)],
                ),
                SizedBox(width: 8 * scale),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: orderHeading(
                    18 * scale,
                    color: primary ? orderCream : _wine,
                  ),
                ),
              ),
              if (primary) ...[
                SizedBox(width: 10 * scale),
                Icon(
                  CupertinoIcons.arrow_right,
                  color: orderCream,
                  size: 22 * scale,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final actions = [
      button('View Details', () => context.push(path)),
      if (active)
        button('Track Order', () => context.push('$path/track'), primary: true),
      if (onRate != null) button('Rate Order', onRate!, star: true),
    ];
    if (context.scale > 1.25) {
      return Column(spacing: 8 * scale, children: actions);
    }
    return Row(
      spacing: 8 * scale,
      children: [for (final action in actions) Expanded(child: action)],
    );
  }
}
