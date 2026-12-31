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
  CupertinoIcons.house,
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
      title: Config.brand,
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
    final count = context.shop.count;
    final wide = context.width >= 768;
    final current = shell.currentIndex;
    void select(int i) => shell.goBranch(i, initialLocation: current == i);

    Widget icon(int i) {
      const selectedIcons = [
        CupertinoIcons.house_fill,
        Icons.grid_view_rounded,
        CupertinoIcons.heart_fill,
        CupertinoIcons.cart_fill,
        CupertinoIcons.person_fill,
      ];
      final glyph = Icon(i == current ? selectedIcons[i] : icons[i]);
      if (i != 3 || count == 0) return glyph;
      return Badge.count(
        count: count,
        backgroundColor: _navWine,
        textColor: Colors.white,
        offset: const Offset(5, -3),
        child: glyph,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          if (wide)
            SafeArea(
              child: NavigationRail(
                backgroundColor: _navCream,
                indicatorColor: _navRose,
                selectedIconTheme: const IconThemeData(color: _navWine),
                selectedLabelTextStyle: const TextStyle(
                  color: _navWine,
                  fontWeight: FontWeight.w600,
                ),
                scrollable: true,
                labelType: NavigationRailLabelType.all,
                selectedIndex: current,
                onDestinationSelected: select,
                destinations: [
                  for (int i = 0; i < tabs.length; i++)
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
          : Material(
              color: _navCream,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0c600510),
                      offset: Offset(0, -3),
                      blurRadius: 10,
                    ),
                  ],
                  color: _navCream,
                  border: Border(
                    top: BorderSide(color: Color(0xffdfb895), width: .75),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    child: Row(
                      children: [
                        for (int i = 0; i < tabs.length; i++)
                          Expanded(
                            child: _TabButton(
                              label: tabs[i],
                              icon: icon(i),
                              selected: current == i,
                              onTap: () => select(i),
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

const _navCream = Color(0xfffffaf4);
const _navWine = Color(0xff780617);
const _navRose = Color(0xfff9ddd5);

class _TabButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? _navWine : const Color(0xff523432);
    final radius = BorderRadius.circular(17);
    return Semantics(
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: selected ? _navRose : Colors.transparent,
              borderRadius: radius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconTheme(
                  data: IconThemeData(size: 24, color: color),
                  child: icon,
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      height: 1.3,
                      letterSpacing: -.25,
                      fontVariations: [
                        FontVariation('wght', selected ? 690 : 490),
                      ],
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
        // GoRouter gives the active branch first chance to pop its own pages.
        // At a tab root, keep Android Back inside the app until Home is shown.
        builder: (_, _, shell) => PopScope<Object?>(
          canPop: shell.currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && shell.currentIndex != 0) {
              shell.goBranch(0, initialLocation: true);
            }
          },
          child: Shell(shell),
        ),
        branches: [
          for (int i = 0; i < tabs.length; i++)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/${tabs[i].toLowerCase()}',
                  builder: (_, _) => screens[i],
                  routes: [
                    if (i == 1)
                      GoRoute(
                        name: 'categoryProducts',
                        path: 'products',
                        builder: (_, state) =>
                            Listing(state.uri.queryParameters),
                      ),
                  ],
                ),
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
      GoRoute(
        name: 'notifications',
        path: '/notifications',
        builder: (_, _) => const Inbox(),
      ),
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
