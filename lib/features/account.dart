import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'orders.dart' show showOrderReview;
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/service_ui.dart';
import '../shared/profile_photo.dart';
import '../shared/shopping_icon.dart';
import '../shared/ui.dart';

part 'account_screen.dart';

const policies = {
  'terms':
      'This sample store is for testing. No sales contract, live payment or physical shipment is created.',
  'privacy':
      'Use fictional details only. Demo profiles, delivery details and order history are stored on this device. Delete your demo account to remove them.',
  'shipping':
      'Demo estimates are shown after a PIN check. Shipping costs ₹49 per order. Availability varies by SKU.',
  'cancellation':
      'In this demo, you can request cancellation for eligible quantities before packing. The decision appears in Orders.',
  'returns':
      'Read the item-specific terms before paying. Eligible unused items with tags can be requested for return or exchange within seven days of delivery. The demo shows pickup, inspection and refund or replacement steps.',
  'care':
      'Store leather in a dry place. Keep plated jewellery away from water and fragrance. Check each product for specific care instructions.',
};

Future<void> _signOut(BuildContext context) async {
  if (await confirm(context, 'Sign out on this device?', 'Sign out') &&
      context.mounted) {
    context.read.logout();
    context.go('/login');
  }
}

void _showPolicies(BuildContext context) {
  sheet<void>(
    context,
    'Privacy & Policies',
    (_, _) => [
      for (final key in policies.keys)
        nav(context, key[0].toUpperCase() + key.substring(1), '/policies/$key'),
    ],
  );
}

void _showActivity(BuildContext context, {required bool reviews}) {
  if (!context.read.signed) {
    context.push('/login');
    return;
  }
  final kind = reviews ? 'review' : 'return';
  sheet<void>(context, reviews ? 'My Reviews' : 'Returns & Refunds', (
    context,
    _,
  ) {
    final s = context.shop;
    final history = s.rows(reviews ? 'reviews' : 'requests');
    final orders = s
        .rows('orders')
        .where(
          (order) => List<Json>.from(
            order['lines'],
          ).any((line) => s.eligible(order, line, kind)),
        );
    return [
      if (history.isEmpty)
        Text(reviews ? 'No reviews yet.' : 'No requests yet.'),
      for (final item in history)
        if (reviews)
          ListTile(
            title: Text("${s.owner(item['sku']).name} · ${item['stars']}/5"),
            subtitle: Text(item['text']),
            onTap: () => context.push("/orders/${item['order']}"),
          )
        else
          nav(
            context,
            "${item['kind']} · ${item['id']}",
            "/requests/${item['id']}",
          ),
      if (orders.isNotEmpty) ...[
        space,
        Text(reviews ? 'Write a review' : 'Return or exchange', style: head),
        for (final order in orders)
          if (reviews)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text("Order ${order['id']}"),
              trailing: const Icon(CupertinoIcons.star),
              onTap: () => showOrderReview(context, order),
            )
          else
            nav(
              context,
              "Order ${order['id']}",
              "/orders/${order['id']}/return",
            ),
      ],
      if (!reviews) nav(context, 'Return policy', '/policies/returns'),
    ];
  });
}

