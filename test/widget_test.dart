import 'package:flutter_test/flutter_test.dart';
import 'package:servicexpress/app.dart';

void main() {
  testWidgets('App loads dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const ServicexpressApp());
    expect(find.text('Servicexpress'), findsWidgets);
  });
}
