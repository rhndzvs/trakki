import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/inputs/profile_name_field.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('reports typing, and shows an error only when too long', (
    tester,
  ) async {
    var name = '';
    await pumpInApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => ProfileNameField(
          label: 'Name',
          value: name,
          onChanged: (text) => setState(() => name = text),
        ),
      ),
    );
    expect(find.text(ProfileNameField.tooLongMessage), findsNothing);

    await tester.enterText(find.byType(TextField), 'x' * 31);
    await tester.pump();
    expect(name, 'x' * 31);
    expect(find.text(ProfileNameField.tooLongMessage), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'x' * 30);
    await tester.pumpAndSettle();
    expect(find.text(ProfileNameField.tooLongMessage), findsNothing);

    // Empty is fine: the name is optional.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text(ProfileNameField.tooLongMessage), findsNothing);
  });
}
