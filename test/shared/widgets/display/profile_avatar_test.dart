import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/profile_avatar.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows the first letter as a capital', (tester) async {
    await pumpInApp(tester, ProfileAvatar(name: ' ana', onTap: () {}));
    expect(find.text('A'), findsOneWidget);
    expect(find.byIcon(AppIcons.user), findsNothing);
  });

  testWidgets('keeps an accented letter or an emoji whole', (tester) async {
    for (final (name, first) in [
      ('e\u0301lan', 'E\u0301'),
      ('👩‍🎓 Ana', '👩‍🎓'),
    ]) {
      await pumpInApp(tester, ProfileAvatar(name: name, onTap: () {}));
      expect(find.text(first), findsOneWidget);
    }
  });

  testWidgets('shows a person icon without a name', (tester) async {
    for (final name in [null, '', '  ']) {
      await pumpInApp(tester, ProfileAvatar(name: name, onTap: () {}));
      expect(find.byIcon(AppIcons.user), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    }
  });

  /// The drawn circle, inside the larger touch target.
  final circle = find.descendant(
    of: find.byType(ProfileAvatar),
    matching: find.byType(Material),
  );

  testWidgets('is a labelled 40 dp grey circle in a 48 dp button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpInApp(tester, ProfileAvatar(name: 'Ana', onTap: () => taps++));

    await tester.tap(find.byType(ProfileAvatar));
    expect(taps, 1);
    final target = tester.getRect(find.byType(ProfileAvatar));
    expect(target.size, const Size(48, 48));
    expect(tester.getSize(circle), const Size(40, 40));
    expect(tester.widget<Material>(circle).color, AppColors.surface2);
    // Beside the circle, still inside the target.
    await tester.tapAt(target.centerLeft + const Offset(2, 0));
    expect(taps, 2);
    expect(
      tester.getSemantics(find.byType(ProfileAvatar)),
      isSemantics(
        label: 'Profile and settings',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('stays 40 dp at 2x text, with the letter inside', (tester) async {
    await pumpInApp(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: ProfileAvatar(name: 'Wen', onTap: () {}),
      ),
    );
    final area = tester.getRect(circle);
    final letter = tester.getRect(find.text('W'));
    expect(area.size, const Size(40, 40));
    expect(area.contains(letter.topLeft), isTrue);
    expect(area.contains(letter.bottomRight), isTrue);
  });
}
