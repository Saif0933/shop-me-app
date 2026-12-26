import 'catalog.dart';

class Bill {
  final int items, savings, shipping, fees, tax;
  const Bill(
    this.items,
    this.savings,
    this.shipping, {
    this.fees = 0,
    this.tax = 0,
  });
  int get total => items - savings + shipping + fees + tax;
  Json get json => {
    'Items': items,
    'Coupon': -savings,
    'Shipping': shipping,
    'Fees': fees,
    'Extra tax': tax,
    'Total': total,
  };
}

class Quote {
  final String fingerprint;
  final int until;
  Quote(this.fingerprint, this.until);
  bool valid(String current, int now) => now < until && current == fingerprint;
}

abstract interface class CheckoutGateway {
  String? offerError(String code, int amount, int now);
  Bill bill(int amount, String code, int now);
  String reconcile(String key, String scenario);
}

class Challenge {
  final String id, phone, purpose;
  final int started;
  int attempts = 0;
  Challenge(this.id, this.phone, this.purpose, this.started);
  int cooldown(int now) => ((started + 30000 - now) / 1000).ceil().clamp(0, 30);
  String? check(String code, int now, String challengeId, String action) {
    if (id != challengeId || action != purpose || now >= started + 300000) {
      return 'Code expired. Request another code.';
    }
    if (attempts >= 5) {
      return 'Too many attempts. Request another code after the timer.';
    }
    if (code != '123456') {
      attempts++;
      return attempts == 5
          ? 'Too many attempts. Request another code after the timer.'
          : 'Incorrect code. ${5 - attempts} attempts left.';
    }
    return null;
  }
}
