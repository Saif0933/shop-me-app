import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/store.dart';
import '../core/catalog.dart';
export 'package:flutter/material.dart';
export 'package:go_router/go_router.dart';
export '../core/store.dart';
export '../core/catalog.dart';
export '../app/config.dart';

const canvas = Color(0xfffaf7f2),
    ink = Color(0xff241b17),
    espresso = Color(0xff42291f),
    muted = Color(0xff655950),
    brass = Color(0xffac8046),
    red = Color(0xffa12c31),
    green = Color(0xff216345),
    line = Color(0xffe4dcd3);
const radius = BorderRadius.all(Radius.circular(12)), pad = EdgeInsets.all(16);
const title = TextStyle(
  fontFamily: 'Lora',
  fontWeight: FontWeight.w600,
  fontVariations: [FontVariation('wght', 600)],
  fontSize: 24,
  height: 32 / 24,
  color: ink,
);
const head = TextStyle(
  fontFamily: 'Inter',
  fontSize: 20,
  height: 1.4,
  fontWeight: FontWeight.w600,
  color: ink,
);
const strong = TextStyle(fontWeight: FontWeight.w600, color: ink);
const caption = TextStyle(fontSize: 13, height: 18 / 13, color: muted);
const gap = SizedBox(height: 12, width: 12), space = SizedBox(height: 24);
ThemeData theme() {
  const shape = RoundedRectangleBorder(borderRadius: radius);
  const border = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: line),
  );
  final style = ButtonStyle(
    shape: WidgetStatePropertyAll(shape),
    minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
    ),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: espresso).copyWith(
      primary: espresso,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: line,
      secondaryContainer: const Color(0xffefe4d5),
      error: red,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: ink),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: canvas,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: head,
      centerTitle: false,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      errorMaxLines: 4,
    ),
    filledButtonTheme: FilledButtonThemeData(style: style),
    outlinedButtonTheme: OutlinedButtonThemeData(style: style),
    dividerTheme: const DividerThemeData(color: line),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: espresso,
      actionTextColor: Colors.white,
    ),
  );
}

class Scope extends InheritedNotifier<Store> {
  const Scope(Store store, {required super.child, super.key})
    : super(notifier: store);
}

extension Shop on BuildContext {
  Store get shop => dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;
  Store get read => getInheritedWidgetOfExactType<Scope>()!.notifier!;
  void back() {
    if (canPop()) {
      pop();
    } else {
      go('/home');
    }
  }

  void say(String message, {VoidCallback? undo}) {
    ScaffoldMessenger.of(this)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: undo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
  }

  double get scale => MediaQuery.textScalerOf(this).scale(16) / 16;
  double get width => MediaQuery.sizeOf(this).width;
  bool get compact => width / scale < 340;
}

class Frame extends StatelessWidget {
  final String label;
  final Widget child;
  final List<Widget> actions;
  final Widget? bottom;
  final bool root;
  final VoidCallback? onBack;
  const Frame(
    this.label,
    this.child, {
    this.actions = const [],
    this.bottom,
    this.root = false,
    this.onBack,
    super.key,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: root ? null : BackButton(onPressed: onBack ?? context.back),
      title: Text(label),
      actions: actions,
    ),
    body: SafeArea(top: false, child: child),
    bottomNavigationBar: bottom == null
        ? null
        : SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: bottom!,
            ),
          ),
  );
}

Widget page(List<Widget> children, {Key? key}) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: ListView(
      key: key,
      padding: pad,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: children,
    ),
  ),
);
Widget panel(List<Widget> children) => Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: Material(
    color: Colors.white,
    borderRadius: radius,
    child: Padding(
      padding: pad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  ),
);
Widget primary(String text, VoidCallback? tap) => FilledButton(
  onPressed: tap,
  child: Text(text, textAlign: TextAlign.center),
);
Widget secondary(String text, VoidCallback? tap) => OutlinedButton(
  onPressed: tap,
  child: Text(text, textAlign: TextAlign.center),
);
Widget link(String text, VoidCallback? tap) =>
    TextButton(onPressed: tap, child: Text(text));
