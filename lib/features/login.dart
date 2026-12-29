import 'dart:math' as math;
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import '../shared/ui.dart';

const authWine = Color(0xff760013);
const authCream = Color(0xfffff5eb);
const authInk = Color(0xff272120);
const authSand = Color(0xffcba889);

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String value = '';
  String? error;
  bool opening = false;
  bool editing = false;

  Future<void> send() async {
    if (opening) return;
    final s = context.read;
    final problem = s.send(value, 'login');
    setState(() => error = problem);
    if (problem != null) return;
    FocusScope.of(context).unfocus();
    opening = true;
    try {
      await context.push('/verify');
    } finally {
      opening = false;
      if (!s.signed) s.invalidate();
    }
  }

  void browse() {
    if (opening) return;
    FocusScope.of(context).unfocus();
    context.read.browsingAsGuest = true;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) => AuthLayout(form: form);

  Widget form(double scale, double gapScale) {
    final body = TextStyle(
      fontFamily: 'Inter',
      color: authInk,
      fontSize: 15.4 * scale,
      height: 1.31,
      letterSpacing: -.45 * scale,
      fontVariations: const [FontVariation('wght', 470)],
    );
    final small = body.copyWith(fontSize: 14 * scale, height: 1.43);
    final serif = title.copyWith(
      color: authWine,
      fontSize: 32.8 * scale,
      height: 1.14,
      letterSpacing: -.6 * scale,
      fontVariations: const [FontVariation('wght', 700)],
    );
    final button = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, 50 * scale)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(13 * scale)),
      ),
      textStyle: WidgetStatePropertyAll(
        serif.copyWith(
          fontSize: 21 * scale,
          fontVariations: const [FontVariation('wght', 650)],
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    Widget space(double size) => SizedBox(height: size * scale * gapScale);
    Widget label(String text, TextStyle style) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 5 * scale),
      child: Text(text, style: style),
    );
    return DefaultTextStyle(
      style: body,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('Welcome to ${Config.brand}', serif),
          space(5),
          label('Sign in or create an account with your mobile number.', body),
          space(22),
          label(
            'Mobile number',
            body.copyWith(fontVariations: const [FontVariation('wght', 650)]),
          ),
          space(13),
          phoneField(scale, body),
          space(18),
          FilledButton(
            style: button.copyWith(
              backgroundColor: const WidgetStatePropertyAll(authWine),
              foregroundColor: const WidgetStatePropertyAll(authCream),
            ),
            onPressed: send,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 16 * scale),
                Flexible(child: Text('Send OTP', textAlign: TextAlign.center)),
                SizedBox(width: 12 * scale),
                Icon(CupertinoIcons.arrow_right, size: 25 * scale),
              ],
            ),
          ),
          space(13),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 23 * scale,
                color: authWine,
              ),
              SizedBox(width: 8 * scale),
              Flexible(
                child: Text(
                  Config.demo && (editing || value.isNotEmpty)
                      ? 'Demo only · Use a fictional number. No SMS will be sent.'
                      : 'We’ll send a one-time code by SMS',
                  style: small,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          space(20),
          Row(
            children: [
              const Expanded(child: Divider(color: authSand, thickness: 1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14 * scale),
                child: Text('or', style: body.copyWith(fontSize: 17 * scale)),
              ),
              const Expanded(child: Divider(color: authSand, thickness: 1)),
            ],
          ),
          space(18),
          OutlinedButton(
            style: button.copyWith(
              foregroundColor: const WidgetStatePropertyAll(authWine),
              side: const WidgetStatePropertyAll(
                BorderSide(color: authWine, width: 1.4),
              ),
            ),
            onPressed: browse,
            child: const Text('Continue as guest', textAlign: TextAlign.center),
          ),
          space(14),
          Text(
            'By continuing, you agree to our',
            textAlign: TextAlign.center,
            style: small,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4 * scale,
            children: [
              policy('Terms of Use', 'terms', small),
              Text('and', style: small),
              policy('Privacy Policy', 'privacy', small),
            ],
          ),
        ],
      ),
    );
  }

  Widget policy(String text, String slug, TextStyle style) => InkWell(
    onTap: () => context.push('/policies/$slug'),
    child: Text(
      text,
      style: style.copyWith(
        color: authWine,
        decoration: TextDecoration.underline,
        decorationColor: authWine,
        fontVariations: const [FontVariation('wght', 680)],
      ),
    ),
  );

  Widget phoneField(double scale, TextStyle body) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12 * scale),
      borderSide: const BorderSide(color: authSand, width: 1.4),
    );
    final input = body.copyWith(fontSize: 17 * scale, height: 1.3);
    return Focus(
      onFocusChange: (focused) => setState(() => editing = focused),
      child: Semantics(
        label: 'Mobile number',
        child: TextField(
          key: const Key('phone'),
          keyboardType: TextInputType.phone,
          scrollPadding: const EdgeInsets.only(bottom: 100),
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          style: input,
          cursorColor: authWine,
          decoration: InputDecoration(
            filled: false,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              vertical: 15 * scale,
              horizontal: 12 * scale,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: authWine, width: 1.5),
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 20 * scale, right: 15 * scale),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (context.scale < 1.4) ...[
                    CustomPaint(
                      size: Size(30 * scale, 20 * scale),
                      painter: const _IndiaFlag(),
                    ),
                    SizedBox(width: 8 * scale),
                  ],
                  Text(
                    Config.prefix,
                    style: input.copyWith(
                      fontSize: 18 * scale,
                      fontVariations: const [FontVariation('wght', 680)],
                    ),
                  ),
                  SizedBox(width: 22 * scale),
                  Container(color: authSand, width: 1.2, height: 32 * scale),
                ],
              ),
            ),
            hintText: 'Enter mobile number',
            hintStyle: input.copyWith(color: const Color(0xff776e68)),
            hintMaxLines: 1,
            errorText: error,
          ),
          onChanged: (v) {
            value = v;
            if (error != null) setState(() => error = null);
          },
          onSubmitted: (_) => send(),
        ),
      ),
    );
  }
}

