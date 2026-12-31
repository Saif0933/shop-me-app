import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/storage.dart';
import 'demo/fixtures.dart';
import 'demo/gateway.dart';
import 'shared/ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!Config.demo) {
    throw UnsupportedError(
      'Live adapters are not configured. Build APP_ENV=demo only.',
    );
  }
  runApp(const ProviderScope(child: Bootstrap()));
}

final repository = Provider<Store>(
  (ref) => Store(DemoStorage(), DemoCatalogue(), DemoGateway()),
);

class Bootstrap extends ConsumerStatefulWidget {
  const Bootstrap({super.key});
  @override
  ConsumerState<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends ConsumerState<Bootstrap> {
  late Future<void> ready;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    ready = ref.read(repository).restore();
  }

  void retry() {
    ref.invalidate(repository);
    setState(() {
      ready = ref.read(repository).restore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(repository);
    return FutureBuilder<void>(
      future: ready,
      builder: (c, snapshot) {
        final restored = snapshot.connectionState == ConnectionState.done;
        final reduced = WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
        if (restored && !snapshot.hasError && (revealed || reduced)) {
          return StoreApp(store);
        }
        return MaterialApp(
          title: Config.brand,
          debugShowCheckedModeBanner: false,
          theme: theme(),
          home: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
            ),
            child: Scaffold(
              key: const Key('splash'),
              backgroundColor: const Color(0xff300005),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: reduced ? 1 : 1.015, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    onEnd: () {
                      if (mounted) setState(() => revealed = true);
                    },
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Image.asset(
                      'assets/images/splash.png',
                      fit: BoxFit.cover,
                      semanticLabel: '${Config.brand} · Leather & Jewellery',
                    ),
                  ),
                  if (snapshot.hasError && restored)
                    SafeArea(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Card(
                            color: const Color(0xff300005),
                            child: Padding(
                              padding: pad,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Could not restore your session.',
                                    style: TextStyle(color: canvas),
                                  ),
                                  gap,
                                  FilledButton(
                                    onPressed: retry,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: canvas,
                                      foregroundColor: espresso,
                                    ),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
