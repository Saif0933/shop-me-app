import 'package:flutter_localizations/flutter_localizations.dart';
import '../shared/ui.dart';
import '../features/account.dart';
import '../features/auth.dart';
import '../features/catalog.dart';
import '../features/product.dart';
import '../features/cart.dart';
import '../features/checkout.dart';
import '../features/orders.dart';

const tabs = ['Home', 'Categories', 'Wishlist', 'Cart', 'Account'];
const icons = [
  Icons.home_outlined,
  Icons.grid_view_outlined,
  Icons.favorite_border,
  Icons.shopping_bag_outlined,
  Icons.person_outline,
];
const screens = [Home(), Categories(), Wishlist(), Cart(), Account()];

class StoreApp extends StatefulWidget {
  final Store store;
  final String? initial;
  const StoreApp(this.store, {this.initial, super.key});
  @override
  State<StoreApp> createState() => _StoreAppState();
}

class _StoreAppState extends State<StoreApp> {
  late final router = routes(widget.store, widget.initial);
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scope(
    widget.store,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: '${Config.brand} Demo',
      theme: theme(),
      routerConfig: router,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'IN')],
      builder: (c, child) {
        final s = c.shop;
        return Column(
          children: [
            if (s.offline || s.error != null)
              Material(
                color: canvas,
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(s.error ?? 'Offline · Saved demo data'),
                      ),
                      link('Retry', () async {
                        if (s.offline) s.toggleOffline();
                        if (s.error != null && await s.persist()) {
                          s.error = null;
                          s.changed();
                        }
                      }),
                    ],
                  ),
                ),
              ),
            Expanded(child: child!),
          ],
        );
      },
    ),
  );
}

class Shell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const Shell(this.shell, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final wide = context.width >= 768;
    Widget icon(int i) => i == 3
        ? Badge.count(
            count: s.count,
            isLabelVisible: s.count > 0,
            child: Icon(icons[i]),
          )
        : Icon(icons[i]);
    void select(int i) =>
        shell.goBranch(i, initialLocation: shell.currentIndex == i);
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            SafeArea(
              child: NavigationRail(
                scrollable: true,
                labelType: NavigationRailLabelType.all,
                selectedIndex: shell.currentIndex,
                onDestinationSelected: select,
                destinations: [
                  for (int i = 0; i < 5; i++)
                    NavigationRailDestination(
                      icon: icon(i),
                      label: Text(tabs[i]),
                    ),
                ],
              ),
            ),
          Expanded(child: shell),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              height: 72,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xffeee2d5),
              labelBehavior: context.compact
                  ? NavigationDestinationLabelBehavior.onlyShowSelected
                  : NavigationDestinationLabelBehavior.alwaysShow,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: select,
              destinations: [
                for (int i = 0; i < 5; i++)
                  NavigationDestination(
                    icon: icon(i),
                    label: tabs[i],
                    tooltip: tabs[i],
                  ),
              ],
            ),
    );
  }
}

