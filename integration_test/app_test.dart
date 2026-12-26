import 'package:integration_test/integration_test.dart';
import '../test/flows.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  runFlows(device: true);
}
