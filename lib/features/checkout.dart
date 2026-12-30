import 'dart:async';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/ui.dart';

part 'checkout_review.dart';
part 'payment.dart';

class Payment extends StatefulWidget {
  const Payment({super.key});
  @override
  State<Payment> createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  String scenario = 'Success';
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!context.read.quoted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> details() async {
    final s = context.read;
    final selection = await sheet<String>(context, 'Order summary', (c, _) {
      final scale = (c.width / 426).clamp(.8, 1.1);
      return [
        for (final entry in s.lines.entries) ...[
          OrderItemRow(
            name: s.owner(entry.key).name,
            options: s.sku(entry.key).label,
            image: s.sku(entry.key).image,
            qty: entry.value,
            unitPrice: s.currentPrice(entry.key),
            scale: scale,
            photoSize: Size(76 * scale, 67 * scale),
          ),
          gap,
        ],
        PriceDetails(scale, checkout: true),
        space,
        Text('Demo payment', style: orderHeading(18)),
        const Text('No funds will move. Never enter banking details here.'),
        if (!s.cod) const Text('COD unavailable above ₹5,000.', style: caption),
        if (s.user['method'] != 'COD') ...[
          gap,
          const Text('Simulate provider result', style: strong),
          choices(
            ['Success', 'Failure', 'Pending'],
            scenario,
            (v) => Navigator.pop(c, v),
          ),
        ],
      ];
    });
    if (mounted && selection != null) setState(() => scenario = selection);
  }

  Future<void> pay() async {
    final path = await context.read.submit(scenario);
    if (mounted && path != null) context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    if (s.pending != null && !s.busy) return Outcome('status', s.pending!);
    final method = s.user['method'] ?? 'UPI';
    final blocked =
        s.block ??
        (s.quoted
            ? null
            : 'Quote expired or changed. Review your order again.');
    final top = MediaQuery.paddingOf(context).top;
    void review() => context.canPop() ? context.pop() : context.go('/checkout');
    void cart() => context.go('/cart');
    void choose(String value) {
      if (s.busy) return;
      if (value == 'COD' && !s.cod) {
        context.say('COD unavailable above ₹5,000.');
        return;
      }
      s.update({'method': value});
    }

    return Scaffold(
      backgroundColor: _payCream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                Widget gap(double n) => SizedBox(height: n * scale);
                final footer = _PayFooter(
                  scale,
                  method == 'COD',
                  blocked != null || s.busy || method == 'COD' && !s.cod
                      ? null
                      : pay,
                );
                final sticky = bounds.maxHeight > 450 && context.scale <= 1.4;
                final body = SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: (21 * scale - top).clamp(0, 32),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PaymentHeader(scale, review, cart),
                      _Steps(scale, cart, onReview: review),
                      gap(14),
                      _PayBanner(scale, details),
                      Container(
                        alignment: Alignment.centerLeft,
                        constraints: BoxConstraints(minHeight: 53 * scale),
                        padding: EdgeInsets.fromLTRB(
                          12.5 * scale,
                          5 * scale,
                          12.5 * scale,
                          10 * scale,
                        ),
                        child: Text(
                          'Choose payment method',
                          style: _payTitle(23.2 * scale),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 7.5 * scale),
                        child: Column(
                          children: [
                            _UpiPanel(
                              scale,
                              method == 'UPI',
                              () => choose('UPI'),
                            ),
                            gap(14.5),
                            for (final option in _methods)
                              _MethodRow(
                                scale,
                                option,
                                method == option.id,
                                () => choose(option.id),
                              ),
                          ],
                        ),
                      ),
                      if (blocked != null)
                        Padding(
                          padding: pad,
                          child: Column(
                            children: [
                              note(blocked),
                              secondary('Review order', review),
                            ],
                          ),
                        ),
                      if (!sticky) footer,
                    ],
                  ),
                );
                if (!sticky) return body;
                return Column(
                  children: [
                    Expanded(child: body),
                    footer,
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

class Outcome extends StatelessWidget {
  final String type;
  final Json record;
  const Outcome(this.type, this.record, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop, id = record['id'];
    final success = type == 'success', failed = type == 'failed';
    final label = success
        ? 'Order confirmed'
        : failed
        ? 'Payment failed'
        : 'Payment pending';
    return Frame(
      label,
      page([
        space,
        Icon(
          success
              ? Icons.check_circle_outline
              : failed
              ? Icons.error_outline
              : Icons.schedule,
          size: 64,
          color: success
              ? green
              : failed
              ? red
              : brass,
        ),
        gap,
        Text(label, style: title, textAlign: TextAlign.center),
        space,
        pair('Reference', id),
        pair('Total', money(record['bill']['Total']), bold: true),
        gap,
        if (success) ...[
          Text(record['payment']),
          const Text('Demo estimate · 3–5 working days'),
          space,
          primary('View order', () => context.go('/orders/$id')),
          secondary('Continue shopping', () => context.go('/home')),
        ] else if (failed) ...[
          const Text(
            'The demo provider declined this attempt. Your items are still available.',
          ),
          primary('Retry or change method', () {
            if (s.block == null) s.requote();
            context.go(s.block == null ? '/checkout/payment' : '/checkout');
          }),
        ] else ...[
          const Text(
            'We have no final payment result yet. Check this attempt before paying again.',
          ),
          if (s.offline) note('Reconnect to check status.'),
          primary(
            'Check status',
            s.offline || s.busy
                ? null
                : () {
                    final path = s.reconcile(id);
                    if (path != null) context.go(path);
                  },
          ),
          secondary('Go to orders', () => context.go('/orders')),
        ],
      ]),
      onBack: () => context.go(success ? '/home' : '/orders'),
    );
  }
}
