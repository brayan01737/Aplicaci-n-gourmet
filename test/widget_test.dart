import 'package:flutter_test/flutter_test.dart';
import 'package:gourmet_mobil/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GourmetApp());
    expect(find.text('Gourmet POS'), findsOneWidget);
  });
}
