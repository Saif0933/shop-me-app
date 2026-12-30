part of 'cart.dart';

const _burgundy = Color(0xff7a0015);
const _amber = Color(0xff8c4f0a);
const _ivory = Color(0xfffff7ef);

class Addresses extends StatefulWidget {
  const Addresses({super.key});

  @override
  State<Addresses> createState() => _AddressesState();
}

class _AddressesState extends State<Addresses> {
  // Tapping a card previews it until the delivery button is pressed.
  String? choice;

  Future<void> edit([String? id]) async {
    final saved = await context.push<String>(
      id == null ? '/addresses/edit' : '/addresses/edit?id=$id',
    );
    if (mounted && saved != null) setState(() => choice = saved);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final addresses = s.rows('addresses');
    final selected =
        s.find('addresses', choice) ??
        s.selected ??
        s.find('addresses', s.user['default']) ??
        addresses.firstOrNull;
    final insets = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: _ivory,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                Widget gap(double size) => SizedBox(height: size * scale);
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.only(
                          top: (25 * scale - insets.top).clamp(0, 32),
                          bottom: 20 * scale,
                        ),
                        children: [
                          BrandHeader(
                            scale,
                            wordmark: _burgundy,
                            leading: IconButton(
                              tooltip: 'Back',
                              onPressed: context.back,
                              icon: Icon(
                                CupertinoIcons.chevron_back,
                                color: _burgundy,
                                size: 27 * scale,
                              ),
                            ),
                            trailing: Padding(
                              padding: EdgeInsets.only(right: 5 * scale),
                              child: Icon(
                                Icons.location_on_outlined,
                                color: _burgundy,
                                size: 34 * scale,
                              ),
                            ),
                          ),
                          gap(4.5),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18 * scale,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'My Addresses',
                                    style: orderHeading(
                                      34.5 * scale,
                                      color: _burgundy,
                                    ),
                                  ),
                                ),
                                gap(1),
                                Text(
                                  'Choose a delivery address',
                                  style: orderDetail(
                                    16.5 * scale,
                                    const Color(0xff695452),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          gap(23),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 13.5 * scale,
                            ),
                            child: OutlinedButton.icon(
                              onPressed: () => edit(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _burgundy,
                                minimumSize: Size(0, 51 * scale),
                                side: BorderSide(
                                  color: _burgundy,
                                  width: 1.3 * scale,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    11 * scale,
                                  ),
                                ),
                              ),
                              icon: Icon(Icons.add_rounded, size: 29 * scale),
                              label: Text(
                                'Add New Address',
                                textAlign: TextAlign.center,
                                style: orderHeading(
                                  19.5 * scale,
                                  color: _burgundy,
                                ),
                              ),
                            ),
                          ),
                          gap(22),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.5 * scale,
                            ),
                            child: Semantics(
                              header: true,
                              child: Text(
                                'SAVED ADDRESSES (${addresses.length})',
                                style: orderHeading(
                                  16 * scale,
                                  color: _amber,
                                ).copyWith(letterSpacing: 1.5 * scale),
                              ),
                            ),
                          ),
                          gap(18.5),
                          if (addresses.isEmpty)
                            Padding(
                              padding: pad,
                              child: Text(
                                'No saved addresses',
                                textAlign: TextAlign.center,
                                style: orderDetail(16 * scale),
                              ),
                            ),
                          for (final (index, address) in addresses.indexed) ...[
                            if (index > 0) gap(20),
                            _AddressCard(
                              key: ValueKey(address['id']),
                              address: address,
                              scale: scale,
                              selected: address['id'] == selected?['id'],
                              isDefault: address['id'] == s.user['default'],
                              onSelect: () =>
                                  setState(() => choice = address['id']),
                              onEdit: () => edit(address['id']),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (selected != null) ...[
                      Divider(
                        height: scale,
                        thickness: scale,
                        indent: 6 * scale,
                        endIndent: 6 * scale,
                        color: const Color(0xffe3bb96),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          13.5 * scale,
                          18 * scale,
                          13.5 * scale,
                          (24 * scale - insets.bottom).clamp(10, 32),
                        ),
                        child: FilledButton.icon(
                          onPressed: () {
                            s.update({'selected': selected['id']});
                            context.back();
                          },
                          style: FilledButton.styleFrom(
                            foregroundColor: _ivory,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.symmetric(
                              vertical: 8 * scale,
                              horizontal: 12 * scale,
                            ),
                            backgroundColor: _burgundy,
                            minimumSize: Size(double.infinity, 46.5 * scale),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12 * scale),
                            ),
                          ),
                          icon: Icon(
                            Icons.location_on_rounded,
                            size: 27 * scale,
                          ),
                          label: Text(
                            'Deliver to this address',
                            textAlign: TextAlign.center,
                            style: orderHeading(19.5 * scale, color: _ivory),
                          ),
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

class _AddressCard extends StatelessWidget {
  final Json address;
  final double scale;
  final bool selected, isDefault;
  final VoidCallback onSelect, onEdit;
  const _AddressCard({
    required this.address,
    required this.scale,
    required this.selected,
    required this.isDefault,
    required this.onSelect,
    required this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final phone = maskedAddressPhone(address);
    final street = [
      address['House and street'],
      address['Locality'],
      address['Landmark'],
    ].whereType<String>().where((v) => v.trim().isNotEmpty).toList();
    final city = address['City'];
    final region = "${address['State']} ${address['PIN']}";
    final lines = street.length == 1
        ? '${street.first}, $city\n$region'
        : '${street.join(', ')}\n$city, $region';
    final type = address['Type'];
    final icon = switch (type) {
      'Home' => CupertinoIcons.house_alt,
      'Work' => CupertinoIcons.briefcase,
      _ => CupertinoIcons.location,
    };
    Widget gap(double n) => SizedBox(height: n * scale);
    Widget action(String text, IconData icon, VoidCallback onTap) => Expanded(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 48 * scale),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: _burgundy,
                size: 23 * scale,
                shadows: const [Shadow(color: _burgundy)],
              ),
              SizedBox(width: 10 * scale),
              Flexible(
                child: Text(
                  text,
                  style: orderHeading(17 * scale, color: _burgundy),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.5 * scale),
      child: Material(
        color: selected ? const Color(0xffffeeea) : _ivory,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11 * scale),
          side: BorderSide(
            color: selected ? _burgundy : const Color(0xffe3b990),
            width: (selected ? 1.3 : 1) * scale,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Semantics(
              checked: selected,
              inMutuallyExclusiveGroup: true,
              child: InkWell(
                onTap: onSelect,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(19, 15, 19, 15) * scale,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 19.5 * scale,
                            backgroundColor: selected
                                ? const Color(0xfffadad5)
                                : const Color(0xfffae7d4),
                            child: Icon(
                              icon,
                              color: _burgundy,
                              size: 24 * scale,
                              shadows: const [Shadow(color: _burgundy)],
                            ),
                          ),
                          SizedBox(width: 11 * scale),
                          Expanded(
                            child: Wrap(
                              spacing: 9 * scale,
                              runSpacing: 3 * scale,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  type,
                                  style: orderHeading(
                                    21.5 * scale,
                                    color: _burgundy,
                                  ),
                                ),
                                if (isDefault)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12 * scale,
                                      vertical: 4 * scale,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xfff7ddbf),
                                      borderRadius: BorderRadius.circular(
                                        20 * scale,
                                      ),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: orderDetail(14.5 * scale, _amber)
                                          .copyWith(
                                            fontVariations: const [
                                              FontVariation('wght', 550),
                                            ],
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            width: 23 * scale,
                            height: 23 * scale,
                            padding: EdgeInsets.all(4 * scale),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 1.5 * scale,
                                color: selected
                                    ? _burgundy
                                    : const Color(0xffb4835b),
                              ),
                            ),
                            child: selected
                                ? const DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _burgundy,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                      gap(11),
                      Padding(
                        padding: EdgeInsets.only(left: 2 * scale),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              address['Recipient'],
                              style: orderHeading(19 * scale, color: ink),
                            ),
                            gap(4),
                            Text(
                              lines,
                              style: orderDetail(
                                15.5 * scale,
                              ).copyWith(height: 1.44),
                            ),
                            if (phone != null) ...[
                              gap(3),
                              Text(
                                phone,
                                style: orderDetail(15.5 * scale).copyWith(
                                  letterSpacing: .05 * scale,
                                  fontVariations: const [
                                    FontVariation('wght', 520),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(
              height: scale,
              thickness: .8 * scale,
              indent: 19 * scale,
              endIndent: 19 * scale,
              color: orderTan,
            ),
            Row(
              children: [
                action('Edit', Icons.edit_outlined, onEdit),
                SizedBox(
                  width: scale,
                  height: 26 * scale,
                  child: const ColoredBox(color: orderTan),
                ),
                action('Delete', CupertinoIcons.trash, () async {
                  if (await confirm(
                        context,
                        'Delete this address?',
                        'Delete',
                      ) &&
                      context.mounted) {
                    context.read.removeAddress(address['id']);
                  }
                }),
              ],
            ),
            gap(4),
          ],
        ),
      ),
    );
  }
}
