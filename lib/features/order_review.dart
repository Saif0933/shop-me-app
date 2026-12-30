part of 'orders.dart';

Future<void> showOrderReview(BuildContext context, Json order) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: orderCream,
    constraints: const BoxConstraints(maxWidth: 540),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (c) => _ReviewPanel(order, (ok) => Navigator.of(c).pop(ok)),
  );
  if (submitted == true && context.mounted) {
    context.say('Thank you. Review submitted.');
  }
}

class _ReviewPanel extends StatefulWidget {
  final Json order;
  final ValueChanged<bool> close;
  const _ReviewPanel(this.order, this.close);

  @override
  State<_ReviewPanel> createState() => _ReviewPanelState();
}

class _ReviewPanelState extends State<_ReviewPanel> {
  String? item, error;
  int stars = 0;
  String comment = '';
  bool submitted = false;

  @override
  Widget build(BuildContext context) {
    final s = context.shop;
    final lines = List<Json>.from(
      widget.order['lines'],
    ).where((line) => s.eligible(widget.order, line, 'review')).toList();
    final line =
        lines.where((l) => l['id'] == item).firstOrNull ?? lines.firstOrNull;
    const labels = [
      'Tap a star to rate',
      'Poor',
      'Fair',
      'Good',
      'Very good',
      'Excellent',
    ];
    void submit() {
      if (submitted || line == null || stars == 0) return;
      if (!s.review(widget.order, line, stars, comment.trim())) {
        setState(
          () => error = s.offline
              ? 'Offline. Reconnect and retry.'
              : 'This item can no longer be reviewed.',
        );
        return;
      }
      submitted = true;
      widget.close(true);
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  color: orderTan,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Write a review',
                    style: orderHeading(25, color: _wine),
                  ),
                ),
                IconButton(
                  tooltip: 'Close review',
                  onPressed: () => widget.close(false),
                  icon: const Icon(CupertinoIcons.xmark_circle, color: _wine),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (line == null)
              const Text('No items left to review.')
            else ...[
              if (lines.length == 1)
                _OrderItemChoice(line)
              else
                PopupMenuButton<String>(
                  tooltip: 'Change item',
                  initialValue: line['id'],
                  position: PopupMenuPosition.under,
                  itemBuilder: (_) => [
                    for (final l in lines)
                      PopupMenuItem<String>(
                        value: l['id'],
                        child: Text("${l['name']} · ${l['options']}"),
                      ),
                  ],
                  onSelected: (id) {
                    if (id == line['id']) return;
                    setState(() {
                      item = id;
                      stars = 0;
                      comment = '';
                      error = null;
                    });
                  },
                  child: _OrderItemChoice(
                    line,
                    trailing: const Icon(
                      CupertinoIcons.chevron_down,
                      color: _wine,
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              Text(
                'How was your purchase?',
                textAlign: TextAlign.center,
                style: orderHeading(19),
              ),
              const SizedBox(height: 8),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (int i = 1; i <= 5; i++)
                      Semantics(
                        selected: i == stars,
                        child: IconButton(
                          tooltip: i == 1 ? '1 star' : '$i stars',
                          iconSize: 37,
                          padding: const EdgeInsets.all(5),
                          icon: Icon(
                            i <= stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: i <= stars
                                ? const Color(0xffcf820c)
                                : const Color(0xffa37545),
                          ),
                          onPressed: () => setState(() {
                            stars = i;
                            error = null;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  labels[stars],
                  textAlign: TextAlign.center,
                  style: orderDetail(14, _wine),
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: ValueKey(line['id']),
                minLines: 2,
                maxLines: 4,
                decoration: serviceInput('Review (optional)'),
                onChanged: (v) => comment = v,
              ),
              if (error != null) note(error!),
              const SizedBox(height: 16),
              serviceSubmit(
                'Submit review',
                stars == 0 ? null : submit,
                icon: Icons.check_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
