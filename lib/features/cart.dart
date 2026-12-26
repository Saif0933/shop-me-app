import '../shared/ui.dart';
import 'product.dart';

class Cart extends StatelessWidget {
  const Cart({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Frame(
      'Shopping bag',
      s.bag.isEmpty
          ? empty(context, 'Your bag is empty')
          : page([
              if (s.pending != null)
                nav(
                  context,
                  'Payment in progress',
                  "/checkout/status/${s.pending!['id']}",
                ),
              for (final e in s.bag.entries) BagLine(e.key, e.value),
              nav(
                context,
                s.user['coupon'] == null || s.user['coupon'] == ''
                    ? 'Apply coupon'
                    : 'Coupon · ${s.user['coupon']}',
                '/offers?bag=true',
                Icons.local_offer_outlined,
              ),
              billView(s.bagBill.json),
              if (!s.valid(s.bag))
                note('Resolve stock issues before checkout.'),
              primary(
                'Checkout · ${money(s.bagBill.total)}',
                !s.valid(s.bag) || s.busy || s.pending != null
                    ? null
                    : () {
                        s.begin();
                        context.push('/checkout');
                      },
              ),
            ]),
      root: true,
    );
  }
}

class BagLine extends StatelessWidget {
  final String id;
  final int qty;
  const BagLine(this.id, this.qty, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop, p = s.owner(id), v = s.sku(id);
    final locked = s.pending != null || s.busy;
    return panel([
      Row(
        children: [
          Photo(v.image, p.name, size: 64),
          gap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: strong),
                Text(v.label, style: caption),
                Text(money(v.price * qty)),
              ],
            ),
          ),
        ],
      ),
      if (qty > v.stock)
        note('Only ${v.stock} available. Edit or remove this item.'),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          action(
            'Decrease',
            Icons.remove,
            locked || qty == 1 ? null : () => s.change(id, qty - 1),
          ),
          Text('$qty'),
          action(
            'Increase',
            Icons.add,
            locked || qty >= v.stock ? null : () => s.change(id, qty + 1),
          ),
          link('Edit', locked ? null : () => variants(context, p, existing: v)),
        ],
      ),
      Wrap(
        children: [
          link(
            'Save for later',
            locked
                ? null
                : () {
                    if (!s.list('saved').contains(p.id)) s.save(p.id);
                    s.change(id, 0);
                  },
          ),
          link(
            'Remove',
            locked
                ? null
                : () {
                    s.change(id, 0);
                    context.say(
                      'Removed from bag',
                      undo: () {
                        if (!s.change(id, (s.bag[id] ?? 0) + qty) &&
                            context.mounted) {
                          context.say('Stock has changed.');
                        }
                      },
                    );
                  },
          ),
        ],
      ),
    ]);
  }
}

class Offers extends StatefulWidget {
  final bool bag;
  const Offers(this.bag, {super.key});
  @override
  State<Offers> createState() => _OffersState();
}

class _OffersState extends State<Offers> {
  String code = '', error = '';
  @override
  Widget build(BuildContext context) {
    final s = context.shop,
        amount = widget.bag ? s.subtotal(s.bag) : s.revisedSubtotal;
    final issue = s.gateway.offerError('GIFT300', amount, s.now);
    void apply(String value) {
      final problem = s.gateway.offerError(value, amount, s.now);
      if (value != '' && problem != null) {
        setState(() => error = problem);
        return;
      }
      if (widget.bag) {
        s.update({'coupon': value});
      } else {
        s.coupon(value);
      }
      context.back();
      context.say(
        value == ''
            ? 'Coupon removed'
            : 'You saved ${money(s.gateway.bill(amount, value, s.now).savings)}',
      );
    }

    return Frame(
      'Offers',
      page([
        entry('Coupon code', (v) => code = v.trim().toUpperCase()),
        if (error != '') note(error),
        primary('Apply code', () => apply(code.isEmpty ? ' ' : code)),
        space,
        panel([
          const Text('GIFT300', style: head),
          const Text(
            'Demo · Save ₹300 on items worth ₹3,000 or more. Valid through 31 Dec 2030 UTC.',
          ),
          if (issue != null) note(issue),
          link('Apply GIFT300', issue == null ? () => apply('GIFT300') : null),
        ]),
        if ((widget.bag ? s.user['coupon'] ?? '' : s.code) != '')
          secondary('Remove coupon', () => apply('')),
      ]),
    );
  }
}

