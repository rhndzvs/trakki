import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_elevation.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/shared/widgets/navigation/app_scaffold.dart';

/// A phone with a 24 dp status bar and a 16 dp gesture bar.
Future<void> _pumpWithInsets(WidgetTester tester, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24, bottom: 16),
              viewPadding: const EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: child,
          ),
        ),
      ),
    );

void main() {
  testWidgets('keeps the body clear of the status and navigation bars', (
    tester,
  ) async {
    await _pumpWithInsets(
      tester,
      const AppScaffold(body: SizedBox.expand(key: Key('body'))),
    );

    final screen = tester.getRect(find.byType(Scaffold));
    final body = tester.getRect(find.byKey(const Key('body')));
    expect(body.top, screen.top + 24);
    expect(body.bottom, screen.bottom - 16);
  });

  testWidgets('shows a title and uses the screen background', (tester) async {
    await _pumpWithInsets(
      tester,
      const AppScaffold(title: 'Budget', body: SizedBox()),
    );

    expect(find.text('Budget'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppElevation.level0);
  });

  testWidgets('pads the body sides by the screen padding', (tester) async {
    await _pumpWithInsets(
      tester,
      const AppScaffold(body: SizedBox.expand(key: Key('body'))),
    );

    final screen = tester.getRect(find.byType(Scaffold));
    final body = tester.getRect(find.byKey(const Key('body')));
    expect(body.left, screen.left + AppSpacing.screenPadding);
    expect(body.right, screen.right - AppSpacing.screenPadding);
  });

  group('contentBottomPadding', () {
    double? found;
    final probe = Builder(
      builder: (context) {
        found = AppScaffold.contentBottomPadding(context);
        return const SizedBox();
      },
    );

    setUp(() => found = null);

    testWidgets('gives the Add button clearance under a scaffold with it, '
        'also to a screen nested inside', (tester) async {
      await _pumpWithInsets(
        tester,
        AppScaffold(
          padding: EdgeInsets.zero,
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            child: const SizedBox(),
          ),
          body: AppScaffold(body: probe),
        ),
      );
      expect(found, AppSpacing.addButtonClearance);
    });

    testWidgets('is 0 without an Add button', (tester) async {
      await _pumpWithInsets(tester, AppScaffold(body: probe));
      expect(found, 0);
    });
  });
}
