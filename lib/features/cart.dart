import 'package:flutter/cupertino.dart' show CupertinoIcons;
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/ui.dart';
import 'product.dart';

part 'addresses.dart';
part 'cart_screen.dart';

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
                            if (context.canPop()) {
                              context.pop(s.selected!['id']);
                            } else {
                              context.go('/addresses');
                            }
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