Widget action(String label, IconData icon, VoidCallback? tap) =>
    IconButton(tooltip: label, onPressed: tap, icon: Icon(icon));
Widget note(String message, {bool good = false}) => Semantics(
  liveRegion: true,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(message, style: TextStyle(color: good ? green : red)),
  ),
);
Widget pair(String label, String value, {bool bold = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 8,
    children: [
      Text(label, style: bold ? strong : null),
      Text(value, style: bold ? strong : null),
    ],
  ),
);
Widget nav(BuildContext context, String label, String path, [IconData? icon]) =>
    ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon == null ? null : Icon(icon),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(path),
    );
Widget empty(
  BuildContext context,
  String label, {
  String path = '/home',
  String button = 'Go home',
}) => page([
  space,
  const Icon(Icons.shopping_bag_outlined, size: 48, color: brass),
  gap,
  Text(label, textAlign: TextAlign.center, style: title),
  space,
  primary(button, () => context.go(path)),
]);

class Missing extends StatelessWidget {
  const Missing({super.key});
  @override
  Widget build(BuildContext context) =>
      Frame('Unavailable', empty(context, 'This page is unavailable'));
}

Future<bool> confirm(BuildContext context, String text, String yes) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(text),
        actions: [
          link('Back', () => c.pop(false)),
          link(yes, () => c.pop(true)),
        ],
      ),
    ) ??
    false;
Future<T?> sheet<T>(
  BuildContext context,
  String label,
  List<Widget> Function(BuildContext, StateSetter) content,
) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (c) => StatefulBuilder(
    builder: (c, set) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: pad,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: title)),
              CloseButton(onPressed: () => c.pop()),
            ],
          ),
          gap,
          ...content(c, set),
          space,
        ],
      ),
    ),
  ),
);
Widget choices(
  Iterable<String> values,
  String? selected,
  ValueChanged<String> onSelect, {
  Set<String> disabled = const {},
  Set<String> sold = const {},
}) => Wrap(
  spacing: 8,
  children: [
    for (final v in values)
      ChoiceChip(
        label: Text(sold.contains(v) ? '$v · Sold out' : v),
        selected: selected == v,
        onSelected: disabled.contains(v) || sold.contains(v)
            ? null
            : (_) => onSelect(v),
      ),
  ],
);
Widget entry(
  String label,
  ValueChanged<String> change, {
  String? initial,
  TextInputType? keyboard,
  String? Function(String)? validate,
  bool required = true,
  int lines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 16),
  child: TextFormField(
    initialValue: initial,
    keyboardType: keyboard,
    maxLines: lines,
    decoration: InputDecoration(labelText: label),
    onChanged: change,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: (v) => required && (v ?? '').trim().isEmpty
        ? 'Enter $label'
        : validate?.call((v ?? '').trim()),
  ),
);
Widget billView(Json bill) => Semantics(
  liveRegion: true,
  child: panel([
    for (final e in bill.entries)
      if (e.value != 0 || e.key == 'Total')
        pair(e.key, money(e.value), bold: e.key == 'Total'),
    const Text('GST included in item prices', style: caption),
  ]),
);
String addressText(Json a) => [
  a['Recipient'],
  a['House and street'],
  a['Locality'],
  a['Landmark'],
  a['City'],
  a['State'],
  a['PIN'],
  a['Mobile'],
].where((v) => v != null && v != '').join(', ');

// The arrivals sheet has five category photos above two product photos.
class ArrivalPhoto extends StatelessWidget {
  final int cell;
  final bool close;
  const ArrivalPhoto(this.cell, {this.close = false, super.key});

