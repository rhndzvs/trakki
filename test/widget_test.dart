import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app.dart';

void main() {
  testWidgets('app starts and shows the Trakki title', (tester) async {
    await tester.pumpWidget(const TrakkiApp());
    expect(find.text('Trakki'), findsOneWidget);
  });
}
