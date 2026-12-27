import 'package:flutter_test/flutter_test.dart';
import 'package:linovpn_client/app.dart';

void main() {
  testWidgets('renders the Persian LinoVPN dashboard', (tester) async {
    await tester.pumpWidget(const LinoVpnApp());
    expect(find.text('LinoVPN'), findsOneWidget);
    expect(find.text('وضعیت اتصال'), findsOneWidget);
    expect(find.text('اتصال هوشمند و امن'), findsOneWidget);
  });
}
