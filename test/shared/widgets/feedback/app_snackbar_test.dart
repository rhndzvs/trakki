import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/feedback/app_snackbar.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the message', (tester) async {
    await pumpInApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => AppSnackbar.show(context, 'Saved'),
          child: const Text('Go'),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pump();

    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('showOn uses a messenger looked up earlier', (tester) async {
    await pumpInApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);
            AppSnackbar.showOn(messenger, 'First');
            AppSnackbar.showOn(messenger, 'Restored');
          },
          child: const Text('Go'),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    // The newer message replaces the one before.
    expect(find.text('Restored'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });
}
