import 'package:flutter_test/flutter_test.dart';
import 'package:trakki/data/database/app_database.dart';
import 'package:trakki/data/drift_transaction_runner.dart';
import 'package:trakki/data/repositories/local_category_repository.dart';
import 'package:trakki/domain/models/category.dart';
import 'package:trakki/domain/usecases/category_actions.dart';
import 'package:trakki/domain/validators/category_validator.dart';
import 'package:uuid/uuid.dart';

import '../test_harness.dart';

void main() {
  late AppDatabase db;
  late LocalCategoryRepository categories;
  late CategoryActions actions;

  setUp(() {
    db = openTestDatabase();
    final clock = FakeClock();
    categories = LocalCategoryRepository(
      db,
      clock: clock.call,
      uuid: const Uuid(),
    );
    actions = CategoryActions(
      transactions: DriftTransactionRunner(db),
      categories: categories,
    );
  });

  tearDown(() => db.close());

  CategoryDraft spending(String name) => CategoryDraft(
    name: name,
    kind: CategoryKind.spending,
    iconKey: 'wallet',
    colorKey: 'pink',
  );

  const commute = CategoryDraft(
    name: ' Commute ',
    kind: CategoryKind.spending,
    iconKey: 'bus',
    colorKey: 'sky',
  );

  Matcher refused(CategoryValidationError error) => throwsA(
    isA<CategoryValidationException>().having((e) => e.error, 'error', error),
  );

  Future<List<String>> activeNames() async => [
    for (final c in await categories.watchActive().first) c.name,
  ];

  group('add', () {
    test('trims, and goes to the end', () async {
      await actions.add(spending('Wants'));
      final added = await actions.add(commute);
      expect(added.name, 'Commute');
      expect(added.sortOrder, 1);
    });

    test('a broken rule writes nothing', () async {
      await expectLater(
        actions.add(spending('')),
        refused(CategoryValidationError.nameEmpty),
      );
      await expectLater(
        actions.add(spending('a' * 31)),
        refused(CategoryValidationError.nameTooLong),
      );
      expect(await categories.watchAll().first, isEmpty);
    });
  });

  group('edit', () {
    test('changes name, icon, and color', () async {
      final c = await actions.add(commute);
      await actions.edit(
        c.id,
        const CategoryDraft(
          name: 'Transport',
          kind: CategoryKind.spending,
          iconKey: 'car',
          colorKey: 'teal',
        ),
      );
      final edited = (await categories.getById(c.id))!;
      expect(edited.name, 'Transport');
      expect(edited.iconKey, 'car');
      expect(edited.colorKey, 'teal');
      expect(edited.kind, CategoryKind.spending);
    });

    test('the kind cannot change, and nothing is written', () async {
      final c = await actions.add(spending('Wants'));
      await expectLater(
        actions.edit(
          c.id,
          const CategoryDraft(
            name: 'Renamed',
            kind: CategoryKind.savings,
            iconKey: 'wallet',
            colorKey: 'pink',
          ),
        ),
        refused(CategoryValidationError.kindChanged),
      );
      expect((await categories.getById(c.id))!.name, 'Wants');
    });
  });

  group('archive and restore', () {
    test('archive changes only the flag', () async {
      final a = await actions.add(spending('A'));
      await actions.archive(a.id);
      final archived = (await categories.getById(a.id))!;
      expect(archived.archived, isTrue);
      expect(archived.name, 'A');
      expect(archived.sortOrder, 0);
      expect(await activeNames(), isEmpty);
    });

    test('restore puts it at the end of the active list', () async {
      final a = await actions.add(spending('A'));
      await actions.add(spending('B'));
      await actions.add(spending('C'));
      await actions.archive(a.id);
      await actions.restore(a.id);
      expect(await activeNames(), ['B', 'C', 'A']);
    });
  });

  group('reorder', () {
    test('rewrites sort order 0 to n−1', () async {
      final a = await actions.add(spending('A'));
      final b = await actions.add(spending('B'));
      final c = await actions.add(spending('C'));
      await actions.reorder([c.id, a.id, b.id]);
      final all = await categories.watchActive().first;
      expect([for (final x in all) x.name], ['C', 'A', 'B']);
      expect([for (final x in all) x.sortOrder], [0, 1, 2]);
    });

    test('a list that is not exactly the active ids changes nothing', () async {
      final a = await actions.add(spending('A'));
      final b = await actions.add(spending('B'));
      final archived = await actions.add(spending('Old'));
      await actions.archive(archived.id);

      for (final wrong in [
        [b.id], // missing one
        [b.id, a.id, a.id], // duplicate
        [b.id, a.id, archived.id], // an archived one
        [b.id, a.id, 'nope'], // unknown
      ]) {
        await expectLater(
          actions.reorder(wrong),
          refused(CategoryValidationError.orderMismatch),
        );
      }
      expect(await activeNames(), ['A', 'B']);
    });
  });
}
