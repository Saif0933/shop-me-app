import 'dart:async';
import 'package:flutter/services.dart';
import '../shared/ui.dart';

class Login extends StatefulWidget {
  final String next;
  const Login(this.next, {super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String value = '';
  String? error;
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !s.signed) {
          s.invalidate();
          s.setIntent(null);
        }
      },
      child: Frame(
        'Sign in',
        page([
          const Text('Welcome to ${Config.brand}', style: title),
          gap,
          Text(
            widget.next.startsWith('/checkout')
                ? 'Sign in to save your address and track your order.'
                : 'Sign in to access your orders and saved items.',
          ),
          space,
          TextField(
            key: const Key('phone'),
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            decoration: InputDecoration(
              prefixText: '${Config.prefix}  ',
              labelText: 'Mobile number',
              errorText: error,
            ),
            onChanged: (v) => value = v,
          ),
          gap,
          const Text(
            'Demo only · Use a fictional number. No SMS will be sent.',
            style: caption,
          ),
          Wrap(
            children: [
              link('Terms', () => context.push('/policies/terms')),
              link('Privacy', () => context.push('/policies/privacy')),
            ],
          ),
          gap,
          primary('Send OTP', () {
            setState(() => error = s.send(value, 'login'));
            if (error == null) {
              s.setIntent(widget.next);
              context.push('/verify');
            }
          }),
          link('Continue browsing', () {
            s.setIntent(null);
            context.back();
          }),
        ]),
      ),
    );
  }
}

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
      if (!widget.deletion) s.setIntent(null);
      context.back();
    }

    Future<void> submit() async {
      if (done) return;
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
            context.go('/home');
            context.say('Deletion request completed. Local account removed.');
            return;
          }
          context.say('Verification expired or payment pending. Please retry.');
        }
        if (context.mounted) context.back();
        return;
      }
      final next = s.resume ?? '/account';
      if (s.newUser) {
        context.go('/welcome');
      } else {
        s.setIntent(null);
        context.go(next);
      }
    }

    return Frame(
      'Verification',
      page([
        const Text('Enter your code', style: title),
        Text('For +91 ${s.masked}'),
        if (!widget.deletion) link('Edit number', edit),
        const Text('Demo OTP · 123456', style: strong),
        space,
        Stack(
          alignment: Alignment.center,
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (int i = 0; i < 6; i++)
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        height: 64,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: radius,
                          border: Border.all(
                            color: i == input.text.length ? espresso : line,
                          ),
                        ),
                        child: Text(
                          input.text.length > i ? input.text[i] : '',
                          style: head,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            TextField(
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
              decoration: const InputDecoration(
                hintText: 'Six-digit code',
                hintStyle: TextStyle(color: Colors.transparent),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (_) => setState(() => issue = null),
              onSubmitted: (_) => submit(),
            ),
          ],
        ),
        if (issue != null) note(issue!),
        gap,
        primary('Verify', input.text.length == 6 ? submit : null),
        link(
          remaining == 0 ? 'Resend OTP' : 'Resend in ${remaining}s',
          remaining > 0
              ? null
              : () {
                  setState(() {
                    issue = s.send(c.phone, purpose);
                    if (issue == null) input.clear();
                  });
                },
        ),
      ]),
      onBack: edit,
    );
  }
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
        'onboard': false,
        if (save && name != null) 'name': name,
        if (save && email != null) 'email': email,
      });
      if (widget.welcome) {
        final next = s.resume ?? '/account';
        s.setIntent(null);
        context.go(next);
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
