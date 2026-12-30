import 'package:shop_me/core/storage.dart';
import 'package:shop_me/demo/fixtures.dart';
import 'package:shop_me/demo/gateway.dart';
import 'package:shop_me/shared/ui.dart';

class Memory implements Storage {
  Json? data;
  @override
  Future<Json?> load() async => data;
  @override
  Future<void> write(Json data) async {
    this.data = data;
  }
}

Store demo({Memory? disk, DateTime Function()? clock, DemoGateway? gateway}) =>
    Store(
      disk ?? Memory(),
      DemoCatalogue(),
      gateway ?? DemoGateway(),
      clock: clock ?? () => DateTime(2026, 12, 26),
    );
void login(Store s, [String phone = '9876543210']) {
  s.send(phone, 'login');
  s.verify(s.challenge!.id, '123456', 'login');
}

void address(Store s, [String pin = '400001']) => s.address({
  'PIN': pin,
  'Type': 'Home',
  'Recipient': 'Demo shopper',
  'House and street': '12 Sample Lane',
  'City': 'Mumbai',
  'State': 'Maharashtra',
  'Mobile': '9876543210',
});
Sku item(Store s, String id) => s.product(id)!.variants.first;
