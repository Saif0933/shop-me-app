import 'dart:async';
import '../shared/ui.dart';

class Checkout extends StatelessWidget {
  const Checkout({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    if (s.pending != null) return Outcome('status', s.pending!);
    if (s.lines.isEmpty) {
      return Frame('Checkout', empty(context, 'Your bag is empty'));
    }
    return Frame(
      'Checkout',
      page([
        if (s.notice != null) note(s.notice!),
        panel([
          const Text('Deliver to', style: head),
          if (s.selected != null) Text(addressText(s.selected!)),
          nav(
            context,
            s.selected == null ? 'Select address' : 'Change address',
            '/addresses',
          ),
          if (s.selected != null && s.block == null)
            const Text('Demo estimate · 3–5 working days', style: caption),
          nav(context, 'Shipping policy', '/policies/shipping'),
        ]),
        for (final e in s.lines.entries)
          panel([
            pair(
              '${s.owner(e.key).name} × ${e.value}',
              money(s.currentPrice(e.key) * e.value),
              bold: true,
            ),
            Text(s.sku(e.key).label),
            Text(s.owner(e.key).policy, style: caption),
          ]),
        if (!s.isolated)
          link('Edit bag', () => context.go('/cart'))
        else
          link(
            'Change item',
            () => context.push('/product/${s.owner(s.lines.keys.single).id}'),
          ),
        if (Config.gift)
          entry(
            'Gift message (optional)',
            (v) => s.update({'gift': v}),
            initial: s.user['gift'],
            required: false,
            lines: 2,
          ),
        nav(
          context,
          s.code == '' ? 'Apply coupon' : 'Coupon · ${s.code}',
          '/offers',
        ),
        if (s.priceChange)
          CheckboxListTile(
            title: const Text('Accept updated passport cover price'),
            subtitle: const Text('Demo price change · ₹100 more per cover'),
            value: s.user['accepted'] == true,
            onChanged: (v) => s.update({'accepted': v}),
          ),
        billView(s.bill.json),
        nav(context, 'Cancellations', '/policies/cancellation'),
        nav(context, 'Returns', '/policies/returns'),
        if (s.block != null) note(s.block!),
        primary(
          'Continue to payment',
          s.block == null
              ? () {
                  s.requote();
                  context.push('/checkout/payment');
                }
              : null,
        ),
      ]),
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final method = s.user['method'] ?? 'UPI';
    if (s.pending != null && !s.busy) return Outcome('status', s.pending!);
    return Frame(
      'Payment',
      page([
        const Text('Demo payment', style: title),
        const Text(
          'No funds will move. UPI, card and net banking use a simulated provider. Never enter banking details here.',
        ),
        space,
        choices(['UPI', 'Cards', 'Net banking', 'COD'], method, (v) {
          if (!s.busy) s.update({'method': v});
        }, disabled: ifCodDisabled(s)),
        if (!s.cod) const Text('COD unavailable above ₹5,000.', style: caption),
        if (method != 'COD') ...[
          space,
          const Text('Simulate provider result', style: strong),
          choices(
            ['Success', 'Failure', 'Pending'],
            scenario,
            (v) => setState(() => scenario = v),
          ),
        ],
        space,
        billView(s.bill.json),
        if (s.block != null || !s.quoted) ...[
          note(s.block ?? 'Quote expired or changed. Review your order again.'),
          secondary('Review order', () => context.replace('/checkout')),
        ],
        primary(
          method == 'COD' ? 'Place COD order' : 'Pay ${money(s.bill.total)}',
          !s.quoted || s.block != null || s.busy || method == 'COD' && !s.cod
              ? null
              : () async {
                  final path = await s.submit(scenario);
                  if (context.mounted && path != null) context.go(path);
                },
        ),
      ]),
    );
  }

  Set<String> ifCodDisabled(Store s) => s.cod ? {} : {'COD'};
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
