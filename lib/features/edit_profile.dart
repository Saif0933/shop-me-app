import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../shared/brand_header.dart';
import '../shared/order_ui.dart';
import '../shared/profile_photo.dart';
import '../shared/ui.dart';

const _wine = Color(0xff7b0015);
const _cream = Color(0xfffff6ef);
const _gold = Color(0xffd29b68);

Future<String?> _pickPhoto(ImageSource source) async {
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 840,
    maxHeight: 840,
    imageQuality: 90,
    requestFullMetadata: false,
  );
  if (file == null) return null;
  return profileThumbnail(await file.readAsBytes());
}

class EditProfile extends StatefulWidget {
  final Future<String?> Function(ImageSource) pickPhoto;
  const EditProfile({super.key, this.pickPhoto = _pickPhoto});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final form = GlobalKey<FormState>();
  late String? photo = context.read.user['photo'];
  late String name, email;
  bool picking = false;

  Future<void> changePhoto() async {
    FocusScope.of(context).unfocus();
    final camera =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final choice = await sheet<_PhotoChoice>(
      context,
      'Change photo',
      (c, _) => [
        if (camera)
          ListTile(
            leading: const Icon(CupertinoIcons.camera, color: _wine),
            title: const Text('Take photo'),
            onTap: () => Navigator.pop(c, _PhotoChoice.camera),
          ),
        ListTile(
          leading: const Icon(CupertinoIcons.photo, color: _wine),
          title: const Text('Choose photo'),
          onTap: () => Navigator.pop(c, _PhotoChoice.library),
        ),
        if (photo != null)
          ListTile(
            leading: const Icon(
              CupertinoIcons.arrow_counterclockwise,
              color: _wine,
            ),
            title: const Text('Use default photo'),
            onTap: () => Navigator.pop(c, _PhotoChoice.reset),
          ),
      ],
    );
    if (!mounted || choice == null) return;
    if (choice == _PhotoChoice.reset) {
      setState(() => photo = null);
      return;
    }
    setState(() => picking = true);
    try {
      final selected = await widget.pickPhoto(
        choice == _PhotoChoice.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
      if (mounted && selected != null) setState(() => photo = selected);
    } on Exception {
      if (mounted) {
        context.say(
          'Could not open the photo. Check access or choose another image.',
        );
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  void save() {
    if (picking) return;
    final invalid = form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      Scrollable.ensureVisible(invalid.first.context, alignment: .4);
      return;
    }
    form.currentState!.save();
    context.read.update({'name': name, 'email': email, 'photo': photo});
    context.back();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final top = MediaQuery.paddingOf(context).top;
    final phone = s.phone;
    if (phone == null) return const SizedBox.shrink();
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 426;
                Widget gap(double size) => SizedBox(height: size * scale);
                Widget inset(Widget child, [double n = 18.5]) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: n * scale),
                  child: child,
                );
                Widget label(String text) => Padding(
                  padding: EdgeInsets.only(left: 21 * scale, bottom: 6 * scale),
                  child: Text(
                    text,
                    style: orderHeading(16.5 * scale, color: _wine),
                  ),
                );
                Widget input({required bool isName}) {
                  final border = OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11 * scale),
                    borderSide: BorderSide(color: _gold, width: scale),
                  );
                  return inset(
                    Semantics(
                      label: isName ? 'Full name' : 'Email address (optional)',
                      child: TextFormField(
                        initialValue: s.user[isName ? 'name' : 'email'],
                        autofillHints: [
                          isName ? AutofillHints.name : AutofillHints.email,
                        ],
                        keyboardType: isName
                            ? TextInputType.name
                            : TextInputType.emailAddress,
                        textCapitalization: isName
                            ? TextCapitalization.words
                            : TextCapitalization.none,
                        textInputAction: isName
                            ? TextInputAction.next
                            : TextInputAction.done,
                        onFieldSubmitted: isName ? null : (_) => save(),
                        autocorrect: false,
                        style: orderHeading(
                          18 * scale,
                          color: const Color(0xff3e1413),
                          weight: 570,
                        ),
                        cursorColor: _wine,
                        decoration: InputDecoration(
                          filled: false,
                          isDense: true,
                          contentPadding:
                              EdgeInsets.fromLTRB(0, 11.5, 12, 11.5) * scale,
                          prefixIconConstraints: BoxConstraints(
                            minHeight: 46.5 * scale,
                          ),
                          prefixIcon: _FieldIcon(
                            isName
                                ? CupertinoIcons.person
                                : CupertinoIcons.envelope,
                            scale,
                          ),
                          enabledBorder: border,
                          focusedBorder: border.copyWith(
                            borderSide: const BorderSide(
                              color: _wine,
                              width: 1.5,
                            ),
                          ),
                          errorBorder: border.copyWith(
                            borderSide: const BorderSide(color: red),
                          ),
                        ),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (isName) {
                            return text.isEmpty ? 'Enter your full name' : null;
                          }
                          return validEmail(text)
                              ? null
                              : 'Check your email address';
                        },
                        onSaved: (value) {
                          if (isName) {
                            name = value!.trim();
                          } else {
                            email = value?.trim() ?? '';
                          }
                        },
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: (25 * scale - top).clamp(0, 32),
                    bottom: 18 * scale,
                  ),
                  child: Form(
                    key: form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BrandHeader(
                          scale,
                          wordmark: _wine,
                          leading: IconButton(
                            tooltip: 'Back',
                            onPressed: context.back,
                            icon: Icon(
                              CupertinoIcons.chevron_back,
                              size: 27 * scale,
                              color: _wine,
                            ),
                          ),
                          trailing: const SizedBox.shrink(),
                        ),
                        gap(4),
                        inset(
                          Semantics(
                            header: true,
                            child: Text(
                              'Edit Profile',
                              style: orderHeading(36 * scale, color: _wine),
                            ),
                          ),
                        ),
                        gap(15.5),
                        _Portrait(scale, photo, picking ? null : changePhoto),
                        gap(15.5),
                        inset(
                          Semantics(
                            header: true,
                            child: Text(
                              'Personal details',
                              style: orderHeading(24 * scale, color: _wine),
                            ),
                          ),
                        ),
                        gap(16),
                        label('Full name'),
                        input(isName: true),
                        gap(19),
                        label('Email address (optional)'),
                        input(isName: false),
                        gap(19),
                        label('Mobile number'),
                        inset(_VerifiedMobile(scale, phone)),
                        gap(8),
                        inset(
                          Text(
                            'Your mobile number is used for OTP login.',
                            style: orderHeading(
                              14 * scale,
                              color: const Color(0xff793838),
                              weight: 490,
                            ),
                          ),
                          21,
                        ),
                        gap(35),
                        inset(
                          FilledButton.icon(
                            onPressed: picking ? null : save,
                            style: FilledButton.styleFrom(
                              backgroundColor: _wine,
                              foregroundColor: _cream,
                              minimumSize: Size(0, 51 * scale),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14 * scale),
                              ),
                            ),
                            icon: Icon(Icons.check_rounded, size: 28 * scale),
                            label: Text(
                              'Save Changes',
                              textAlign: TextAlign.center,
                              style: orderHeading(20.5 * scale, color: _cream),
                            ),
                          ),
                          15,
                        ),
                        gap(4),
                        Center(
                          child: TextButton(
                            onPressed: context.back,
                            child: Text(
                              'Cancel',
                              style: _underlined(17 * scale),
                            ),
                          ),
                        ),
                      ],
                    ),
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

