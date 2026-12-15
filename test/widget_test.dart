import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/app/app.dart';

void main() {
  testWidgets('app boots and shows the placeholder screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TrakkiApp()));
    await tester.pumpAndSettle();

    expect(find.text('Trakki'), findsOneWidget);
    expect(find.text('₱1,760.00'), findsOneWidget);
  });
}
