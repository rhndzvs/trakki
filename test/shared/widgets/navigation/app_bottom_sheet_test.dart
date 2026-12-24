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

  testWidgets('opens above a nested navigator and returns its value', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: TextButton(
            onPressed: () {},
            child: const Text('Tab bar'),
          ),
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) => TextButton(
                onPressed: () async =>
                    result = await AppBottomSheet.showBody<String>(
                      context: context,
                      builder: (context) => AppSheetBody(
                        title: 'Sheet',
                        child: TextButton(
                          onPressed: () =>
                              AppBottomSheet.close(context, 'picked'),
                          child: const Text('Pick'),
                        ),
                      ),
                    ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Tab bar').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Tab bar').hitTestable(), findsNothing);

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
    expect(result, 'picked');
    expect(find.text('Tab bar').hitTestable(), findsOneWidget);
  });

  testWidgets('the footer clears the system navigation area, then the '
      'keyboard, never both', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppBottomSheet.showBody<void>(
                context: context,
                builder: (_) => const AppSheetBody(
                  title: 'Sheet',
                  footer: SizedBox(key: ValueKey('footer'), height: 48),
                  child: Text('Body'),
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
    double footerBottom() =>
        tester.getRect(find.byKey(const ValueKey('footer'))).bottom;
    expect(footerBottom(), 800 - 48 - AppSpacing.lg);

    // As on a phone: the keyboard covers the navigation area, so Android
    // reports no padding there.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    tester.view.padding = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(footerBottom(), 800 - 300 - AppSpacing.lg);
  });

  testWidgets('a late close never closes the screen behind the sheet', (
    tester,
  ) async {
    late BuildContext sheetContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: TextButton(
                    onPressed: () => AppBottomSheet.showBody<String>(
                      context: context,
                      builder: (context) {
                        sheetContext = context;
                        return const AppSheetBody(
                          title: 'Sheet',
                          child: Text('Body'),
                        );
                      },
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
            child: const Text('Next screen'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Next screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // The user dismisses it, and the save finishes while it slides away.
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(sheetContext.mounted, isTrue);
    AppBottomSheet.close(sheetContext, 'saved');
    await tester.pumpAndSettle();

    expect(find.text('Sheet'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });
}
