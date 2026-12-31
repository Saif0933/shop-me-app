part of 'account.dart';

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.shop;
    final notices = store.notices;
    final read = store.list('read').toSet();
    final unread = notices.keys.where((key) => !read.contains(key)).length;
    final enabled =
        store.user['service'] != false || store.user['marketing'] == true;

    return ServicePage('Notifications', [
      ServiceBanner(
        unread == 0 ? CupertinoIcons.bell : CupertinoIcons.bell_fill,
        notices.isEmpty
            ? 'No notifications yet'
            : unread == 0
            ? 'You’re all caught up'
            : '$unread unread ${unread == 1 ? 'update' : 'updates'}',
        !enabled
            ? 'Turn on updates in notification settings.'
            : notices.isEmpty
            ? 'New updates will appear here.'
            : unread == 0
            ? 'You’ve read all your notifications.'
            : 'Tap a notification to see the details.',
      ),
      if (notices.isNotEmpty) ...[
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text('Your updates', style: _serif(21)),
            if (unread > 0)
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: _wine,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => store.markNoticesRead(notices.keys),
                icon: const Icon(Icons.done_all_rounded, size: 19),
                label: const Text('Mark all as read'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        for (final notice in notices.entries) ...[
          _NoticeCard(
            order: notice.value.order,
            unread: !read.contains(notice.key),
            onTap: () {
              store.markNoticesRead([notice.key]);
              context.push(notice.value.path);
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
      const SizedBox(height: 16),
      const Divider(height: 1, color: _sand),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(CupertinoIcons.gear_alt, color: _wine),
        title: Text('Notification settings', style: _serif(17)),
        trailing: const Icon(
          CupertinoIcons.chevron_forward,
          color: _wine,
          size: 18,
        ),
        onTap: () => context.push('/settings'),
      ),
    ]);
  }
}

class _NoticeCard extends StatelessWidget {
  final Json? order;
  final bool unread;
  final VoidCallback onTap;
  const _NoticeCard({
    required this.order,
    required this.unread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lines = List<Json>.from(order?['lines'] ?? const []);
    final status = order?['status'] as String?;
    final (icon, color) = switch (status) {
      'Delivered' => (CupertinoIcons.checkmark_circle_fill, green),
      'Cancelled' => (CupertinoIcons.xmark_circle_fill, red),
      'Shipped' || 'Out for delivery' => (
        Icons.local_shipping_outlined,
        const Color(0xff254d76),
      ),
      null => (Icons.local_offer_outlined, const Color(0xff95500a)),
      _ => (Icons.inventory_2_outlined, _wine),
    };
    final photo = lines.firstOrNull;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                status ?? 'Offer',
                style: orderDetail(
                  14,
                  color,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (unread)
              Semantics(
                label: 'Unread',
                child: const CircleAvatar(radius: 4, backgroundColor: _wine),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          order == null ? 'GIFT300' : "Order #${order!['id']}",
          style: _serif(18),
        ),
        const SizedBox(height: 4),
        Text(
          order == null
              ? 'Save ₹300 on items worth ₹3,000 or more.'
              : lines.map((line) => line['name']).join(' · '),
          style: orderDetail(14),
        ),
      ],
    );
    return serviceCard(
      Row(
        children: [
          if (!context.compact) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.square(
                dimension: 78,
                child: photo == null
                    ? const ColoredBox(
                        color: Color(0xffffe6c7),
                        child: Icon(
                          CupertinoIcons.gift,
                          size: 36,
                          color: _wine,
                        ),
                      )
                    : OrderPhoto(photo['image'], photo['name']),
              ),
            ),
            const SizedBox(width: 13),
          ],
          Expanded(child: details),
          const SizedBox(width: 8),
          const Icon(CupertinoIcons.chevron_forward, size: 17, color: _wine),
        ],
      ),
      selected: unread,
      onTap: onTap,
    );
  }
}
