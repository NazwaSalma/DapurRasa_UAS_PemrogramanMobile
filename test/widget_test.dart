import 'package:flutter_test/flutter_test.dart';
import 'package:dapur_rasa/main.dart';

void main() {
  testWidgets('App renders login page', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurRasaApp());
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