  @override
  Widget build(BuildContext context) {
    final category = cell < 5;
    final columns = category ? 5 : 2;
    final column = category ? cell : cell - 5;
    final height = category ? 334 / 971 : 637 / 971;
    return ClipRect(
      child: Transform.scale(
        scale: close ? 1.8 : 1.012,
        child: FractionallySizedBox(
          widthFactor: columns.toDouble(),
          heightFactor: 1 / height,
          alignment: Alignment(
            2 * column / (columns - 1) - 1,
            category ? -1 : 1,
          ),
          child: Image.asset(
            'assets/images/arrivals.png',
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

class Photo extends StatelessWidget {
  final int index;
  final String label;
  final double? size;
  final bool close;
  const Photo(
    this.index,
    this.label, {
    this.size,
    this.close = false,
    super.key,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: close ? '$label, detail' : label,
    child: SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: radius,
        child: LayoutBuilder(
          builder: (c, b) {
            if (index == 25 || index == 26) {
              return Center(
                child: AspectRatio(
                  aspectRatio: 1.28,
                  child: ArrivalPhoto(index - 20, close: close),
                ),
              );
            }
            final side = b.biggest.shortestSide;
            final dimension = side * (close ? 2.1 : 1.022) * 5;
            final height = dimension * (b.maxHeight / side);
            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                const ColoredBox(color: Color(0xffe8d9c8)),
                Positioned(
                  left: b.maxWidth / 2 - (index % 5 + .5) * dimension / 5,
                  top: b.maxHeight / 2 - (index ~/ 5 + .5) * height / 5,
                  width: dimension,
                  height: height,
                  child: Image.asset(
                    'assets/images/catalog.png',
                    excludeFromSemantics: true,
                    fit: BoxFit.fill,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

void toggleSaved(BuildContext c, Product p) {
  final s = c.read;
  final removing = s.list('saved').contains(p.id);
  s.save(p.id);
  if (removing) {
    c.say(
      'Removed from wishlist',
      undo: () {
        if (!s.list('saved').contains(p.id)) s.save(p.id);
      },
    );
  }
}

Widget heart(BuildContext context, Product p) {
  final saved = context.shop.list('saved').contains(p.id);
  return action(
    saved ? 'Remove from wishlist' : 'Save to wishlist',
    saved ? Icons.favorite : Icons.favorite_border,
    () => toggleSaved(context, p),
  );
}

class Tile extends StatelessWidget {
  final Product product;
  final Widget? footer;
  const Tile(this.product, {this.footer, super.key});
  @override
  Widget build(BuildContext context) {
    final p = product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: radius,
          onTap: () => context.push('/product/${p.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: .8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: radius,
                      child: LayoutBuilder(
                        builder: (c, b) => Stack(
                          fit: StackFit.expand,
                          children: [
                            Photo(p.image, p.name),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: DecoratedBox(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xeaffffff),
                                ),
                                child: heart(c, p),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (p.variants.every((v) => v.stock == 0))
                      const Align(
                        alignment: Alignment.bottomLeft,
                        child: Chip(label: Text('Sold out')),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(p.name, style: strong),
              Text(p.finishes.join(' / '), style: caption),
              Text(money(p.price), style: strong),
            ],
          ),
        ),
        ?footer,
      ],
    );
  }
}

int gridColumns(BuildContext c) {
  final columns = c.width >= 900
      ? 4
      : c.width >= 600
      ? 3
      : 2;
  return c.scale > 1.35 ? columns - 1 : columns;
}

class ProductsGrid extends StatelessWidget {
  final List<Product> products;
  final Widget? Function(Product)? footer;
  const ProductsGrid(this.products, {this.footer, super.key});
  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final cols = gridColumns(c);
      final w = (b.maxWidth - 12 * (cols - 1)) / cols;
      return Wrap(
        spacing: 12,
        runSpacing: 20,
        children: [
          for (final p in products)
            SizedBox(
              width: w,
              child: Tile(p, footer: footer?.call(p)),
            ),
        ],
      );
    },
  );
}
