import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_colors.dart';
import 'package:trakki/app/theme/app_elevation.dart';
import 'package:trakki/app/theme/app_gradients.dart';
import 'package:trakki/app/theme/app_palette.dart';
import 'package:trakki/app/theme/app_spacing.dart';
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

BorderSide _outline(WidgetTester tester) =>
    (_cardMaterial(tester).shape! as RoundedRectangleBorder).side;

void main() {
  testWidgets('renders its child on a level 1 surface with no shadow', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const AppCard(child: Text('Hello'))));

    expect(find.text('Hello'), findsOneWidget);
    final material = _cardMaterial(tester);
    expect(material.color, AppColors.surface1);
    expect(material.elevation, 0);
    expect(material.shadowColor, Colors.transparent);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('a plain card has a thin outline that takes no room', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const AppCard(
          padding: EdgeInsets.zero,
          child: SizedBox(width: 100, height: 60),
        ),
      ),
    );

    expect(
      _outline(tester),
      const BorderSide(color: AppColors.outline, width: AppStroke.hairline),
    );
    expect(tester.getSize(find.byType(AppCard)), const Size(100, 60));
  });

  testWidgets('plain and prominent cards both have 20 dp corners', (
    tester,
  ) async {
    for (final prominent in [false, true]) {
      await tester.pumpWidget(
        _wrap(AppCard(prominent: prominent, child: const Text('Card'))),
      );
      expect(
        (_cardMaterial(tester).shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(20),
      );
    }
  });

  testWidgets('level two uses the nested surface color', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppCard(level: AppSurfaceLevel.two, child: Text('Inner'))),
    );

    expect(_cardMaterial(tester).color, AppColors.surface2);
    expect(_outline(tester), BorderSide.none);
  });

  testWidgets('selected uses the primary container color', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppCard(selected: true, child: Text('Picked'))),
    );

    expect(_cardMaterial(tester).color, AppColors.primaryContainer);
    expect(_outline(tester), BorderSide.none);
  });

  testWidgets('prominent has the gradient, with no shadow or outline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const AppCard(prominent: true, child: Text('Main'))),
    );

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration == const BoxDecoration(gradient: AppGradients.base),
      ),
      findsOneWidget,
    );
    expect(_cardMaterial(tester).elevation, 0);
    expect(_outline(tester), BorderSide.none);
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(AppCard(onTap: () => taps++, child: const Text('Tap me'))),
    );

    await tester.tap(find.text('Tap me'));
    expect(taps, 1);
  });

  testWidgets('a prominent card can be tapped, with the pressed look above '
      'the gradient, and its parts can still be read', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        AppCard(
          prominent: true,
          onTap: () => taps++,
          semanticLabel: 'Open',
          child: const Text('Main'),
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.text('Main')));
    expect(taps, 1);
    // Not an ancestor of the content: it is drawn after it, on top.
    final ink = find.byType(InkWell);
    expect(find.descendant(of: ink, matching: find.text('Main')), findsNothing);
    expect(tester.getSize(ink), tester.getSize(find.byType(AppCard)));
    expect(
      tester.widget<InkWell>(ink).highlightColor,
      AppPalette.light.pressedOverlayOnPrimary,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Open')),
      isSemantics(label: 'Open', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('Main'), findsOneWidget);
    semantics.dispose();
  });
}
