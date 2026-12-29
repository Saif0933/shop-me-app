import 'dart:async';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import '../shared/ui.dart';

part 'home.dart';

const campaigns = {
  'edit': 'The Luxe Edit',
  'new': 'New Arrivals',
  'best': 'Best sellers',
  'recent': 'Recently viewed',
};

List<Product> collection(Store s, String id) =>
    (id == 'recent'
            ? s.list('recent')
            : s.catalogue.collections[id] ?? <String>[])
        .map(s.product)
        .whereType<Product>()
        .toList();
String categoryPath(String name) =>
    '/products?category=${Uri.encodeComponent(name)}';

class Categories extends StatefulWidget {
  const Categories({super.key});
  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  String department = departments.first;
  @override
  Widget build(BuildContext context) {
    final items = <String, Product>{};
    for (final p in context.shop.products.where(
      (p) => p.department == department,
    )) {
      items.putIfAbsent(p.category, () => p);
    }
    return Frame(
      'Categories',
      ListView(
        padding: pad,
        children: [
          choices(
            departments,
            department,
            (v) => setState(() => department = v),
          ),
          nav(
            context,
            'View all $department',
            '/categories/products?department=$department',
          ),
          LayoutBuilder(
            builder: (c, b) {
              final n = context.scale > 1.5
                  ? 1
                  : c.width >= 900
                  ? 4
                  : c.width >= 600
                  ? 3
                  : 2;
              return Wrap(
                spacing: 12,
                runSpacing: 16,
                children: [
                  for (final p in items.values)
                    SizedBox(
                      width: (b.maxWidth + 12) / n - 12,
                      child: InkWell(
                        onTap: () =>
                            c.push('/categories${categoryPath(p.category)}'),
                        child: Column(
                          children: [
                            AspectRatio(
                              aspectRatio: 1,
                              child: Photo(p.image, p.category),
                            ),
                            gap,
                            Text(p.category, style: strong),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      root: true,
      actions: [action('Search', Icons.search, () => context.push('/search'))],
    );
  }
}

class Search extends StatefulWidget {
  const Search({super.key});
  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final input = TextEditingController();
  Timer? timer;
  String q = '';
  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void submit(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return;
    context.read.remember('queries', value);
    if (!context.read.products.any((p) => p.matches(value))) {
      context.read.event('zero_results');
    }
    context.push('/products?q=${Uri.encodeComponent(value)}');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final results = s.products.where((p) => p.matches(q));
    return Frame(
      'Search',
      page([
        TextField(
          controller: input,
          autofocus: true,
          onSubmitted: submit,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Search the store',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: action('Clear', Icons.close, () {
              timer?.cancel();
              input.clear();
              setState(() => q = '');
            }),
          ),
          onChanged: (v) {
            timer?.cancel();
            timer = Timer(
              const Duration(milliseconds: 300),
              () => setState(() => q = v.trim()),
            );
          },
        ),
        space,
        if (q.isEmpty) ...[
          const Text('Recent searches', style: head),
          if (s.list('queries').isEmpty)
            const Text('No recent searches', style: caption),
          for (final v in s.list('queries'))
            ListTile(
              title: Text(v),
              onTap: () => submit(v),
              trailing: action(
                'Delete query',
                Icons.close,
                () => s.update({'queries': s.list('queries')..remove(v)}),
              ),
            ),
        ] else ...[
          primary('See results for “$q”', () => submit(q)),
          space,
          const Text('Categories', style: head),
          for (final name in results.map((e) => e.category).toSet().take(4))
            nav(context, name, categoryPath(name)),
          const Text('Products', style: head),
          if (results.isEmpty)
            const Text('No suggestions. Try wallet or ring.'),
          for (final p in results.take(5))
            ListTile(
              leading: Photo(p.image, p.name, size: 48),
              title: Text(p.name),
              onTap: () {
                s.remember('queries', q);
                context.push('/product/${p.id}');
              },
            ),
        ],
      ]),
    );
  }
}

class Listing extends StatefulWidget {
  final String? campaign;
  final Map<String, String> params;
  const Listing(this.params, {this.campaign, super.key});
  @override
  State<Listing> createState() => _ListingState();
}

class _ListingState extends State<Listing> {
  int limit = 8;
  late String sort = widget.params.containsKey('q') ? 'Relevance' : 'Featured';
  Facets filters = {};
  RangeValues range = const RangeValues(0, 6000);
  final scroll = ScrollController();
  bool pageError = false;
  @override
  void initState() {
    super.initState();
    if (widget.params['filters'] == 'open') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) filter(context.read.products.toList());
      });
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void reset() {
    limit = 8;
    pageError = false;
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> filter(List<Product> base) async {
    final draft = {
      for (final e in filters.entries) e.key: {...e.value},
    };
    var price = range;
    final options = <String, Set<String>>{
      'Availability': {'In stock'},
      'Rating': {'4 stars & up'},
    };
    for (final p in base) {
      for (final v in p.variants) {
        for (final e in {
          ...p.attributes,
          ...v.attributes,
          if (p.leather) 'Colour': v.finish,
        }.entries) {
          (options[e.key] ??= {}).add(e.value);
        }
      }
    }
    final applied = await sheet<bool>(
      context,
      'Filters',
      (c, set) => [
        Text(
          'Price · ${money(price.start.round() * 100)} – ${money(price.end.round() * 100)}',
          style: strong,
        ),
        RangeSlider(
          max: 6000,
          values: price,
          divisions: 60,
          onChanged: (v) => set(() => price = v),
        ),
        for (final e in options.entries) ...[
          Text(e.key, style: strong),
          Wrap(
            spacing: 8,
            children: [
              for (final v in e.value)
                FilterChip(
                  label: Text(v),
                  selected: draft[e.key]?.contains(v) ?? false,
                  onSelected: (yes) => set(() {
                    final values = draft[e.key] ??= {};
                    yes ? values.add(v) : values.remove(v);
                  }),
                ),
            ],
          ),
          gap,
        ],
        link(
          'Reset',
          () => set(() {
            draft.clear();
            price = const RangeValues(0, 6000);
          }),
        ),
        primary('Show results', () => c.pop(true)),
      ],
    );
    if (applied == true && mounted) {
      setState(() {
        filters = draft;
        range = price;
        reset();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final p = widget.params;
    final campaign = widget.campaign;
    if (campaign != null && !campaigns.containsKey(campaign)) {
      return const Missing();
    }
    final base = campaign != null
        ? collection(s, campaign)
        : s.products
              .where(
                (v) =>
                    (p['department'] == null ||
                        v.department == p['department']) &&
                    (p['category'] == null || v.category == p['category']) &&
                    v.matches(p['q'] ?? ''),
              )
              .toList();
    final items = base
        .where(
          (v) => v.accepts(
            filters,
            range.start.round() * 100,
            range.end.round() * 100,
          ),
        )
        .toList();
    switch (sort) {
      case 'Newest':
        items.sort((a, b) => s.products.indexOf(b) - s.products.indexOf(a));
      case 'Price low to high':
        items.sort((a, b) => a.price.compareTo(b.price));
      case 'Price high to low':
        items.sort((a, b) => b.price.compareTo(a.price));
      case 'Rating':
        items.sort((a, b) => b.rating.compareTo(a.rating));
    }
    final label =
        campaigns[campaign] ??
        p['category'] ??
        p['department'] ??
        p['q'] ??
        'All products';
    return Frame(
      label,
      ListView(
        controller: scroll,
        padding: pad,
        children: [
          if (campaign != null) ...[
            Text(label, style: title),
            Text(switch (campaign) {
              'edit' =>
                'Sculptural gold tones paired with warm, textured leather.',
              'new' => 'Fresh silhouettes for your everyday rotation.',
              'best' => 'The most picked pieces in our sample collection.',
              _ => 'Pick up where you left off.',
            }),
            space,
          ],
          Text('${items.length} products · $sort', style: caption),
          gap,
          Row(
            children: [
              Expanded(
                child: secondary(
                  'Sort',
                  () => sheet(
                    context,
                    'Sort by',
                    (c, _) => [
                      for (final v in [
                        if (p.containsKey('q')) 'Relevance',
                        'Featured',
                        'Newest',
                        'Price low to high',
                        'Price high to low',
                        'Rating',
                      ])
                        ListTile(
                          title: Text(v),
                          trailing: v == sort ? const Icon(Icons.check) : null,
                          onTap: () {
                            setState(() {
                              sort = v;
                              reset();
                            });
                            c.pop();
                          },
                        ),
                    ],
                  ),
                ),
              ),
              gap,
              Expanded(child: secondary('Filters', () => filter(base))),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              if (range != const RangeValues(0, 6000))
                InputChip(
                  label: const Text('Price'),
                  onDeleted: () => setState(() {
                    range = const RangeValues(0, 6000);
                    reset();
                  }),
                ),
              for (final e in filters.entries)
                for (final v in e.value)
                  InputChip(
                    label: Text(v),
                    onDeleted: () => setState(() {
                      e.value.remove(v);
                      reset();
                    }),
                  ),
            ],
          ),
          gap,
          if (items.isEmpty) ...[
            const Text('No matches', style: title),
            link(
              'Clear filters',
              () => setState(() {
                filters.clear();
                range = const RangeValues(0, 6000);
                reset();
              }),
            ),
            nav(context, 'Wallets', categoryPath('Wallets')),
            nav(context, 'Rings', categoryPath('Rings')),
          ],
          for (
            var start = 0;
            start < items.length && start < limit;
            start += gridColumns(context)
          )
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ProductsGrid(
                items
                    .take(limit)
                    .skip(start)
                    .take(gridColumns(context))
                    .toList(),
              ),
            ),
          if (limit < items.length) ...[
            space,
            if (pageError)
              note('Offline. Your previous results are still here.'),
            secondary(
              pageError ? 'Retry' : 'Load more',
              () => setState(() {
                pageError = s.offline;
                if (!pageError) limit += 8;
              }),
            ),
          ],
        ],
      ),
      actions: [action('Search', Icons.search, () => context.push('/search'))],
    );
  }
}