bool safeNext(String path) => RegExp(
  r'^/(?:home|account(?:/edit|/delete)?|addresses(?:/edit)?|notifications|checkout(?:/payment|/(?:success|failed|status)/[a-zA-Z0-9]+)?|orders(?:/[a-zA-Z0-9]+(?:/track|/cancel|/return|/review)?)?|requests/[a-zA-Z0-9]+)$',
).hasMatch(path);
GoRouter routes(Store store, String? initial) {
  GoRoute route(
    String path,
    Widget Function(GoRouterState) build, {
    bool auth = false,
  }) => GoRoute(
    path: path,
    redirect: auth
        ? (_, state) => store.signed
              ? null
              : '/login?next=${Uri.encodeComponent(state.uri.path)}'
        : null,
    builder: (_, state) =>
        auth && !store.signed ? const Missing() : build(state),
  );
  Widget owned(GoRouterState state, String field, Widget Function(Json) build) {
    final data = store.find(field, state.pathParameters['id']);
    return data == null ? const Missing() : build(data);
  }

  Widget product(GoRouterState state, Widget Function(Product) build) {
    final p = store.product(state.pathParameters['id']);
    return p == null ? const Missing() : build(p);
  }

  return GoRouter(
    initialLocation: initial ?? '/',
    errorBuilder: (_, _) => const Missing(),
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, state) {
          if (store.pending != null) {
            return "/checkout/status/${store.pending!['id']}";
          }
          if (store.newUser) return '/welcome';
          if (store.resume != null && safeNext(store.resume!)) {
            return store.resume!;
          }
          return '/home';
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => Shell(shell),
        branches: [
          for (int i = 0; i < 5; i++)
            StatefulShellBranch(
              routes: [
                route('/${tabs[i].toLowerCase()}', (_) => screens[i]),
                if (i == 0) ...[
                  route('/products', (st) => Listing(st.uri.queryParameters)),
                  route(
                    '/collection/:id',
                    (st) => Listing(
                      st.uri.queryParameters,
                      campaign: st.pathParameters['id'],
                    ),
                  ),
                ],
                if (i == 1)
                  route(
                    '/categories/products',
                    (st) => Listing(st.uri.queryParameters),
                  ),
              ],
            ),
        ],
      ),
      route('/login', (st) {
        if (store.signed) return const Missing();
        final path = st.uri.queryParameters['next'] ?? '/account';
        return safeNext(path) ? Login(path) : const Missing();
      }),
      route(
        '/verify',
        (st) => Verify(deletion: st.uri.queryParameters['delete'] == 'true'),
      ),
      route('/welcome', (_) => const ProfileForm(welcome: true), auth: true),
      route('/search', (_) => const Search()),
      route(
        '/product/:id',
        (st) => product(st, (p) => Detail(p, key: ValueKey(p.id))),
      ),
      route('/product/:id/reviews', (st) => product(st, (p) => Reviews(p))),
      route(
        '/product/:id/gallery',
        (st) => product(st, (p) {
          final q = st.uri.queryParameters;
          final v = p.variants
              .where((v) => q['sku'] == null || v.id == q['sku'])
              .firstOrNull;
          return v == null
              ? const Missing()
              : Gallery(
                  p,
                  v,
                  (int.tryParse(q['image'] ?? '') ?? 0).clamp(0, 2),
                );
        }),
      ),
      route('/offers', (st) => Offers(st.uri.queryParameters['bag'] == 'true')),
      route('/addresses', (_) => const Addresses(), auth: true),
      route('/addresses/edit', (st) {
        final id = st.uri.queryParameters['id'],
            a = store.find('addresses', id);
        return id != null && a == null ? const Missing() : AddressForm(a);
      }, auth: true),
      route('/checkout', (_) => const Checkout(), auth: true),
      route('/checkout/payment', (_) => const Payment(), auth: true),
      for (final type in ['success', 'status', 'failed'])
        route('/checkout/$type/:id', (st) {
          final key = st.pathParameters['id'];
          final o = type == 'success'
              ? store.find('orders', key)
              : type == 'status'
              ? store.pending
              : store.failed;
          return o == null || o['id'] != key
              ? const Missing()
              : Outcome(type, o);
        }, auth: true),
      route('/orders', (_) => const Orders(), auth: true),
      route(
        '/orders/:id',
        (st) => owned(st, 'orders', OrderView.new),
        auth: true,
      ),
      route(
        '/orders/:id/track',
        (st) => owned(st, 'orders', Tracking.new),
        auth: true,
      ),
      for (final kind in ['return', 'cancel', 'review'])
        route(
          '/orders/:id/$kind',
          (st) => owned(st, 'orders', (o) => OrderAction(o, kind)),
          auth: true,
        ),
      route(
        '/requests/:id',
        (st) => owned(st, 'requests', RequestView.new),
        auth: true,
      ),
      route('/account/edit', (_) => const ProfileForm(), auth: true),
      route('/notifications', (_) => const Inbox(), auth: true),
      route(
        '/help',
        (st) =>
            Help(store.find('orders', st.uri.queryParameters['order'])?['id']),
      ),
      route('/policies/:slug', (st) => Policy(st.pathParameters['slug']!)),
      route('/settings', (_) => const Settings()),
      route('/account/delete', (_) => const DeleteAccount(), auth: true),
    ],
  );
}