class Settings extends StatelessWidget {
  const Settings({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Frame(
      'Settings',
      page([
        if (s.signed) ...[
          const Text(
            'In-app notifications only. Device push is unavailable in this demo.',
            style: caption,
          ),
          SwitchListTile(
            title: const Text('Service updates'),
            value: s.user['service'] ?? true,
            onChanged: (v) => s.update({'service': v}),
          ),
          SwitchListTile(
            title: const Text('Marketing offers'),
            value: s.user['marketing'] ?? false,
            onChanged: (v) => s.update({'marketing': v}),
          ),
        ],
        ListTile(
          title: const Text('Clear recent searches'),
          onTap: () {
            s.update({'queries': []});
            context.say('Search history cleared.');
          },
        ),
        SwitchListTile(
          title: const Text('Simulate offline'),
          subtitle: const Text('Demo testing'),
          value: s.offline,
          onChanged: (_) => s.toggleOffline(),
        ),
        if (s.signed) ...[
          nav(context, 'Delete account', '/account/delete'),
          secondary('Sign out', s.busy ? null : () => _signOut(context)),
        ],
      ]),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final notices = s.notices;
    return Frame(
      'Notifications',
      page([
        if (notices.isEmpty) const Text('No notifications yet'),
        for (final e in notices.entries)
          ListTile(
            leading: Icon(
              s.list('read').contains(e.key)
                  ? Icons.drafts_outlined
                  : Icons.mail_outline,
            ),
            title: Text(e.key),
            onTap: () {
              s.remember('read', e.key);
              context.push(e.value);
            },
          ),
        nav(context, 'Notification settings', '/settings'),
      ]),
    );
  }
}

class Help extends StatefulWidget {
  final String? order;
  const Help(this.order, {super.key});
  @override
  State<Help> createState() => _HelpState();
}

class _HelpState extends State<Help> {
  String query = '', message = '', topic = 'Delivery';
  String? error, ticket;
  late String? order = widget.order;
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final faq = {
      'How can I track an order?': 'Open Account, then Orders and Track order.',
      'Can I return my item?': policies['returns']!,
      'How do I check delivery?': policies['shipping']!,
      'How do I choose a size?':
          'Use the size guide beside the options on the product page.',
    };
    final found = faq.entries.where(
      (e) => '${e.key} ${e.value}'.toLowerCase().contains(query),
    );
    final current = s.find('orders', order);
    void submit() {
      if (s.offline || message.isEmpty) {
        setState(
          () => error = s.offline
              ? 'Offline. Reconnect and retry.'
              : 'Enter a message',
        );
        return;
      }
      if (ticket != null) return;
      setState(() => ticket = s.id('T'));
      s.user['tickets'].add({
        'id': ticket,
        'order': order,
        'topic': topic,
        'text': message,
      });
      s.changed();
      FocusScope.of(context).unfocus();
    }

    return ServicePage('Help', [
      ServiceBanner(
        Icons.headset_mic_outlined,
        'How can we help?',
        current == null
            ? 'Browse answers or send us a message.'
            : "Order #${current['id']}  ·  ${current['status']}",
      ),
      serviceTitle('Quick answers'),
      TextFormField(
        decoration: serviceInput('Search FAQs', icon: CupertinoIcons.search),
        onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
      ),
      const SizedBox(height: 8),
      if (found.isEmpty)
        const Text('No answers found')
      else
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Column(
            children: [
              for (final e in found) ...[
                ExpansionTile(
                  key: ValueKey(e.key),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 3),
                  childrenPadding: const EdgeInsets.fromLTRB(4, 0, 10, 14),
                  dense: true,
                  minTileHeight: 46,
                  iconColor: _wine,
                  collapsedIconColor: _wine,
                  expandedAlignment: Alignment.centerLeft,
                  title: Text(e.key, style: orderDetail(15, ink)),
                  children: [Text(e.value, style: orderDetail(14))],
                ),
                const Divider(height: 1, color: orderTan, thickness: .6),
              ],
            ],
          ),
        ),
      if (ticket != null) ...[
        const SizedBox(height: 22),
        Semantics(
          liveRegion: true,
          child: ServiceBanner(
            Icons.check_rounded,
            'Demo ticket submitted',
            'Reference #$ticket  ·  $topic',
          ),
        ),
      ] else ...[
        serviceTitle('Ask for help'),
        if (s.signed && s.rows('orders').isNotEmpty) ...[
          serviceCard(
            Row(
              children: [
                const Icon(CupertinoIcons.cube_box, color: _wine),
                const SizedBox(width: 10),
                Expanded(child: Text('Order', style: orderHeading(16))),
                Flexible(
                  child: Text(
                    order ?? 'No order',
                    style: orderDetail(15, _wine),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(CupertinoIcons.chevron_down, size: 18, color: _wine),
              ],
            ),
            onTap: () => sheet<void>(
              context,
              'Select order',
              (c, _) => [
                for (final id in [
                  null,
                  ...s.rows('orders').map((o) => o['id'] as String),
                ])
                  ListTile(
                    title: Text(id ?? 'No order'),
                    selected: id == order,
                    onTap: () {
                      setState(() => order = id);
                      Navigator.pop(c);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 13),
        ],
        serviceOptions(
          const ['Delivery', 'Product', 'Payment', 'Returns'],
          topic,
          (v) => setState(() => topic = v),
        ),
        const SizedBox(height: 13),
        TextFormField(
          key: const ValueKey('help-message'),
          decoration: serviceInput('Describe what happened…'),
          minLines: 3,
          maxLines: 6,
          onChanged: (v) {
            message = v.trim();
            if (error != null) setState(() => error = null);
          },
        ),
        if (error != null) note(error!),
        const SizedBox(height: 14),
        serviceSubmit('Submit', submit, icon: CupertinoIcons.paperplane),
      ],
    ]);
  }
}

class Policy extends StatelessWidget {
  final String slug;
  const Policy(this.slug, {super.key});
  @override
  Widget build(BuildContext context) => policies.containsKey(slug)
      ? Frame(
          'Demo policy',
          page([
            Text(slug.toUpperCase(), style: title),
            const Text('Sample v1 · Effective 26 Dec 2026', style: caption),
            space,
            Text(policies[slug]!),
          ]),
        )
      : const Missing();
}
