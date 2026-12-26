import 'dart:convert';

import 'package:trakki/domain/backup/backup_document.dart';

/// Raw backup files for parser tests. Each call returns a fresh map, so a
/// test can break one field and encode it.

const String _t = '2026-11-03T09:00:00.000Z';

JsonMap _base(String id) => {'id': id, 'created_at': _t, 'updated_at': _t};

JsonMap settingsRow({String id = 'settings-1'}) => {
  ..._base(id),
  'currency_code': 'PHP',
  'period_start_day': 3,
  'onboarding_done': true,
  'profile_name': 'Ana',
  'theme_mode': 'dark',
};

JsonMap sourceRow({String id = 'src-1'}) => {
  ..._base(id),
  'name': 'Internship',
  'pay_model': 'per_day',
  'amount_minor': 70000,
  'archived': false,
  'starts_in_period': '2026-11',
  'ends_in_period': null,
  'payday_first': 15,
  'payday_second': 30,
  'account_id': 'ac-1',
  'paydays_from': '2026-11-03',
};

JsonMap answerRow({String id = 'pa-1', String payday = '2026-11-30'}) => {
  ..._base(id),
  'income_source_id': 'src-1',
  'payday': payday,
  'hidden_on': '2026-11-20',
  'skipped': false,
};

JsonMap periodIncomeRow({String id = 'pi-1', String sourceId = 'src-1'}) => {
  ..._base(id),
  'period_key': '2026-11',
  'income_source_id': sourceId,
  'amount_minor': 70000,
  'units': 20,
  'paydays': null,
};

JsonMap categoryRow({
  String id = 'cat-1',
  String name = 'Wants',
  String kind = 'spending',
}) => {
  ..._base(id),
  'name': name,
  'kind': kind,
  'icon_key': 'shoppingBag',
  'color_key': 'lilac',
  'sort_order': 0,
  'archived': false,
};

JsonMap budgetRow({String id = 'pb-1'}) => {
  ..._base(id),
  'period_key': '2026-11',
  'add_unallocated_to_savings': true,
};

JsonMap allocationRow({String id = 'al-1', String categoryId = 'cat-1'}) => {
  ..._base(id),
  'period_key': '2026-11',
  'category_id': categoryId,
  'mode': 'percent',
  'value': 2000,
};

JsonMap accountRow({String id = 'ac-1'}) => {
  ..._base(id),
  'name': 'GCash',
  'icon_key': 'deviceMobile',
  'opening_amount_minor': 500000,
  'archived': false,
};

JsonMap correctionRow({String id = 'co-1'}) => {
  ..._base(id),
  'account_id': 'ac-1',
  'amount_minor': -1500,
  'occurred_on': '2026-11-07',
};

JsonMap expenseRow({String id = 'tx-1', String? categoryId = 'cat-1'}) => {
  ..._base(id),
  'type': 'expense',
  'amount_minor': 25000,
  'category_id': categoryId,
  'income_source_id': null,
  'occurred_on': '2026-11-05',
  'note': 'Lunch',
  'account_id': 'ac-1',
  'payday': null,
};

/// Received pay: Nov 15's, a few days early.
JsonMap incomeRow({String id = 'tx-2'}) => {
  ..._base(id),
  'type': 'income',
  'amount_minor': 100000,
  'category_id': null,
  'income_source_id': 'src-1',
  'occurred_on': '2026-11-06',
  'note': null,
  'account_id': null,
  'payday': '2026-11-15',
};

JsonMap transferRow({String id = 'tr-1'}) => {
  ..._base(id),
  'from_account_id': 'ac-1',
  'to_account_id': 'ac-2',
  'amount_minor': 20000,
  'occurred_on': '2026-11-08',
};

JsonMap _file(Map<String, List<JsonMap>> tables) => {
  'format': 'trakki-backup',
  'formatVersion': 1,
  'schemaVersion': 7,
  'appVersion': '1.0.0+1',
  'exportedAt': '2026-11-20T12:00:00.000Z',
  'tables': tables,
};

/// Settings only, every other table empty: a valid file.
JsonMap minimalFile() => _file({
  'app_settings': [settingsRow()],
  'income_sources': [],
  'period_income': [],
  'categories': [],
  'period_budgets': [],
  'allocations': [],
  'accounts': [],
  'account_corrections': [],
  'transactions': [],
  'transfers': [],
  'payday_answers': [],
});

/// A row in every table, with every reference in place: a valid file.
JsonMap fullFile() => _file({
  'app_settings': [settingsRow()],
  'income_sources': [sourceRow()],
  'period_income': [periodIncomeRow()],
  'categories': [categoryRow()],
  'period_budgets': [budgetRow()],
  'allocations': [allocationRow()],
  'accounts': [accountRow(), accountRow(id: 'ac-2')],
  'account_corrections': [correctionRow()],
  'transactions': [expenseRow(), incomeRow()],
  'transfers': [transferRow()],
  'payday_answers': [answerRow()],
});

/// The rows of [table] in a file, to change in place.
List<JsonMap> rowsIn(JsonMap file, String table) =>
    ((file['tables']! as JsonMap)[table]! as List).cast<JsonMap>();

String encode(JsonMap file) => jsonEncode(file);
