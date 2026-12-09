import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/core/widgets/status_badge.dart';

void main() {
  testWidgets('pairs each tone with an icon and text', (tester) async {
    for (final (tone, icon) in [
      (BadgeTone.success, Icons.check_circle),
      (BadgeTone.warning, Icons.warning_amber_rounded),
      (BadgeTone.error, Icons.error),
      (BadgeTone.neutral, Icons.info_outline),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge(tone: tone, label: 'Label'),
          ),
        ),
      );
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.text('Label'), findsOneWidget);
    }
  });
}
