import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trakki/app/theme/app_spacing.dart';
import 'package:trakki/app/theme/app_theme.dart';
import 'package:trakki/shared/widgets/navigation/app_bottom_sheet.dart';

void main() {
  Future<void> openSheet(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppBottomSheet.show<void>(
                context: context,
                title: 'Wants',
                child: child,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a title, the content, and a drag handle', (tester) async {
    await openSheet(tester, const Text('Body'));

    expect(find.text('Wants'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
    expect(sheet.showDragHandle, isTrue);
  });

  testWidgets('uses the theme: surface1, radiusLg, no shadow', (tester) async {
    await openSheet(tester, const Text('Body'));

    final theme = Theme.of(tester.element(find.text('Body'))).bottomSheetTheme;
    expect(theme.modalBackgroundColor, isNotNull);
    expect(theme.modalElevation, 0);
    expect(
      theme.shape,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
    );
  });

  testWidgets('scrolls tall content instead of overflowing', (tester) async {
    await openSheet(
      tester,
      Column(children: [for (var i = 0; i < 40; i++) Text('Row $i')]),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('dragging down closes it', (tester) async {
    await openSheet(tester, const Text('Body'));

    await tester.drag(find.text('Wants'), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Body'), findsNothing);
  });

  testWidgets('a footer stays pinned below tall scrolling content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppBottomSheet.showBody<void>(
                context: context,
                builder: (_) => AppSheetBody(
                  title: 'Add expense',
                  footer: const Text('Save'),
                  child: Column(
                    children: [for (var i = 0; i < 60; i++) Text('Row $i')],
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final screen = tester.getRect(find.byType(Scaffold).first);
    final save = tester.getRect(find.text('Save'));
    expect(save.bottom, lessThanOrEqualTo(screen.bottom));
    // The rows scroll behind it; the last one is not built on screen yet.
    expect(find.text('Row 59').hitTestable(), findsNothing);
  });
}
