// Test data for plan_backup_codec_test.dart.

/// Ways to break a valid format 2 backup, one value each. Every one must be
/// rejected as invalid data.
final invalidBackups = <String, void Function(Map<String, dynamic> j, Ids ids)>{
  'no plan': (j, _) => j.remove('plan'),
  'plan is a list': (j, _) => j['plan'] = [],
  'plan id is not a UUID': (j, _) => j['plan']['id'] = 'plan-1',
  'plan id in upper case': (j, _) =>
      j['plan']['id'] = 'ABCDEF00-0000-4000-8000-000000000001',
  'blank plan name': (j, _) => j['plan']['name'] = '  ',
  'plan name over 40': (j, _) => j['plan']['name'] = 'x' * 41,
  'plan name is a number': (j, _) => j['plan']['name'] = 7,
  'impossible start date': (j, _) => j['plan']['startDate'] = '2026-02-30',
  'start date in another format': (j, _) =>
      j['plan']['startDate'] = '2026/11/03',
  'end before start': (j, _) => j['plan']['endDate'] = '2026-10-01',
  'unknown income mode': (j, _) => j['plan']['incomeMode'] = 'weekly',
  'negative money': (j, _) => j['plan']['defaultMonthlyIncome'] = -1,
  'fractional money': (j, _) => j['plan']['defaultMonthlyIncome'] = 1.5,
  'money as text': (j, _) => j['plan']['defaultMonthlyIncome'] = '2000000',
  'absurd money': (j, _) => j['plan']['defaultMonthlyIncome'] = 1000000000000,
  'negative timestamp': (j, _) => j['plan']['createdAt'] = -5,
  'updated before created': (j, _) =>
      j['plan']['updatedAt'] = (j['plan']['createdAt'] as int) - 1,
  'missing timestamp': (j, _) => j['plan'].remove('updatedAt'),
  'categories missing': (j, _) => j.remove('categories'),
  'category is not an object': (j, _) => (j['categories'] as List)[0] = 'Food',
  'unknown kind': (j, ids) => ids.category(j, 'Food')['kind'] = 'other',
  'per-day without a cap': (j, ids) =>
      ids.category(j, 'Commute')['monthlyCap'] = null,
  'fixed amount without an amount': (j, ids) =>
      ids.category(j, 'Rent & Bills')['defaultAmount'] = null,
  'percentage over 100': (j, ids) =>
      ids.category(j, 'Food')['defaultPct'] = 10001,
  'value of another kind': (j, ids) =>
      ids.category(j, 'Food')['defaultAmount'] = 100,
  'blank category name': (j, ids) => ids.category(j, 'Food')['name'] = '',
  'category name over 24': (j, ids) =>
      ids.category(j, 'Food')['name'] = 'x' * 25,
  'duplicate name': (j, ids) => ids.category(j, 'Food')['name'] = 'family',
  'duplicate color': (j, ids) =>
      ids.category(j, 'Food')['color'] = ids.category(j, 'Family')['color'],
  'malformed color': (j, ids) => ids.category(j, 'Food')['color'] = 'Sky Blue!',
  'malformed icon': (j, ids) => ids.category(j, 'Food')['icon'] = '../icon',
  'duplicate position': (j, ids) => ids.category(j, 'Food')['position'] = ids
      .category(j, 'Family')['position'],
  'negative position': (j, ids) => ids.category(j, 'Food')['position'] = -1,
  'no Savings': (j, ids) => ids.category(j, 'Savings')['kind'] = 'percent',
  'two Savings': (j, ids) => ids.category(j, 'Food')['kind'] = 'savings',
  'Savings archived': (j, ids) =>
      ids.category(j, 'Savings')['archivedFrom'] = '2027-01',
  'bad archive month': (j, ids) =>
      ids.category(j, 'Food')['archivedFrom'] = '2026-13',
  'fewer than 2 in use': (j, ids) {
    for (final c in j['categories'] as List) {
      if (c['kind'] != 'savings') c['archivedFrom'] = '2026-12';
    }
  },
  'duplicate id': (j, ids) => ids.category(j, 'Food')['id'] = j['plan']['id'],
  'months missing': (j, _) => j.remove('months'),
  'month is not an object': (j, _) => (j['months'] as List)[0] = 3,
  'month 13': (j, _) => j['months'][0]['month'] = 13,
  'year 1999': (j, _) => j['months'][0]['year'] = 1999,
  'same month twice': (j, _) => j['months'][1]['month'] = 11,
  'workdays over the days in the month': (j, _) =>
      j['months'][0]['workdays'] = 31,
  'negative month income': (j, _) => j['months'][0]['monthlyIncome'] = -100,
  'input for an unknown category': (j, ids) =>
      ids.input(j, 0, 'Food')['categoryId'] =
          '00000000-0000-4000-8000-999999999999',
  'input repeats a category': (j, ids) =>
      ids.input(j, 0, 'Food')['categoryId'] = ids.category(j, 'Family')['id'],
  'input values do not fit the kind': (j, ids) =>
      ids.input(j, 0, 'Rent & Bills')['pct'] = 100,
  'input percentage over 100': (j, ids) =>
      ids.input(j, 0, 'Food')['pct'] = 20000,
  'days over the days in the month': (j, ids) =>
      ids.input(j, 0, 'Commute')['days'] = 31,
  'month without Savings': (j, ids) =>
      (j['months'][0]['categories'] as List).remove(ids.input(j, 0, 'Savings')),
  'entries missing': (j, _) => j['months'][0].remove('entries'),
  'entry amount 0': (j, _) => j['months'][0]['entries'][0]['amount'] = 0,
  'fractional entry amount': (j, _) =>
      j['months'][0]['entries'][0]['amount'] = 10.5,
  'entry outside its month': (j, _) =>
      j['months'][0]['entries'][0]['date'] = '2026-12-01',
  'entry note over 80': (j, _) =>
      j['months'][0]['entries'][0]['note'] = 'x' * 81,
  'entry note missing': (j, _) => j['months'][0]['entries'][0].remove('note'),
  'entry in a per-day category': (j, ids) =>
      j['months'][0]['entries'][0]['categoryId'] = ids.category(
        j,
        'Commute',
      )['id'],
  'entry in a category not in its month': (j, ids) {
    final entry = j['months'][0]['entries'][1]; // Wants, Nov
    (j['months'][1]['entries'] as List).add(entry..['date'] = '2026-12-05');
    (j['months'][0]['entries'] as List).remove(entry);
  },
};

/// Finds parts of a decoded backup by category name.
class Ids {
  const Ids();

  Map<String, dynamic> category(Map<String, dynamic> j, String name) =>
      (j['categories'] as List).cast<Map<String, dynamic>>().firstWhere(
        (c) => c['name'] == name,
      );

  Map<String, dynamic> input(Map<String, dynamic> j, int month, String name) {
    final id = category(j, name)['id'];
    return (j['months'][month]['categories'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((i) => i['categoryId'] == id);
  }
}
