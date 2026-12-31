part of 'account.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final searches = s.list('queries').length;
    return ServicePage('Settings', [
      if (s.signed) ...[
        const _SettingsProfile(),
        serviceTitle('In-app notifications'),
        _SettingsGroup([
          _Preference(
            icon: CupertinoIcons.cube_box,
            label: 'Service updates',
            detail: 'Order and delivery updates',
            value: s.user['service'] ?? true,
            onChanged: (v) => s.update({'service': v}),
          ),
          _Preference(
            icon: CupertinoIcons.gift,
            label: 'Marketing offers',
            detail: 'Offers and coupon codes',
            value: s.user['marketing'] ?? false,
            onChanged: (v) => s.update({'marketing': v}),
          ),
        ]),
        const SizedBox(height: 8),
        Text(
          'These updates appear only in the Aurelle inbox.',
          style: orderDetail(13, muted),
        ),
      ],
      serviceTitle('App preferences'),
      _SettingsGroup([
        ListTile(
          leading: context.compact
              ? null
              : const _SettingsIcon(CupertinoIcons.search),
          title: const Text('Clear recent searches'),
          subtitle: Text(
            searches == 0
                ? 'No recent searches'
                : '$searches recent ${searches == 1 ? 'search' : 'searches'}',
          ),
          trailing: const Icon(CupertinoIcons.trash, color: _wine, size: 21),
          onTap: () {
            s.update({'queries': []});
            context.say('Search history cleared.');
          },
        ),
        _Preference(
          icon: CupertinoIcons.wifi_slash,
          label: 'Simulate offline',
          detail: 'Demo testing',
          value: s.offline,
          onChanged: (_) => s.toggleOffline(),
        ),
      ]),
      if (s.signed) ...[
        const SizedBox(height: 26),
        OutlinedButton.icon(
          onPressed: s.busy ? null : () => _signOut(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: _wine,
            side: const BorderSide(color: _wine, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: Text('Sign out', style: _serif(18)),
        ),
        const SizedBox(height: 6),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: muted),
          onPressed: () => context.push('/account/delete'),
          child: const Text(
            'Delete account',
            style: TextStyle(decoration: TextDecoration.underline),
          ),
        ),
      ],
    ]);
  }
}

class _SettingsProfile extends StatelessWidget {
  const _SettingsProfile();

  @override
  Widget build(BuildContext context) {
    final store = context.shop;
    final name = (store.user['name'] as String?)?.trim() ?? '';
    final phone = store.phone!;
    return Material(
      borderRadius: BorderRadius.circular(18),
      color: _wine,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/account-satin.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: InkWell(
          onTap: () => context.push('/account/edit'),
          child: CustomPaint(
            painter: const _GoldTrim(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (!context.compact) ...[
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xffffd794),
                      child: CircleAvatar(
                        radius: 32.5,
                        backgroundImage: profileImage(store.user['photo']),
                      ),
                    ),
                    gap,
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'My profile' : name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _serif(21, color: _ivory, weight: 600),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${Config.prefix} •••••• ${phone.substring(phone.length - 4)}',
                            style: orderDetail(
                              14,
                              _ivory,
                            ).copyWith(letterSpacing: .4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    backgroundColor: _ivory,
                    radius: 18,
                    child: Icon(
                      Icons.edit_outlined,
                      color: _wine,
                      size: 20,
                      semanticLabel: 'Edit profile',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> rows;
  const _SettingsGroup(this.rows);

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xfffffbf6),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _sand),
    ),
    child: ListTileTheme(
      data: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        horizontalTitleGap: 10,
        titleTextStyle: orderDetail(16, ink).copyWith(
          fontFamily: 'Inter',
          fontVariations: const [FontVariation('wght', 600)],
        ),
        subtitleTextStyle: orderDetail(13, muted).copyWith(fontFamily: 'Inter'),
      ),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: .7,
                indent: 14,
                endIndent: 14,
                color: _sand,
              ),
            row,
          ],
        ],
      ),
    ),
  );
}

class _SettingsIcon extends StatelessWidget {
  final IconData icon;
  const _SettingsIcon(this.icon);

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 19,
    backgroundColor: serviceBlush,
    child: Icon(icon, size: 21, color: _wine),
  );
}

class _Preference extends StatelessWidget {
  final IconData icon;
  final String label, detail;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _Preference({
    required this.icon,
    required this.label,
    required this.detail,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: context.compact ? null : _SettingsIcon(icon),
    title: Text(label),
    subtitle: Text(detail),
    activeTrackColor: _wine,
    activeThumbColor: _ivory,
    inactiveTrackColor: const Color(0xffe2d5cc),
    inactiveThumbColor: Colors.white,
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    value: value,
    onChanged: onChanged,
  );
}
