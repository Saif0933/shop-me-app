part of 'account.dart';

const _wine = Color(0xff74000c);
const _ivory = Color(0xfffff6ed);
const _sand = Color(0xffdeb596);

TextStyle _serif(double size, {Color color = _wine, double weight = 700}) =>
    title.copyWith(
      fontSize: size,
      height: 1.2,
      fontVariations: [FontVariation('wght', weight)],
      color: color,
    );

class Account extends StatelessWidget {
  const Account({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: _ivory,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                Widget gap(double n) => SizedBox(height: n * scale);
                Widget heading(String text, double size, double left) =>
                    Padding(
                      padding: EdgeInsets.only(left: left * scale),
                      child: Semantics(
                        header: true,
                        child: Text(
                          text,
                          style: _serif(
                            size * scale,
                          ).copyWith(letterSpacing: -.4 * scale),
                        ),
                      ),
                    );
                Widget row(Widget icon, String label, VoidCallback onTap) =>
                    _AccountRow(scale, icon, label, onTap);
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: (25 * scale - top).clamp(0, 32),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(scale, wordmark: _wine, bell: _wine),
                      heading('My Account', 33, 16),
                      gap(16),
                      _ProfileCard(scale),
                      gap(14),
                      _Shortcuts(scale),
                      gap(16),
                      heading('Shopping', 24.5, 13),
                      gap(7.5),
                      row(
                        CustomPaint(
                          size: Size(31, 27) * scale,
                          painter: const ShoppingIconPainter(returns: true),
                        ),
                        'Returns & Refunds',
                        () => _showActivity(context, reviews: false),
                      ),
                      row(
                        CustomPaint(
                          size: Size(31, 27) * scale,
                          painter: const ShoppingIconPainter(returns: false),
                        ),
                        'My Coupons',
                        () => context.push('/offers?bag=true'),
                      ),
                      row(
                        const Icon(CupertinoIcons.star),
                        'My Reviews',
                        () => _showActivity(context, reviews: true),
                      ),
                      gap(13),
                      heading('Help & Settings', 23.5, 13),
                      gap(5),
                      row(
                        const Icon(Icons.headset_mic_outlined),
                        'Help Centre',
                        () => context.push('/help'),
                      ),
                      row(
                        const Icon(CupertinoIcons.bell),
                        'Notifications',
                        () => context.pushNamed('notifications'),
                      ),
                      row(
                        const Icon(CupertinoIcons.gear_alt),
                        'Account Settings',
                        () => context.push('/settings'),
                      ),
                      row(
                        const Icon(CupertinoIcons.checkmark_shield),
                        'Privacy & Policies',
                        () => _showPolicies(context),
                      ),
                      if (s.signed) ...[
                        gap(11),
                        Center(
                          child: TextButton.icon(
                            onPressed: s.busy ? null : () => _signOut(context),
                            icon: Icon(
                              Icons.logout_rounded,
                              size: 27 * scale,
                              color: _wine,
                            ),
                            label: Text('Log Out', style: _serif(18.5 * scale)),
                          ),
                        ),
                      ],
                      gap(18),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final double scale;
  const _ProfileCard(this.scale);

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final name = (s.user['name'] as String?)?.trim() ?? '';
    final phone = s.phone;
    final radius = BorderRadius.circular(15 * scale);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 9 * scale),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: _wine,
          image: const DecorationImage(
            image: AssetImage('assets/images/account-satin.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: CustomPaint(
          painter: const _GoldTrim(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 21, 14, 18) * scale,
            child: Row(
              children: [
                Container(
                  width: 106.5 * scale,
                  height: 108.5 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xffe6c382),
                      width: 1.4 * scale,
                    ),
                    image: s.signed
                        ? DecorationImage(
                            image: profileImage(s.user['photo']),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: s.signed
                      ? null
                      : Icon(
                          CupertinoIcons.person,
                          size: 60 * scale,
                          color: _ivory,
                        ),
                ),
                SizedBox(width: 13.5 * scale),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.signed
                                  ? (name.isEmpty ? 'My profile' : name)
                                  : 'Welcome',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _serif(
                                25.5 * scale,
                                color: _ivory,
                                weight: 580,
                              ),
                            ),
                          ),
                          SizedBox(width: 6 * scale),
                          _EditButton(scale, signed: s.signed),
                        ],
                      ),
                      if (phone != null) ...[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${Config.prefix} ••••• ${phone.substring(phone.length - 4)}',
                            style: TextStyle(
                              color: _ivory,
                              fontSize: 16 * scale,
                              height: 1.2,
                              letterSpacing: .4 * scale,
                            ),
                          ),
                        ),
                        SizedBox(height: 29 * scale),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final double scale;
  final bool signed;
  const _EditButton(this.scale, {required this.signed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 79 * scale,
      height: 48 * scale,
      child: TextButton(
        onPressed: () => context.push(signed ? '/account/edit' : '/login'),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: _ivory,
        ),
        child: Container(
          width: 79 * scale,
          height: 32.5 * scale,
          padding: EdgeInsets.symmetric(horizontal: 9 * scale),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12 * scale),
            border: Border.all(color: _ivory, width: 1.2 * scale),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                if (signed) ...[
                  Icon(CupertinoIcons.pencil, size: 24 * scale),
                  SizedBox(width: 5 * scale),
                ],
                Text(
                  signed ? 'Edit' : 'Sign in',
                  style: _serif(16 * scale, color: _ivory, weight: 500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldTrim extends CustomPainter {
  const _GoldTrim();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 408, size.height / 147.5);
    canvas.drawPath(
      Path()
        ..moveTo(233, 147)
        ..cubicTo(304, 115, 364, 120, 407.5, 76),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xffeac573),
    );
  }

  @override
  bool shouldRepaint(_GoldTrim oldDelegate) => false;
}

class _Shortcuts extends StatelessWidget {
  final double scale;
  const _Shortcuts(this.scale);

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String label, VoidCallback onTap) => Expanded(
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: _sand, width: 1.15 * scale),
          borderRadius: BorderRadius.circular(13 * scale),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 82 * scale,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: _wine,
                  size: 35 * scale,
                  shadows: const [Shadow(color: _wine)],
                ),
                SizedBox(height: 4 * scale),
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5 * scale),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: _serif(
                          17 * scale,
                        ).copyWith(letterSpacing: -.4 * scale),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 9.5 * scale),
      child: Row(
        spacing: 8 * scale,
        children: [
          tile(CupertinoIcons.cube, 'My Orders', () => context.push('/orders')),
          tile(CupertinoIcons.heart, 'Wishlist', () => context.go('/wishlist')),
          tile(
            Icons.location_on_outlined,
            'Addresses',
            () => context.push('/addresses'),
          ),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final double scale;
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  const _AccountRow(this.scale, this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15 * scale),
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: (41.5 * scale).clamp(40, 54)),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _sand, width: .6)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 47 * scale,
                child: IconTheme(
                  data: IconThemeData(
                    color: _wine,
                    size: 28 * scale,
                    shadows: const [Shadow(color: _wine)],
                  ),
                  child: Center(child: icon),
                ),
              ),
              SizedBox(width: 13 * scale),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: const Color(0xff362421),
                    fontSize: 16.5 * scale,
                    fontVariations: const [FontVariation('wght', 470)],
                    letterSpacing: -.55 * scale,
                    height: 1.3,
                  ),
                ),
              ),
              SizedBox(
                width: 30 * scale,
                child: Icon(
                  CupertinoIcons.arrow_right,
                  size: 20.5 * scale,
                  shadows: const [Shadow(color: _wine)],
                  color: _wine,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