class Addresses extends StatelessWidget {
  const Addresses({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Frame(
      'Addresses',
      page([
        primary('Add address', () => context.push('/addresses/edit')),
        space,
        if (s.rows('addresses').isEmpty) const Text('No saved addresses'),
        for (final a in s.rows('addresses'))
          panel([
            Text(
              "${a['Type']}${s.user['default'] == a['id'] ? ' · Default' : ''}",
              style: strong,
            ),
            Text(addressText(a)),
            Wrap(
              children: [
                link(
                  'Edit',
                  () => context.push("/addresses/edit?id=${a['id']}"),
                ),
                link(
                  'Set default',
                  () => s.update({'default': a['id'], 'selected': a['id']}),
                ),
                link('Delete', () async {
                  if (await confirm(
                    context,
                    'Delete this address?',
                    'Delete',
                  )) {
                    s.removeAddress(a['id']);
                  }
                }),
              ],
            ),
            secondary(s.selected == a ? '✓ Selected' : 'Use address', () {
              s.update({'selected': a['id']});
              context.back();
            }),
          ]),
      ]),
    );
  }
}

class AddressForm extends StatefulWidget {
  final Json? original;
  const AddressForm(this.original, {super.key});
  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  final form = GlobalKey<FormState>();
  late final Json data = {
    'Type': 'Home',
    'default': false,
    ...?widget.original,
    if (widget.original != null)
      'default': widget.original!['id'] == context.read.user['default'],
  };
  bool dirty = false;
  Future<void> leave() async {
    if (!dirty || await confirm(context, 'Discard unsaved edits?', 'Discard')) {
      if (mounted) context.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (did, _) {
        if (!did) leave();
      },
      child: Frame(
        'Delivery address',
        Form(
          key: form,
          child: SingleChildScrollView(
            padding: pad,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in [
                  'Recipient',
                  'Mobile',
                  'PIN',
                  'House and street',
                  'Locality',
                  'City',
                  'State',
                  'Landmark',
                ])
                  entry(
                    field,
                    (v) {
                      data[field] = v.trim();
                      if (!dirty) setState(() => dirty = true);
                    },
                    initial: data[field],
                    required: field != 'Landmark',
                    keyboard: field == 'Mobile'
                        ? TextInputType.phone
                        : field == 'PIN'
                        ? TextInputType.number
                        : null,
                    validate: (v) => field == 'Mobile' && normalize(v) == null
                        ? 'Invalid mobile number'
                        : field == 'PIN' && !validPin(v)
                        ? 'Enter a six-digit PIN'
                        : null,
                  ),
                choices(
                  ['Home', 'Work', 'Other'],
                  data['Type'],
                  (v) => setState(() {
                    dirty = true;
                    data['Type'] = v;
                  }),
                ),
                SwitchListTile(
                  title: const Text('Default address'),
                  value: data['default'],
                  onChanged: (v) => setState(() {
                    dirty = true;
                    data['default'] = v;
                  }),
                ),
                if (s.offline) note('Reconnect to save this address.'),
                primary(
                  'Save address',
                  s.offline
                      ? null
                      : () {
                          final invalid = form.currentState!
                              .validateGranularly();
                          if (invalid.isEmpty) {
                            s.address(data);
                            context.back();
                          } else {
                            Scrollable.ensureVisible(invalid.first.context);
                          }
                        },
                ),
              ],
            ),
          ),
        ),
        onBack: leave,
      ),
    );
  }
}
