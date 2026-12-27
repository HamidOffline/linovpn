import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linovpn_client/app.dart';
import 'package:linovpn_client/screens/home_screen.dart';

void main() {
  testWidgets('renders the Persian LinoVPN dashboard', (tester) async {
    await tester.pumpWidget(const LinoVpnApp());
    expect(find.text('LinoVPN'), findsOneWidget);
    expect(find.text('وضعیت اتصال'), findsOneWidget);
    expect(find.text('اتصال هوشمند و امن'), findsOneWidget);
  });

  testWidgets('shows measured latency for the selected server', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(
        onConnect: () {},
        onDisconnect: () {},
        onSmartConnect: () {},
        connected: false,
        testing: false,
        busy: false,
        serverCount: 3,
        selectedServer: 'Test node',
        selectedDelay: 42,
      ),
    ));
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('42 ms'), findsOneWidget);
  });
}
