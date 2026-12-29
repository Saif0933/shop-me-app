import 'dart:async';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'login.dart';
import 'package:flutter/services.dart';
import '../shared/ui.dart';

export 'login.dart';

class Verify extends StatefulWidget {
  final bool deletion;
  const Verify({this.deletion = false, super.key});
  @override
  State<Verify> createState() => _VerifyState();
}

class _VerifyState extends State<Verify> {
  final input = TextEditingController();
  late final Timer timer;
  String? issue;
  bool done = false;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!done) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop, c = s.challenge;
    if (c == null) return done ? const SizedBox.shrink() : const Missing();
    final remaining = c.cooldown(s.now);
    final purpose = widget.deletion ? 'delete' : 'login';
    if (c.purpose != purpose) return const Missing();
    void edit() {
      s.invalidate();
      context.back();
    }

    Future<void> submit() async {
      if (done) return;
      if (input.text.length != 6) {
        setState(() => issue = 'Enter all six digits.');
        return;
      }
      setState(() => issue = s.verify(c.id, input.text, purpose));
      if (issue != null) return;
      done = true;
      if (widget.deletion) {
        if (await confirm(
              context,
              'Permanently delete this demo account?',
              'Delete account',
            ) &&
            context.mounted) {
          if (s.delete()) {
            context.go('/login');
            context.say('Deletion request completed. Local account removed.');
            return;
          }
          context.say('Verification expired or payment pending. Please retry.');
        }
        if (context.mounted) context.back();
        return;
      }
      FocusScope.of(context).unfocus();
      context.go('/home');
    }

    void resend() {
      setState(() {
        issue = s.send(c.phone, purpose);
        if (issue == null) input.clear();
      });
    }

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !done && s.challenge?.id == c.id) s.invalidate();
      },
      child: widget.deletion
          ? Frame(
              'Verification',
              page([
                const Text('Enter your code', style: title),
                Text('For +91 ${s.masked}'),
                const Text('Demo OTP · 123456', style: strong),
                space,
                digits(1, submit),
                if (issue != null) note(issue!),
                gap,
                primary('Verify', input.text.length == 6 ? submit : null),
                link(
                  remaining == 0 ? 'Resend OTP' : 'Resend in ${remaining}s',
                  remaining == 0 ? resend : null,
                ),
              ]),
              onBack: edit,
            )
          : AuthLayout(
              onBack: edit,
              form: (scale, spacing) {
                final body = TextStyle(
                  fontFamily: 'Inter',
                  color: authInk,
                  fontSize: 17 * scale,
                  height: 1.35,
                  letterSpacing: -.45 * scale,
                );
                final bold = body.copyWith(
                  fontVariations: const [FontVariation('wght', 700)],
                );
                final action = body.copyWith(
                  color: authWine,
                  decoration: TextDecoration.underline,
                  decorationColor: authWine,
                  fontVariations: const [FontVariation('wght', 580)],
                );
                final heading = title.copyWith(
                  color: authWine,
                  fontSize: 33.5 * scale,
                  height: 1.2,
                  letterSpacing: -.8 * scale,
                  fontVariations: const [FontVariation('wght', 700)],
                );
                Widget gap(double height) =>
                    SizedBox(height: height * scale * spacing);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 38 * scale,
                        backgroundColor: const Color(0xfff8dcd5),
                        child: CustomPaint(
                          size: Size.square(46 * scale),
                          painter: const _Shield(),
                        ),
                      ),
                    ),
                    gap(2),
                    Text(
                      'Verify your number',
                      style: heading,
                      textAlign: TextAlign.center,
                    ),
                    gap(13),
                    Text(
                      'Enter the 6-digit code sent by SMS to',
                      style: body.copyWith(letterSpacing: -.2 * scale),
                      textAlign: TextAlign.center,
                    ),
                    gap(9),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 19 * scale,
                      children: [
                        Text(
                          '${Config.prefix} •••••• ${c.phone.substring(c.phone.length - 4)}',
                          style: bold.copyWith(
                            fontSize: 19.5 * scale,
                            letterSpacing: 0,
                          ),
                        ),
                        InkWell(
                          onTap: edit,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 21 * scale,
                                color: authWine,
                              ),
                              SizedBox(width: 5 * scale),
                              Text('Edit', style: action),
                            ],
                          ),
                        ),
                      ],
                    ),
                    gap(32),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                      child: digits(scale, submit),
                    ),
                    if (issue != null) note(issue!),
                    gap(31),
                    if (remaining == 0)
                      Center(
                        child: TextButton(
                          onPressed: resend,
                          child: Text('Resend code', style: action),
                        ),
                      )
                    else
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.stopwatch,
                            size: 23 * scale,
                            color: authWine,
                          ),
                          SizedBox(width: 9 * scale),
                          Text('Resend code in ', style: body),
                          Text(
                            '00:${remaining.toString().padLeft(2, '0')}',
                            style: bold.copyWith(color: authWine),
                          ),
                        ],
                      ),
                    gap(31),
                    FilledButton(
                      onPressed: submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: authWine,
                        foregroundColor: authCream,
                        minimumSize: Size(48, 51 * scale),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14 * scale),
                        ),
                        textStyle: heading.copyWith(
                          fontSize: 21 * scale,
                          letterSpacing: -.3 * scale,
                          fontVariations: const [FontVariation('wght', 600)],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text(
                              'Verify & Continue',
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(width: 10 * scale),
                          Icon(CupertinoIcons.arrow_right, size: 24 * scale),
                        ],
                      ),
                    ),
                    gap(18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5 * scale,
                      children: [
                        Text(
                          'Didn’t get the code?',
                          style: body.copyWith(fontSize: 15.5 * scale),
                        ),
                        InkWell(
                          onTap: help,
                          child: Text(
                            'Get help',
                            style: action.copyWith(fontSize: 16 * scale),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }

  void help() {
    FocusScope.of(context).unfocus();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verification help'),
        content: const Text(
          'Demo OTP · 123456\n\nThis demo does not send SMS. Use Edit to change the number or request a new code when the timer ends.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget digits(double scale, VoidCallback submit) => Stack(
    children: [
      ExcludeSemantics(
        child: Row(
          children: [
            for (int i = 0; i < 6; i++) ...[
              if (i > 0) SizedBox(width: 10 * scale),
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  height: 55 * scale,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11 * scale),
                    border: Border.all(
                      color: i == input.text.length ? authWine : authSand,
                      width: i == input.text.length ? 2.2 : 1.3,
                    ),
                  ),
                  child: i < input.text.length
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            input.text[i],
                            style: TextStyle(
                              color: authInk,
                              fontSize: 28 * scale,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : i == input.text.length
                      ? Container(
                          width: 2.4 * scale,
                          height: 29 * scale,
                          color: authWine,
                        )
                      : null,
                ),
              ),
            ],
          ],
        ),
      ),
      Positioned.fill(
        child: TextField(
          key: const Key('otp'),
          controller: input,
          autofocus: true,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: const TextStyle(color: Colors.transparent),
          showCursor: false,
          scrollPadding: const EdgeInsets.only(bottom: 155),
          onTap: () => input.selection = TextSelection.collapsed(
            offset: input.text.length,
          ),
          decoration: const InputDecoration(
            isCollapsed: true,
            filled: false,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintText: 'Six-digit code',
            hintStyle: TextStyle(color: Colors.transparent),
          ),
          onChanged: (_) => setState(() => issue = null),
          onSubmitted: (_) => submit(),
        ),
      ),
    ],
  );
}