enum _PhotoChoice { camera, library, reset }

TextStyle _underlined(double size) => orderHeading(
  size,
  color: _wine,
).copyWith(decoration: TextDecoration.underline, decorationColor: _wine);

class _Portrait extends StatelessWidget {
  final double scale;
  final String? photo;
  final VoidCallback? onTap;
  const _Portrait(this.scale, this.photo, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 232 * scale,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 11 * scale,
                right: 11 * scale,
                top: 0,
                height: 134 * scale,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19 * scale),
                  child: CustomPaint(
                    foregroundPainter: const _SilkTrim(),
                    child: Image.asset(
                      'assets/images/account-satin.jpg',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 39 * scale,
                child: GestureDetector(
                  onTap: onTap,
                  excludeFromSemantics: true,
                  child: Container(
                    width: 192 * scale,
                    height: 192 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _cream,
                      border: Border.all(color: _gold, width: 1.1 * scale),
                    ),
                    padding: EdgeInsets.all(3.5 * scale),
                    child: ClipOval(
                      child: Image(
                        image: profileImage(photo),
                        fit: BoxFit.cover,
                        semanticLabel: 'Profile photo',
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 4 * scale,
                right: 134 * scale,
                child: SizedBox.square(
                  dimension: 46 * scale,
                  child: Material(
                    color: _wine,
                    shape: CircleBorder(
                      side: BorderSide(width: 2 * scale, color: _cream),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Change profile photo',
                      onPressed: onTap,
                      icon: onTap == null
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                color: _cream,
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              CupertinoIcons.camera,
                              color: _cream,
                              size: 25 * scale,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: Size(0, 39 * scale),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onTap,
          child: Text('Change photo', style: _underlined(16 * scale)),
        ),
      ],
    );
  }
}

class _SilkTrim extends CustomPainter {
  const _SilkTrim();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 404, size.height / 134);
    canvas.drawPath(
      Path()
        ..moveTo(0, 68)
        ..quadraticBezierTo(28, 42, 66, 0)
        ..moveTo(0, 59)
        ..lineTo(87, 0)
        ..moveTo(308, 134)
        ..quadraticBezierTo(367, 122, 404, 53)
        ..moveTo(310, 134)
        ..quadraticBezierTo(364, 114, 404, 79),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xffffd079)
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(_SilkTrim oldDelegate) => false;
}

class _FieldIcon extends StatelessWidget {
  final IconData icon;
  final double scale;
  const _FieldIcon(this.icon, this.scale);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 53 * scale,
        child: Icon(
          icon,
          size: 26.5 * scale,
          color: _wine,
          shadows: const [Shadow(color: _wine)],
        ),
      ),
      SizedBox(
        width: scale,
        height: 22.5 * scale,
        child: const ColoredBox(color: _gold),
      ),
      SizedBox(width: 14 * scale),
    ],
  );
}

class _VerifiedMobile extends StatelessWidget {
  final double scale;
  final String phone;
  const _VerifiedMobile(this.scale, this.phone);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 50 * scale),
      padding: EdgeInsets.only(
        right: 8 * scale,
        top: 6 * scale,
        bottom: 6 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xffffede6),
        border: Border.all(color: _gold, width: scale),
        borderRadius: BorderRadius.circular(11 * scale),
      ),
      child: Row(
        children: [
          _FieldIcon(CupertinoIcons.lock, scale),
          Expanded(
            child: Wrap(
              spacing: 8 * scale,
              runSpacing: 4 * scale,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${Config.prefix} •••••• ${phone.substring(phone.length - 4)}',
                    style: orderHeading(
                      18 * scale,
                      color: const Color(0xff3e1413),
                      weight: 570,
                    ).copyWith(letterSpacing: .6 * scale),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 9 * scale,
                    vertical: 4 * scale,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffe5e9ce),
                    borderRadius: BorderRadius.circular(18 * scale),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 19 * scale,
                        color: const Color(0xff21570f),
                      ),
                      SizedBox(width: 4 * scale),
                      Text(
                        'Verified',
                        style: orderHeading(
                          13.5 * scale,
                          color: const Color(0xff21570f),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
