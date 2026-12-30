import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'brand_header.dart';
import 'order_ui.dart';
import 'ui.dart';

const serviceWine = Color(0xff790011);
const serviceBlush = Color(0xffffeae3);

class ServicePage extends StatelessWidget {
  final String heading;
  final Widget? trailing;
  final List<Widget> children;

  const ServicePage(this.heading, this.children, {this.trailing, super.key});

  @override
  Widget build(BuildContext context) {
    final scale = context.width.clamp(0, 540) / 426;
    return Scaffold(
      backgroundColor: orderCream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                top: (25 * scale - MediaQuery.paddingOf(context).top).clamp(
                  0,
                  32,
                ),
                bottom: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BrandHeader(
                    scale,
                    wordmark: serviceWine,
                    leading: IconButton(
                      tooltip: 'Back',
                      onPressed: context.back,
                      icon: const Icon(
                        CupertinoIcons.chevron_back,
                        color: serviceWine,
                      ),
                    ),
                    trailing: trailing ?? const SizedBox.shrink(),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            heading,
                            style: orderHeading(32 * scale, color: serviceWine),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...children,
                      ],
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

class ServiceBanner extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const ServiceBanner(this.icon, this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xffffdfa3);
    return Container(
      decoration: BoxDecoration(
        color: orderWine,
        image: const DecorationImage(
          image: AssetImage('assets/images/account-satin.jpg'),
          fit: BoxFit.cover,
          opacity: .82,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: gold),
              color: const Color(0x18ffffff),
            ),
            child: Icon(icon, color: gold, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: orderHeading(20, color: orderCream)),
                const SizedBox(height: 4),
                Text(subtitle, style: orderDetail(14, gold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget serviceTitle(String label) => Padding(
  padding: const EdgeInsets.only(top: 20, bottom: 10),
  child: Semantics(
    header: true,
    child: Text(label, style: orderHeading(20, color: serviceWine)),
  ),
);

Widget serviceCard(
  Widget child, {
  bool selected = false,
  VoidCallback? onTap,
}) => Material(
  color: selected ? serviceBlush : const Color(0xfffffaf5),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
    side: BorderSide(
      color: selected ? serviceWine : const Color(0xffe6c3a4),
      width: selected ? 1.3 : 1,
    ),
  ),
  clipBehavior: Clip.antiAlias,
  child: InkWell(
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.all(13), child: child),
  ),
);

Widget serviceOptions(
  Iterable<String> options,
  String? value,
  ValueChanged<String> onChange,
) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (final option in options)
      Semantics(
        selected: option == value,
        child: OutlinedButton(
          onPressed: () => onChange(option),
          style: OutlinedButton.styleFrom(
            backgroundColor: option == value ? serviceWine : null,
            foregroundColor: option == value ? orderCream : serviceWine,
            side: BorderSide(color: option == value ? serviceWine : orderTan),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            minimumSize: const Size(48, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: const StadiumBorder(),
          ),
          child: Text(
            option,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
  ],
);

Widget serviceSubmit(
  String label,
  VoidCallback? onPressed, {
  IconData icon = CupertinoIcons.arrow_right,
}) => FilledButton.icon(
  onPressed: onPressed,
  style: FilledButton.styleFrom(
    backgroundColor: serviceWine,
    foregroundColor: orderCream,
    disabledBackgroundColor: const Color(0xffeadad3),
    disabledForegroundColor: const Color(0xff735451),
    minimumSize: const Size(0, 52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
  ),
  iconAlignment: IconAlignment.end,
  icon: Icon(icon),
  label: Text(
    label,
    textAlign: TextAlign.center,
    style: orderHeading(
      19,
      color: onPressed == null ? const Color(0xff735451) : orderCream,
    ),
  ),
);

InputDecoration serviceInput(String hint, {IconData? icon}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: orderTan),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: orderDetail(14),
    filled: true,
    fillColor: const Color(0xfffffaf5),
    prefixIcon: icon == null ? null : Icon(icon, color: serviceWine),
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: serviceWine, width: 1.5),
    ),
    contentPadding: const EdgeInsets.all(14),
  );
}
