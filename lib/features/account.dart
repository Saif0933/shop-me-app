import '../shared/ui.dart';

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

class Account extends StatelessWidget {
  const Account({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Frame(
      'Account',
      page([
        if (s.signed)
          panel([
            Text(
              (s.user['name'] ?? '') == '' ? 'My profile' : s.user['name'],
              style: title,
            ),
            Text(s.masked),
            nav(context, 'Edit profile', '/account/edit'),
          ])
        else
          panel([
            const Text('Welcome to ${Config.brand}', style: title),
            gap,
            primary('Sign in', () => context.push('/login')),
          ]),
        nav(context, 'Orders', '/orders', Icons.shopping_bag_outlined),
        nav(context, 'Addresses', '/addresses', Icons.location_on_outlined),
        nav(
          context,
          'Notifications',
          '/notifications',
          Icons.notifications_outlined,
        ),
        nav(context, 'Help', '/help', Icons.help_outline),
        nav(context, 'Settings', '/settings', Icons.settings_outlined),
        space,
        const Text('Demo policies', style: head),
        for (final key in policies.keys)
          nav(
            context,
            key[0].toUpperCase() + key.substring(1),
            '/policies/$key',
          ),
      ]),
      root: true,
    );
  }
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
          secondary(
            'Sign out',
            s.busy
                ? null
                : () async {
                    if (await confirm(
                          context,
                          'Sign out on this device?',
                          'Sign out',
                        ) &&
                        context.mounted) {
                      s.logout();
                      context.go('/home');
                    }
                  },
          ),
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
    final notices = {
      if (s.user['service'] != false)
        for (final o in s.rows('orders'))
          "${o['id']} · ${o['status']}": "/orders/${o['id']}",
      if (s.user['marketing'] == true)
        'Demo offer · GIFT300': '/offers?bag=true',
    };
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
    return Frame(
      'Help',
      page([
        entry(
          'Search FAQs',
          (v) => setState(() => query = v.toLowerCase()),
          required: false,
        ),
        if (found.isEmpty) const Text('No answers found'),
        for (final e in found)
          ExpansionTile(title: Text(e.key), children: [Text(e.value)]),
        space,
        if (ticket != null)
          note('Demo ticket submitted · $ticket', good: true)
        else ...[
          const Text('Ask for help', style: title),
          if (s.signed)
            choices(
              ['No order', ...s.rows('orders').map((o) => o['id'] as String)],
              order ?? 'No order',
              (v) => setState(() => order = v == 'No order' ? null : v),
            ),
          choices(
            ['Delivery', 'Product', 'Payment', 'Returns'],
            topic,
            (v) => setState(() => topic = v),
          ),
          gap,
          entry('Message', (v) => message = v.trim(), lines: 4),
          if (error != null) note(error!),
          primary('Submit', () {
            if (s.offline || message.isEmpty) {
              setState(
                () => error = s.offline
                    ? 'Offline. Reconnect and retry.'
                    : 'Enter a message',
              );
              return;
            }
            setState(() => ticket = s.id('T'));
            s.user['tickets'].add({
              'id': ticket,
              'order': order,
              'topic': topic,
              'text': message,
            });
            s.changed();
          }),
        ],
      ]),
    );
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
