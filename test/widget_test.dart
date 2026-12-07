import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:background_service_demo/main.dart';

void main() {
  testWidgets('Prikaz korisničkog sučelja', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(statusChecker: () async => false)),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pozadinski servisi'), findsOneWidget);
    expect(find.text('Status: Servis nije aktivan'), findsOneWidget);
    expect(find.text('Broj izvršavanja: 0'), findsOneWidget);
    expect(find.text('Pokreni servis'), findsOneWidget);
    expect(find.text('Provjeri status'), findsOneWidget);
    expect(find.text('Zaustavi servis'), findsOneWidget);
    expect(find.text('Posljednja poruka: —'), findsOneWidget);
    expect(find.text('Provjeri poruke'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNWidgets(4));
  });
}
