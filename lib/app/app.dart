import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import '../shared/ui.dart';
import '../features/account.dart';
import '../features/auth.dart';
import '../features/edit_profile.dart';
import '../features/catalog.dart';
import '../features/product.dart';
import '../features/cart.dart';
import '../features/checkout.dart';
import '../features/orders.dart';

const tabs = ['Home', 'Categories', 'Wishlist', 'Cart', 'Account'];
const icons = [
  Icons.home_outlined,
  Icons.grid_view_outlined,
  CupertinoIcons.heart,
  CupertinoIcons.cart,
  CupertinoIcons.person,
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
    final categories =
        !wide && GoRouterState.of(context).uri.path == '/categories';
    Widget icon(int i) {
      final selected = shell.currentIndex == i;
      if (categories && selected) {
        return SizedBox.square(
          dimension: 24,
          child: Center(
            child: SizedBox.square(
              dimension: 19,
              child: Wrap(
                spacing: 2,
                runSpacing: 2,
                children: [
                  for (int n = 0; n < 4; n++)
                    Container(
                      width: 8.5,
                      height: 8.5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2.5),
                        border: Border.all(
                          width: 2.6,
                          color: const Color(0xff70081a),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }
      if (categories && i == 0) return const Icon(CupertinoIcons.house);
      if (i == 3 && !categories) {
        return Badge.count(
          count: s.count,
          backgroundColor: const Color(0xff53060d),
          isLabelVisible: s.count > 0,
          child: Icon(selected ? CupertinoIcons.cart_fill : icons[i]),
        );
      }
      if (i == 4 && selected) {
        return const Icon(
          CupertinoIcons.person_fill,
          size: 27,
          color: Color(0xff76000d),
        );
      }
      return Icon(icons[i]);
    }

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
          : DecoratedBox(
              decoration: BoxDecoration(
                color: categories
                    ? const Color(0xfffff9ef)
                    : const Color(0xfffff6ed),
                border: Border(
                  top: BorderSide(
                    color: categories
                        ? const Color(0xffbf8732)
                        : const Color(0xffdbc4b3),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: categories ? 2 : 6,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < tabs.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: shell.currentIndex == i,
                            button: true,
                            child: Tooltip(
                              message: tabs[i],
                              child: InkWell(
                                onTap: () => select(i),
                                child: Container(
                                  margin: EdgeInsets.symmetric(
                                    horizontal: context.compact
                                        ? 1
                                        : categories
                                        ? 4
                                        : 6,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: categories ? 2 : 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: shell.currentIndex == i
                                        ? const Color(0xfff7dcd4)
                                        : null,
                                    borderRadius: BorderRadius.circular(
                                      categories ? 12 : 17,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconTheme(
                                        data: IconThemeData(
                                          color: categories
                                              ? Colors.black
                                              : const Color(0xff430409),
                                          size: categories ? 24 : 25,
                                        ),
                                        child: i == 0 && shell.currentIndex == 0
                                            ? const Icon(Icons.home_rounded)
                                            : icon(i),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          tabs[i],
                                          style: TextStyle(
                                            fontSize: categories ? 11 : 12,
                                            fontVariations: [
                                              FontVariation(
                                                'wght',
                                                categories && i == 1
                                                    ? 700
                                                    : 480,
                                              ),
                                            ],
                                            height: categories ? 1.3 : 1.35,
                                            color: categories
                                                ? (i == 1
                                                      ? const Color(0xff70081a)
                                                      : Colors.black)
                                                : const Color(0xff34060a),
                                            letterSpacing: -.2,
                                          ),
                                        ),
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
            ),
    );
  }
}

GoRouter routes(Store store, String? initial) {
  GoRoute route(String path, Widget Function(GoRouterState) build) =>
      GoRoute(path: path, builder: (_, state) => build(state));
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
    redirect: (_, state) {
      final path = state.uri.path;
      if (path == '/verify') {
        final purpose = state.uri.queryParameters['delete'] == 'true'
            ? 'delete'
            : 'login';
        if (store.challenge?.purpose == purpose &&
            store.signed == (purpose == 'delete')) {
          return null;
        }
        return store.signed ? '/home' : '/login';
      }
      if (!store.signed) {
        const public = {'/login', '/policies/terms', '/policies/privacy'};
        if (store.browsingAsGuest) {
          const browsing = {
            '/home',
            '/categories',
            '/categories/products',
            '/products',
            '/search',
            '/wishlist',
            '/cart',
            '/offers',
            '/account',
            '/help',
          };
          if (browsing.contains(path) ||
              path.startsWith('/collection/') ||
              path.startsWith('/product/') ||
              path.startsWith('/policies/')) {
            return null;
          }
        }
        return public.contains(path) ? null : '/login';
      }
      if (path == '/' || path == '/login') {
        final attempt = store.pending;
        return attempt == null ? '/home' : "/checkout/status/${attempt['id']}";
      }
      return null;
    },
    errorBuilder: (_, _) => const Missing(),
    routes: [
      route('/', (_) => const SizedBox.shrink()),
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
      route('/login', (_) => const Login()),
      route(
        '/verify',
        (st) => Verify(deletion: st.uri.queryParameters['delete'] == 'true'),
      ),
      route('/welcome', (_) => const WelcomeProfile()),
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
      route('/addresses', (_) => const Addresses()),
      route('/addresses/edit', (st) {
        final id = st.uri.queryParameters['id'],
            a = store.find('addresses', id);
        return id != null && a == null ? const Missing() : AddressForm(a);
      }),
      route('/checkout', (_) => const Checkout()),
      route('/checkout/payment', (_) => const Payment()),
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
        }),
      route('/orders', (_) => const Orders()),
      route('/orders/:id', (st) => owned(st, 'orders', OrderView.new)),
      route('/orders/:id/track', (st) => owned(st, 'orders', Tracking.new)),
      for (final kind in ['return', 'cancel', 'review'])
        route(
          '/orders/:id/$kind',
          (st) => owned(st, 'orders', (o) => OrderAction(o, kind)),
        ),
      route('/requests/:id', (st) => owned(st, 'requests', RequestView.new)),
      route('/account/edit', (_) => const EditProfile()),
      route('/notifications', (_) => const Inbox()),
      route(
        '/help',
        (st) =>
            Help(store.find('orders', st.uri.queryParameters['order'])?['id']),
      ),
      route('/policies/:slug', (st) => Policy(st.pathParameters['slug']!)),
      route('/settings', (_) => const Settings()),
      route('/account/delete', (_) => const DeleteAccount()),
    ],
  );
}
