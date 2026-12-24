import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_elevation.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/shared/widgets/cards/app_card.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

Material _cardMaterial(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(AppCard), matching: find.byType(Material))
      .first,
);

void main() {
  testWidgets('renders its child on a level 1 surface with no shadow', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const AppCard(child: Text('Hello'))));

    expect(find.text('Hello'), findsOneWidget);
    final material = _cardMaterial(tester);
    expect(material.color, AppElevation.level1);
    expect(material.elevation, 0);
    expect(material.shadowColor, Colors.transparent);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('level two uses the nested surface color', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppCard(level: AppSurfaceLevel.two, child: Text('Inner'))),
    );

    expect(_cardMaterial(tester).color, AppElevation.level2);
  });

  testWidgets('selected uses the primary container color', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppCard(selected: true, child: Text('Picked'))),
    );

    expect(_cardMaterial(tester).color, AppColors.primaryContainer);
  });

  testWidgets('prominent is solid primary, still with no shadow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const AppCard(prominent: true, child: Text('Main'))),
    );

    final material = _cardMaterial(tester);
    expect(material.color, AppColors.primary);
    expect(material.elevation, 0);
    expect(material.shape, isNull);
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(AppCard(onTap: () => taps++, child: const Text('Tap me'))),
    );

    await tester.tap(find.text('Tap me'));
    expect(taps, 1);
  });
}
