import '../core/commerce.dart';

class DemoGateway implements CheckoutGateway {
  @override
  String? offerError(String code, int amount, int now) {
    if (code != 'GIFT300') return 'Unknown offer code';
    if (now >= DateTime.utc(2031).millisecondsSinceEpoch) {
      return 'Offer expired';
    }
    if (amount < 300000) return 'Spend at least ₹3,000 on items';
    return null;
  }

  @override
  Bill bill(int amount, String code, int now) => Bill(
    amount,
    offerError(code, amount, now) == null ? 30000 : 0,
    amount == 0 ? 0 : 4900,
  );
  @override
  String reconcile(String key, String scenario) =>
      scenario == 'Failure' ? 'failed' : 'confirmed';
}
