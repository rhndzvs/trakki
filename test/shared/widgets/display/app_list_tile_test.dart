import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/shared/widgets/display/app_icon.dart';
import 'package:trakki/shared/widgets/display/app_icons.dart';
import 'package:trakki/shared/widgets/display/app_list_tile.dart';

import '../widget_harness.dart';

void main() {
  testWidgets('shows leading, title, subtitle, and trailing', (tester) async {
    await pumpInApp(
      tester,
      const AppListTile(
        leading: AppIcon(AppIcons.coins),
        title: 'Currency',
        subtitle: 'PHP · ₱',
        trailing: AppIcon(AppIcons.caretRight),
      ),
    );
    expect(find.text('Currency'), findsOneWidget);
    expect(find.text('PHP · ₱'), findsOneWidget);
    expect(find.byIcon(AppIcons.coins), findsOneWidget);
    expect(find.byIcon(AppIcons.caretRight), findsOneWidget);
  });

  testWidgets('is at least 56 dp tall and reports taps', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppListTile(title: 'Categories', onTap: () => taps++),
    );
    expect(
      tester.getSize(find.byType(AppListTile)).height,
      greaterThanOrEqualTo(56),
    );
    await tester.tap(find.text('Categories'));
    expect(taps, 1);
  });

  testWidgets('reserveSubtitle keeps the height while there is no subtitle', (
    tester,
  ) async {
    // At normal text both rows fit in the 56 dp minimum. Large text makes
    // the subtitle line count.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    Future<double> height({String? subtitle, bool reserve = false}) async {
      await pumpInApp(
        tester,
        AppListTile(
          title: 'Categories',
          subtitle: subtitle,
          reserveSubtitle: reserve,
        ),
      );
      return tester.getSize(find.byType(AppListTile)).height;
    }

    final full = await height(subtitle: '4 active', reserve: true);
    expect(await height(reserve: true), full);
    // Off by default: a row that never has a subtitle stays compact.
    expect(await height(), lessThan(full));
  });

  testWidgets('long text ends with an ellipsis', (tester) async {
    await pumpInApp(
      tester,
      SizedBox(
        width: 200,
        child: AppListTile(title: 'Long ' * 30, subtitle: 'Sub ' * 30),
      ),
    );
    expect(tester.takeException(), isNull);
    final title = tester.widget<Text>(find.textContaining('Long'));
    expect(title.overflow, TextOverflow.ellipsis);
    expect(title.maxLines, 1);
  });

  testWidgets('titleMaxLines lets a long title wrap', (tester) async {
    Future<double> height(int lines) async {
      await pumpInApp(
        tester,
        SizedBox(
          width: 200,
          child: AppListTile(title: 'Long ' * 30, titleMaxLines: lines),
        ),
      );
      expect(tester.takeException(), isNull);
      return tester.getSize(find.byType(AppListTile)).height;
    }

    expect(await height(3), greaterThan(await height(1)));
  });
}
