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
  @override
  void initState() {
    super.initState();
    ready = ref.read(repository).restore();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(repository);
    return FutureBuilder(
      future: ready,
      builder: (c, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError) {
          return StoreApp(store);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme(),
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: pad,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(Config.brand, style: title),
                    space,
                    if (snapshot.hasError) ...[
                      note('Could not restore this device.'),
                      primary('Retry', () {
                        ref.invalidate(repository);
                        setState(() {
                          ready = ref.read(repository).restore();
                        });
                      }),
                      link('Browse as guest', () {
                        ref.invalidate(repository);
                        setState(() {
                          ready = Future.value();
                        });
                      }),
                    ] else
                      const LinearProgressIndicator(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