class _IndiaFlag extends CustomPainter {
  const _IndiaFlag();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.clipRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(2)));
    final paint = Paint()..color = Colors.white;
    canvas.drawRect(bounds, paint);
    final stripe = Rect.fromLTWH(0, 0, size.width, size.height / 3);
    canvas.drawRect(stripe, paint..color = const Color(0xffff9418));
    canvas.drawRect(
      stripe.shift(Offset(0, stripe.height * 2)),
      paint..color = const Color(0xff32892b),
    );
    canvas.translate(bounds.center.dx, bounds.center.dy);
    final radius = size.height * .13;
    paint
      ..color = const Color(0xff172d84)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6;
    canvas.drawCircle(Offset.zero, radius, paint);
    paint.strokeWidth = .22;
    for (var i = 0; i < 12; i++) {
      canvas.drawLine(Offset(-radius, 0), Offset(radius, 0), paint);
      canvas.rotate(math.pi / 12);
    }
  }

  @override
  bool shouldRepaint(_IndiaFlag oldDelegate) => false;
}

class AuthLayout extends StatelessWidget {
  final Widget Function(double scale, double gapScale) form;
  final VoidCallback? onBack;
  const AuthLayout({super.key, required this.form, this.onBack});

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: authCream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xff290005),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final width = bounds.maxWidth;
                // The reference uses a 426 x 923 logical portrait canvas.
                final scale = (width / 426).clamp(.82, 1.1);
                final inset = math.max(5.0 * scale, safe.top - width * .04);
                final heroHeight = width + (onBack == null ? 8 : -9) * scale;
                final bottom = math.max(18 * scale, safe.bottom);
                // Tighten the gaps on shorter screens before requiring a scroll.
                final available =
                    MediaQuery.sizeOf(context).height - heroHeight - bottom;
                final gapScale = ((available / scale - 340) / 130).clamp(
                  .75,
                  1.0,
                );
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: inset),
                        child: Image.asset(
                          'assets/images/login.png',
                          width: width,
                          height: heroHeight + 13 * scale - inset,
                          fit: BoxFit.fill,
                          semanticLabel: Config.brand,
                        ),
                      ),
                      if (onBack != null)
                        Positioned(
                          top: math.max(safe.top, 30 * scale),
                          left: 2,
                          child: IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            icon: Icon(
                              CupertinoIcons.chevron_left,
                              size: 21 * scale,
                              color: authCream,
                            ),
                            onPressed: onBack,
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.only(top: heroHeight),
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: math.max(
                              0,
                              bounds.maxHeight - heroHeight,
                            ),
                          ),
                          decoration: BoxDecoration(
                            color: authCream,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(25 * scale),
                            ),
                          ),
                          padding: EdgeInsets.fromLTRB(
                            (onBack == null ? 22 : 20) * scale,
                            (onBack == null ? 26 : 19) * scale,
                            (onBack == null ? 22 : 20) * scale,
                            bottom,
                          ),
                          child: form(scale, gapScale),
                        ),
                      ),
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
