import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';

import 'app_test_cleanup.dart';

/// Opens Settings the way a user does: the Home tab, then the profile
/// circle. Works from any screen inside the tab shell.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Home'),
    ),
  );
  await settleDatabase(tester);
  await tester.tap(find.byType(ProfileAvatar));
  await settleDatabase(tester);
}