class _Shield extends CustomPainter {
  const _Shield();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 46);
    final pen = Paint()
      ..color = authWine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(23, 3)
        ..quadraticBezierTo(14, 8, 5.5, 9.5)
        ..lineTo(5.5, 21)
        ..quadraticBezierTo(6, 38, 23, 43.5)
        ..quadraticBezierTo(40, 38, 40.5, 21)
        ..lineTo(40.5, 9.5)
        ..quadraticBezierTo(32, 8, 23, 3)
        ..close(),
      pen,
    );
    canvas.drawPath(
      Path()
        ..moveTo(15.5, 23)
        ..lineTo(21, 28.5)
        ..lineTo(31, 18.5),
      pen,
    );
  }

  @override
  bool shouldRepaint(_Shield oldDelegate) => false;
}

class ProfileForm extends StatefulWidget {
  final bool welcome;
  const ProfileForm({this.welcome = false, super.key});
  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final form = GlobalKey<FormState>();
  String? name, email;
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    void finish(bool save) {
      if (save && !form.currentState!.validate()) return;
      s.update({
        if (save && name != null) 'name': name,
        if (save && email != null) 'email': email,
      });
      if (widget.welcome) {
        context.go('/home');
      } else {
        context.back();
      }
    }

    return Frame(
      widget.welcome ? 'Welcome' : 'Edit profile',
      Form(
        key: form,
        child: page([
          Text('Verified mobile · ${s.masked}'),
          space,
          entry(
            'Name',
            (v) => name = v.trim(),
            required: !widget.welcome,
            initial: s.user['name'],
          ),
          entry(
            'Email (optional)',
            (v) => email = v.trim(),
            initial: s.user['email'],
            keyboard: TextInputType.emailAddress,
            required: false,
            validate: (v) => validEmail(v) ? null : 'Check your email address',
          ),
          primary('Save', () => finish(true)),
          if (widget.welcome) link('Skip', () => finish(false)),
        ]),
      ),
      onBack: widget.welcome ? () => finish(false) : null,
    );
  }
}

class DeleteAccount extends StatelessWidget {
  const DeleteAccount({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return Frame(
      'Delete account',
      page([
        const Text(
          'This removes your local demo profile, orders, addresses and saved items permanently. No demo account data is retained by the app after deletion. Verify with a fresh code to continue.',
        ),
        space,
        if (s.pending != null)
          note('Check your pending payment before deleting.'),
        primary(
          'Request deletion OTP',
          s.pending != null
              ? null
              : () {
                  s.invalidate();
                  final issue = s.send(s.phone!, 'delete');
                  if (issue != null) {
                    context.say(issue);
                  } else {
                    context.push('/verify?delete=true');
                  }
                },
        ),
      ]),
    );
  }
}
