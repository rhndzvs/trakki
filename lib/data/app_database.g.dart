// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String>
  internshipStart = GeneratedColumn<String>(
    'internship_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DateTime>($SettingsTableTable.$converterinternshipStart);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> internshipEnd =
      GeneratedColumn<String>(
        'internship_end',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTableTable.$converterinternshipEnd);
  static const VerificationMeta _commuteRatePerDayMeta = const VerificationMeta(
    'commuteRatePerDay',
  );
  @override
  late final GeneratedColumn<int> commuteRatePerDay = GeneratedColumn<int>(
    'commute_rate_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxMonthlyCommuteBudgetMeta =
      const VerificationMeta('maxMonthlyCommuteBudget');
  @override
  late final GeneratedColumn<int> maxMonthlyCommuteBudget =
      GeneratedColumn<int>(
        'max_monthly_commute_budget',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _defaultDailyRateMeta = const VerificationMeta(
    'defaultDailyRate',
  );
  @override
  late final GeneratedColumn<int> defaultDailyRate = GeneratedColumn<int>(
    'default_daily_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultSavingsPctMeta = const VerificationMeta(
    'defaultSavingsPct',
  );
  @override
  late final GeneratedColumn<double> defaultSavingsPct =
      GeneratedColumn<double>(
        'default_savings_pct',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _defaultWantsPctMeta = const VerificationMeta(
    'defaultWantsPct',
  );
  @override
  late final GeneratedColumn<double> defaultWantsPct = GeneratedColumn<double>(
    'default_wants_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultFamilyPctMeta = const VerificationMeta(
    'defaultFamilyPct',
  );
  @override
  late final GeneratedColumn<double> defaultFamilyPct = GeneratedColumn<double>(
    'default_family_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    internshipStart,
    internshipEnd,
    commuteRatePerDay,
    maxMonthlyCommuteBudget,
    defaultDailyRate,
    defaultSavingsPct,
    defaultWantsPct,
    defaultFamilyPct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('commute_rate_per_day')) {
      context.handle(
        _commuteRatePerDayMeta,
        commuteRatePerDay.isAcceptableOrUnknown(
          data['commute_rate_per_day']!,
          _commuteRatePerDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commuteRatePerDayMeta);
    }
    if (data.containsKey('max_monthly_commute_budget')) {
      context.handle(
        _maxMonthlyCommuteBudgetMeta,
        maxMonthlyCommuteBudget.isAcceptableOrUnknown(
          data['max_monthly_commute_budget']!,
          _maxMonthlyCommuteBudgetMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxMonthlyCommuteBudgetMeta);
    }
    if (data.containsKey('default_daily_rate')) {
      context.handle(
        _defaultDailyRateMeta,
        defaultDailyRate.isAcceptableOrUnknown(
          data['default_daily_rate']!,
          _defaultDailyRateMeta,
        ),
      );
    }
    if (data.containsKey('default_savings_pct')) {
      context.handle(
        _defaultSavingsPctMeta,
        defaultSavingsPct.isAcceptableOrUnknown(
          data['default_savings_pct']!,
          _defaultSavingsPctMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultSavingsPctMeta);
    }
    if (data.containsKey('default_wants_pct')) {
      context.handle(
        _defaultWantsPctMeta,
        defaultWantsPct.isAcceptableOrUnknown(
          data['default_wants_pct']!,
          _defaultWantsPctMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultWantsPctMeta);
    }
    if (data.containsKey('default_family_pct')) {
      context.handle(
        _defaultFamilyPctMeta,
        defaultFamilyPct.isAcceptableOrUnknown(
          data['default_family_pct']!,
          _defaultFamilyPctMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultFamilyPctMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      internshipStart: $SettingsTableTable.$converterinternshipStart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}internship_start'],
        )!,
      ),
      internshipEnd: $SettingsTableTable.$converterinternshipEnd.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}internship_end'],
        )!,
      ),
      commuteRatePerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commute_rate_per_day'],
      )!,
      maxMonthlyCommuteBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_monthly_commute_budget'],
      )!,
      defaultDailyRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_daily_rate'],
      ),
      defaultSavingsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_savings_pct'],
      )!,
      defaultWantsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_wants_pct'],
      )!,
      defaultFamilyPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_family_pct'],
      )!,
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterinternshipStart =
      const DateOnlyConverter();
  static TypeConverter<DateTime, String> $converterinternshipEnd =
      const DateOnlyConverter();
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final DateTime internshipStart;
  final DateTime internshipEnd;
  final int commuteRatePerDay;
  final int maxMonthlyCommuteBudget;
  final int? defaultDailyRate;
  final double defaultSavingsPct;
  final double defaultWantsPct;
  final double defaultFamilyPct;
  const SettingsRow({
    required this.id,
    required this.internshipStart,
    required this.internshipEnd,
    required this.commuteRatePerDay,
    required this.maxMonthlyCommuteBudget,
    this.defaultDailyRate,
    required this.defaultSavingsPct,
    required this.defaultWantsPct,
    required this.defaultFamilyPct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['internship_start'] = Variable<String>(
        $SettingsTableTable.$converterinternshipStart.toSql(internshipStart),
      );
    }
    {
      map['internship_end'] = Variable<String>(
        $SettingsTableTable.$converterinternshipEnd.toSql(internshipEnd),
      );
    }
    map['commute_rate_per_day'] = Variable<int>(commuteRatePerDay);
    map['max_monthly_commute_budget'] = Variable<int>(maxMonthlyCommuteBudget);
    if (!nullToAbsent || defaultDailyRate != null) {
      map['default_daily_rate'] = Variable<int>(defaultDailyRate);
    }
    map['default_savings_pct'] = Variable<double>(defaultSavingsPct);
    map['default_wants_pct'] = Variable<double>(defaultWantsPct);
    map['default_family_pct'] = Variable<double>(defaultFamilyPct);
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      id: Value(id),
      internshipStart: Value(internshipStart),
      internshipEnd: Value(internshipEnd),
      commuteRatePerDay: Value(commuteRatePerDay),
      maxMonthlyCommuteBudget: Value(maxMonthlyCommuteBudget),
      defaultDailyRate: defaultDailyRate == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDailyRate),
      defaultSavingsPct: Value(defaultSavingsPct),
      defaultWantsPct: Value(defaultWantsPct),
      defaultFamilyPct: Value(defaultFamilyPct),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      internshipStart: serializer.fromJson<DateTime>(json['internshipStart']),
      internshipEnd: serializer.fromJson<DateTime>(json['internshipEnd']),
      commuteRatePerDay: serializer.fromJson<int>(json['commuteRatePerDay']),
      maxMonthlyCommuteBudget: serializer.fromJson<int>(
        json['maxMonthlyCommuteBudget'],
      ),
      defaultDailyRate: serializer.fromJson<int?>(json['defaultDailyRate']),
      defaultSavingsPct: serializer.fromJson<double>(json['defaultSavingsPct']),
      defaultWantsPct: serializer.fromJson<double>(json['defaultWantsPct']),
      defaultFamilyPct: serializer.fromJson<double>(json['defaultFamilyPct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'internshipStart': serializer.toJson<DateTime>(internshipStart),
      'internshipEnd': serializer.toJson<DateTime>(internshipEnd),
      'commuteRatePerDay': serializer.toJson<int>(commuteRatePerDay),
      'maxMonthlyCommuteBudget': serializer.toJson<int>(
        maxMonthlyCommuteBudget,
      ),
      'defaultDailyRate': serializer.toJson<int?>(defaultDailyRate),
      'defaultSavingsPct': serializer.toJson<double>(defaultSavingsPct),
      'defaultWantsPct': serializer.toJson<double>(defaultWantsPct),
      'defaultFamilyPct': serializer.toJson<double>(defaultFamilyPct),
    };
  }

  SettingsRow copyWith({
    int? id,
    DateTime? internshipStart,
    DateTime? internshipEnd,
    int? commuteRatePerDay,
    int? maxMonthlyCommuteBudget,
    Value<int?> defaultDailyRate = const Value.absent(),
    double? defaultSavingsPct,
    double? defaultWantsPct,
    double? defaultFamilyPct,
  }) => SettingsRow(
    id: id ?? this.id,
    internshipStart: internshipStart ?? this.internshipStart,
    internshipEnd: internshipEnd ?? this.internshipEnd,
    commuteRatePerDay: commuteRatePerDay ?? this.commuteRatePerDay,
    maxMonthlyCommuteBudget:
        maxMonthlyCommuteBudget ?? this.maxMonthlyCommuteBudget,
    defaultDailyRate: defaultDailyRate.present
        ? defaultDailyRate.value
        : this.defaultDailyRate,
    defaultSavingsPct: defaultSavingsPct ?? this.defaultSavingsPct,
    defaultWantsPct: defaultWantsPct ?? this.defaultWantsPct,
    defaultFamilyPct: defaultFamilyPct ?? this.defaultFamilyPct,
  );
  SettingsRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      internshipStart: data.internshipStart.present
          ? data.internshipStart.value
          : this.internshipStart,
      internshipEnd: data.internshipEnd.present
          ? data.internshipEnd.value
          : this.internshipEnd,
      commuteRatePerDay: data.commuteRatePerDay.present
          ? data.commuteRatePerDay.value
          : this.commuteRatePerDay,
      maxMonthlyCommuteBudget: data.maxMonthlyCommuteBudget.present
          ? data.maxMonthlyCommuteBudget.value
          : this.maxMonthlyCommuteBudget,
      defaultDailyRate: data.defaultDailyRate.present
          ? data.defaultDailyRate.value
          : this.defaultDailyRate,
      defaultSavingsPct: data.defaultSavingsPct.present
          ? data.defaultSavingsPct.value
          : this.defaultSavingsPct,
      defaultWantsPct: data.defaultWantsPct.present
          ? data.defaultWantsPct.value
          : this.defaultWantsPct,
      defaultFamilyPct: data.defaultFamilyPct.present
          ? data.defaultFamilyPct.value
          : this.defaultFamilyPct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('internshipStart: $internshipStart, ')
          ..write('internshipEnd: $internshipEnd, ')
          ..write('commuteRatePerDay: $commuteRatePerDay, ')
          ..write('maxMonthlyCommuteBudget: $maxMonthlyCommuteBudget, ')
          ..write('defaultDailyRate: $defaultDailyRate, ')
          ..write('defaultSavingsPct: $defaultSavingsPct, ')
          ..write('defaultWantsPct: $defaultWantsPct, ')
          ..write('defaultFamilyPct: $defaultFamilyPct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    internshipStart,
    internshipEnd,
    commuteRatePerDay,
    maxMonthlyCommuteBudget,
    defaultDailyRate,
    defaultSavingsPct,
    defaultWantsPct,
    defaultFamilyPct,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.internshipStart == this.internshipStart &&
          other.internshipEnd == this.internshipEnd &&
          other.commuteRatePerDay == this.commuteRatePerDay &&
          other.maxMonthlyCommuteBudget == this.maxMonthlyCommuteBudget &&
          other.defaultDailyRate == this.defaultDailyRate &&
          other.defaultSavingsPct == this.defaultSavingsPct &&
          other.defaultWantsPct == this.defaultWantsPct &&
          other.defaultFamilyPct == this.defaultFamilyPct);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<DateTime> internshipStart;
  final Value<DateTime> internshipEnd;
  final Value<int> commuteRatePerDay;
  final Value<int> maxMonthlyCommuteBudget;
  final Value<int?> defaultDailyRate;
  final Value<double> defaultSavingsPct;
  final Value<double> defaultWantsPct;
  final Value<double> defaultFamilyPct;
  const SettingsTableCompanion({
    this.id = const Value.absent(),
    this.internshipStart = const Value.absent(),
    this.internshipEnd = const Value.absent(),
    this.commuteRatePerDay = const Value.absent(),
    this.maxMonthlyCommuteBudget = const Value.absent(),
    this.defaultDailyRate = const Value.absent(),
    this.defaultSavingsPct = const Value.absent(),
    this.defaultWantsPct = const Value.absent(),
    this.defaultFamilyPct = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime internshipStart,
    required DateTime internshipEnd,
    required int commuteRatePerDay,
    required int maxMonthlyCommuteBudget,
    this.defaultDailyRate = const Value.absent(),
    required double defaultSavingsPct,
    required double defaultWantsPct,
    required double defaultFamilyPct,
  }) : internshipStart = Value(internshipStart),
       internshipEnd = Value(internshipEnd),
       commuteRatePerDay = Value(commuteRatePerDay),
       maxMonthlyCommuteBudget = Value(maxMonthlyCommuteBudget),
       defaultSavingsPct = Value(defaultSavingsPct),
       defaultWantsPct = Value(defaultWantsPct),
       defaultFamilyPct = Value(defaultFamilyPct);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<String>? internshipStart,
    Expression<String>? internshipEnd,
    Expression<int>? commuteRatePerDay,
    Expression<int>? maxMonthlyCommuteBudget,
    Expression<int>? defaultDailyRate,
    Expression<double>? defaultSavingsPct,
    Expression<double>? defaultWantsPct,
    Expression<double>? defaultFamilyPct,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (internshipStart != null) 'internship_start': internshipStart,
      if (internshipEnd != null) 'internship_end': internshipEnd,
      if (commuteRatePerDay != null) 'commute_rate_per_day': commuteRatePerDay,
      if (maxMonthlyCommuteBudget != null)
        'max_monthly_commute_budget': maxMonthlyCommuteBudget,
      if (defaultDailyRate != null) 'default_daily_rate': defaultDailyRate,
      if (defaultSavingsPct != null) 'default_savings_pct': defaultSavingsPct,
      if (defaultWantsPct != null) 'default_wants_pct': defaultWantsPct,
      if (defaultFamilyPct != null) 'default_family_pct': defaultFamilyPct,
    });
  }

  SettingsTableCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? internshipStart,
    Value<DateTime>? internshipEnd,
    Value<int>? commuteRatePerDay,
    Value<int>? maxMonthlyCommuteBudget,
    Value<int?>? defaultDailyRate,
    Value<double>? defaultSavingsPct,
    Value<double>? defaultWantsPct,
    Value<double>? defaultFamilyPct,
  }) {
    return SettingsTableCompanion(
      id: id ?? this.id,
      internshipStart: internshipStart ?? this.internshipStart,
      internshipEnd: internshipEnd ?? this.internshipEnd,
      commuteRatePerDay: commuteRatePerDay ?? this.commuteRatePerDay,
      maxMonthlyCommuteBudget:
          maxMonthlyCommuteBudget ?? this.maxMonthlyCommuteBudget,
      defaultDailyRate: defaultDailyRate ?? this.defaultDailyRate,
      defaultSavingsPct: defaultSavingsPct ?? this.defaultSavingsPct,
      defaultWantsPct: defaultWantsPct ?? this.defaultWantsPct,
      defaultFamilyPct: defaultFamilyPct ?? this.defaultFamilyPct,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (internshipStart.present) {
      map['internship_start'] = Variable<String>(
        $SettingsTableTable.$converterinternshipStart.toSql(
          internshipStart.value,
        ),
      );
    }
    if (internshipEnd.present) {
      map['internship_end'] = Variable<String>(
        $SettingsTableTable.$converterinternshipEnd.toSql(internshipEnd.value),
      );
    }
    if (commuteRatePerDay.present) {
      map['commute_rate_per_day'] = Variable<int>(commuteRatePerDay.value);
    }
    if (maxMonthlyCommuteBudget.present) {
      map['max_monthly_commute_budget'] = Variable<int>(
        maxMonthlyCommuteBudget.value,
      );
    }
    if (defaultDailyRate.present) {
      map['default_daily_rate'] = Variable<int>(defaultDailyRate.value);
    }
    if (defaultSavingsPct.present) {
      map['default_savings_pct'] = Variable<double>(defaultSavingsPct.value);
    }
    if (defaultWantsPct.present) {
      map['default_wants_pct'] = Variable<double>(defaultWantsPct.value);
    }
    if (defaultFamilyPct.present) {
      map['default_family_pct'] = Variable<double>(defaultFamilyPct.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('internshipStart: $internshipStart, ')
          ..write('internshipEnd: $internshipEnd, ')
          ..write('commuteRatePerDay: $commuteRatePerDay, ')
          ..write('maxMonthlyCommuteBudget: $maxMonthlyCommuteBudget, ')
          ..write('defaultDailyRate: $defaultDailyRate, ')
          ..write('defaultSavingsPct: $defaultSavingsPct, ')
          ..write('defaultWantsPct: $defaultWantsPct, ')
          ..write('defaultFamilyPct: $defaultFamilyPct')
          ..write(')'))
        .toString();
  }
}

class $MonthsTableTable extends MonthsTable
    with TableInfo<$MonthsTableTable, MonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyRateMeta = const VerificationMeta(
    'dailyRate',
  );
  @override
  late final GeneratedColumn<int> dailyRate = GeneratedColumn<int>(
    'daily_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _internshipDaysMeta = const VerificationMeta(
    'internshipDays',
  );
  @override
  late final GeneratedColumn<int> internshipDays = GeneratedColumn<int>(
    'internship_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onsiteDaysMeta = const VerificationMeta(
    'onsiteDays',
  );
  @override
  late final GeneratedColumn<int> onsiteDays = GeneratedColumn<int>(
    'onsite_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsPctMeta = const VerificationMeta(
    'savingsPct',
  );
  @override
  late final GeneratedColumn<double> savingsPct = GeneratedColumn<double>(
    'savings_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wantsPctMeta = const VerificationMeta(
    'wantsPct',
  );
  @override
  late final GeneratedColumn<double> wantsPct = GeneratedColumn<double>(
    'wants_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyPctMeta = const VerificationMeta(
    'familyPct',
  );
  @override
  late final GeneratedColumn<double> familyPct = GeneratedColumn<double>(
    'family_pct',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    year,
    month,
    dailyRate,
    internshipDays,
    onsiteDays,
    savingsPct,
    wantsPct,
    familyPct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'months';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('daily_rate')) {
      context.handle(
        _dailyRateMeta,
        dailyRate.isAcceptableOrUnknown(data['daily_rate']!, _dailyRateMeta),
      );
    }
    if (data.containsKey('internship_days')) {
      context.handle(
        _internshipDaysMeta,
        internshipDays.isAcceptableOrUnknown(
          data['internship_days']!,
          _internshipDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_internshipDaysMeta);
    }
    if (data.containsKey('onsite_days')) {
      context.handle(
        _onsiteDaysMeta,
        onsiteDays.isAcceptableOrUnknown(data['onsite_days']!, _onsiteDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_onsiteDaysMeta);
    }
    if (data.containsKey('savings_pct')) {
      context.handle(
        _savingsPctMeta,
        savingsPct.isAcceptableOrUnknown(data['savings_pct']!, _savingsPctMeta),
      );
    } else if (isInserting) {
      context.missing(_savingsPctMeta);
    }
    if (data.containsKey('wants_pct')) {
      context.handle(
        _wantsPctMeta,
        wantsPct.isAcceptableOrUnknown(data['wants_pct']!, _wantsPctMeta),
      );
    } else if (isInserting) {
      context.missing(_wantsPctMeta);
    }
    if (data.containsKey('family_pct')) {
      context.handle(
        _familyPctMeta,
        familyPct.isAcceptableOrUnknown(data['family_pct']!, _familyPctMeta),
      );
    } else if (isInserting) {
      context.missing(_familyPctMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {year, month},
  ];
  @override
  MonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      dailyRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rate'],
      ),
      internshipDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}internship_days'],
      )!,
      onsiteDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}onsite_days'],
      )!,
      savingsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}savings_pct'],
      )!,
      wantsPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wants_pct'],
      )!,
      familyPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}family_pct'],
      )!,
    );
  }

  @override
  $MonthsTableTable createAlias(String alias) {
    return $MonthsTableTable(attachedDatabase, alias);
  }
}

class MonthRow extends DataClass implements Insertable<MonthRow> {
  final int id;
  final int year;
  final int month;
  final int? dailyRate;
  final int internshipDays;
  final int onsiteDays;
  final double savingsPct;
  final double wantsPct;
  final double familyPct;
  const MonthRow({
    required this.id,
    required this.year,
    required this.month,
    this.dailyRate,
    required this.internshipDays,
    required this.onsiteDays,
    required this.savingsPct,
    required this.wantsPct,
    required this.familyPct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    if (!nullToAbsent || dailyRate != null) {
      map['daily_rate'] = Variable<int>(dailyRate);
    }
    map['internship_days'] = Variable<int>(internshipDays);
    map['onsite_days'] = Variable<int>(onsiteDays);
    map['savings_pct'] = Variable<double>(savingsPct);
    map['wants_pct'] = Variable<double>(wantsPct);
    map['family_pct'] = Variable<double>(familyPct);
    return map;
  }

  MonthsTableCompanion toCompanion(bool nullToAbsent) {
    return MonthsTableCompanion(
      id: Value(id),
      year: Value(year),
      month: Value(month),
      dailyRate: dailyRate == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyRate),
      internshipDays: Value(internshipDays),
      onsiteDays: Value(onsiteDays),
      savingsPct: Value(savingsPct),
      wantsPct: Value(wantsPct),
      familyPct: Value(familyPct),
    );
  }

  factory MonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthRow(
      id: serializer.fromJson<int>(json['id']),
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      dailyRate: serializer.fromJson<int?>(json['dailyRate']),
      internshipDays: serializer.fromJson<int>(json['internshipDays']),
      onsiteDays: serializer.fromJson<int>(json['onsiteDays']),
      savingsPct: serializer.fromJson<double>(json['savingsPct']),
      wantsPct: serializer.fromJson<double>(json['wantsPct']),
      familyPct: serializer.fromJson<double>(json['familyPct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'dailyRate': serializer.toJson<int?>(dailyRate),
      'internshipDays': serializer.toJson<int>(internshipDays),
      'onsiteDays': serializer.toJson<int>(onsiteDays),
      'savingsPct': serializer.toJson<double>(savingsPct),
      'wantsPct': serializer.toJson<double>(wantsPct),
      'familyPct': serializer.toJson<double>(familyPct),
    };
  }

  MonthRow copyWith({
    int? id,
    int? year,
    int? month,
    Value<int?> dailyRate = const Value.absent(),
    int? internshipDays,
    int? onsiteDays,
    double? savingsPct,
    double? wantsPct,
    double? familyPct,
  }) => MonthRow(
    id: id ?? this.id,
    year: year ?? this.year,
    month: month ?? this.month,
    dailyRate: dailyRate.present ? dailyRate.value : this.dailyRate,
    internshipDays: internshipDays ?? this.internshipDays,
    onsiteDays: onsiteDays ?? this.onsiteDays,
    savingsPct: savingsPct ?? this.savingsPct,
    wantsPct: wantsPct ?? this.wantsPct,
    familyPct: familyPct ?? this.familyPct,
  );
  MonthRow copyWithCompanion(MonthsTableCompanion data) {
    return MonthRow(
      id: data.id.present ? data.id.value : this.id,
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      dailyRate: data.dailyRate.present ? data.dailyRate.value : this.dailyRate,
      internshipDays: data.internshipDays.present
          ? data.internshipDays.value
          : this.internshipDays,
      onsiteDays: data.onsiteDays.present
          ? data.onsiteDays.value
          : this.onsiteDays,
      savingsPct: data.savingsPct.present
          ? data.savingsPct.value
          : this.savingsPct,
      wantsPct: data.wantsPct.present ? data.wantsPct.value : this.wantsPct,
      familyPct: data.familyPct.present ? data.familyPct.value : this.familyPct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthRow(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('dailyRate: $dailyRate, ')
          ..write('internshipDays: $internshipDays, ')
          ..write('onsiteDays: $onsiteDays, ')
          ..write('savingsPct: $savingsPct, ')
          ..write('wantsPct: $wantsPct, ')
          ..write('familyPct: $familyPct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    year,
    month,
    dailyRate,
    internshipDays,
    onsiteDays,
    savingsPct,
    wantsPct,
    familyPct,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthRow &&
          other.id == this.id &&
          other.year == this.year &&
          other.month == this.month &&
          other.dailyRate == this.dailyRate &&
          other.internshipDays == this.internshipDays &&
          other.onsiteDays == this.onsiteDays &&
          other.savingsPct == this.savingsPct &&
          other.wantsPct == this.wantsPct &&
          other.familyPct == this.familyPct);
}

class MonthsTableCompanion extends UpdateCompanion<MonthRow> {
  final Value<int> id;
  final Value<int> year;
  final Value<int> month;
  final Value<int?> dailyRate;
  final Value<int> internshipDays;
  final Value<int> onsiteDays;
  final Value<double> savingsPct;
  final Value<double> wantsPct;
  final Value<double> familyPct;
  const MonthsTableCompanion({
    this.id = const Value.absent(),
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.dailyRate = const Value.absent(),
    this.internshipDays = const Value.absent(),
    this.onsiteDays = const Value.absent(),
    this.savingsPct = const Value.absent(),
    this.wantsPct = const Value.absent(),
    this.familyPct = const Value.absent(),
  });
  MonthsTableCompanion.insert({
    this.id = const Value.absent(),
    required int year,
    required int month,
    this.dailyRate = const Value.absent(),
    required int internshipDays,
    required int onsiteDays,
    required double savingsPct,
    required double wantsPct,
    required double familyPct,
  }) : year = Value(year),
       month = Value(month),
       internshipDays = Value(internshipDays),
       onsiteDays = Value(onsiteDays),
       savingsPct = Value(savingsPct),
       wantsPct = Value(wantsPct),
       familyPct = Value(familyPct);
  static Insertable<MonthRow> custom({
    Expression<int>? id,
    Expression<int>? year,
    Expression<int>? month,
    Expression<int>? dailyRate,
    Expression<int>? internshipDays,
    Expression<int>? onsiteDays,
    Expression<double>? savingsPct,
    Expression<double>? wantsPct,
    Expression<double>? familyPct,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (dailyRate != null) 'daily_rate': dailyRate,
      if (internshipDays != null) 'internship_days': internshipDays,
      if (onsiteDays != null) 'onsite_days': onsiteDays,
      if (savingsPct != null) 'savings_pct': savingsPct,
      if (wantsPct != null) 'wants_pct': wantsPct,
      if (familyPct != null) 'family_pct': familyPct,
    });
  }

  MonthsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? year,
    Value<int>? month,
    Value<int?>? dailyRate,
    Value<int>? internshipDays,
    Value<int>? onsiteDays,
    Value<double>? savingsPct,
    Value<double>? wantsPct,
    Value<double>? familyPct,
  }) {
    return MonthsTableCompanion(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      dailyRate: dailyRate ?? this.dailyRate,
      internshipDays: internshipDays ?? this.internshipDays,
      onsiteDays: onsiteDays ?? this.onsiteDays,
      savingsPct: savingsPct ?? this.savingsPct,
      wantsPct: wantsPct ?? this.wantsPct,
      familyPct: familyPct ?? this.familyPct,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (dailyRate.present) {
      map['daily_rate'] = Variable<int>(dailyRate.value);
    }
    if (internshipDays.present) {
      map['internship_days'] = Variable<int>(internshipDays.value);
    }
    if (onsiteDays.present) {
      map['onsite_days'] = Variable<int>(onsiteDays.value);
    }
    if (savingsPct.present) {
      map['savings_pct'] = Variable<double>(savingsPct.value);
    }
    if (wantsPct.present) {
      map['wants_pct'] = Variable<double>(wantsPct.value);
    }
    if (familyPct.present) {
      map['family_pct'] = Variable<double>(familyPct.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthsTableCompanion(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('dailyRate: $dailyRate, ')
          ..write('internshipDays: $internshipDays, ')
          ..write('onsiteDays: $onsiteDays, ')
          ..write('savingsPct: $savingsPct, ')
          ..write('wantsPct: $wantsPct, ')
          ..write('familyPct: $familyPct')
          ..write(')'))
        .toString();
  }
}

class $EntriesTableTable extends EntriesTable
    with TableInfo<$EntriesTableTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<int> monthId = GeneratedColumn<int>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES months (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BudgetCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BudgetCategory>($EntriesTableTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTableTable.$converterdate);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthId,
    category,
    date,
    note,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_id'],
      )!,
      category: $EntriesTableTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      date: $EntriesTableTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $EntriesTableTable createAlias(String alias) {
    return $EntriesTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BudgetCategory, String, String> $convertercategory =
      const EnumNameConverter<BudgetCategory>(BudgetCategory.values);
  static TypeConverter<DateTime, String> $converterdate =
      const DateOnlyConverter();
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final int id;
  final int monthId;
  final BudgetCategory category;
  final DateTime date;
  final String note;
  final int amount;
  const EntryRow({
    required this.id,
    required this.monthId,
    required this.category,
    required this.date,
    required this.note,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_id'] = Variable<int>(monthId);
    {
      map['category'] = Variable<String>(
        $EntriesTableTable.$convertercategory.toSql(category),
      );
    }
    {
      map['date'] = Variable<String>(
        $EntriesTableTable.$converterdate.toSql(date),
      );
    }
    map['note'] = Variable<String>(note);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  EntriesTableCompanion toCompanion(bool nullToAbsent) {
    return EntriesTableCompanion(
      id: Value(id),
      monthId: Value(monthId),
      category: Value(category),
      date: Value(date),
      note: Value(note),
      amount: Value(amount),
    );
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<int>(json['id']),
      monthId: serializer.fromJson<int>(json['monthId']),
      category: $EntriesTableTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthId': serializer.toJson<int>(monthId),
      'category': serializer.toJson<String>(
        $EntriesTableTable.$convertercategory.toJson(category),
      ),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String>(note),
      'amount': serializer.toJson<int>(amount),
    };
  }

  EntryRow copyWith({
    int? id,
    int? monthId,
    BudgetCategory? category,
    DateTime? date,
    String? note,
    int? amount,
  }) => EntryRow(
    id: id ?? this.id,
    monthId: monthId ?? this.monthId,
    category: category ?? this.category,
    date: date ?? this.date,
    note: note ?? this.note,
    amount: amount ?? this.amount,
  );
  EntryRow copyWithCompanion(EntriesTableCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthId, category, date, note, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.monthId == this.monthId &&
          other.category == this.category &&
          other.date == this.date &&
          other.note == this.note &&
          other.amount == this.amount);
}

class EntriesTableCompanion extends UpdateCompanion<EntryRow> {
  final Value<int> id;
  final Value<int> monthId;
  final Value<BudgetCategory> category;
  final Value<DateTime> date;
  final Value<String> note;
  final Value<int> amount;
  const EntriesTableCompanion({
    this.id = const Value.absent(),
    this.monthId = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.amount = const Value.absent(),
  });
  EntriesTableCompanion.insert({
    this.id = const Value.absent(),
    required int monthId,
    required BudgetCategory category,
    required DateTime date,
    required String note,
    required int amount,
  }) : monthId = Value(monthId),
       category = Value(category),
       date = Value(date),
       note = Value(note),
       amount = Value(amount);
  static Insertable<EntryRow> custom({
    Expression<int>? id,
    Expression<int>? monthId,
    Expression<String>? category,
    Expression<String>? date,
    Expression<String>? note,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthId != null) 'month_id': monthId,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (amount != null) 'amount': amount,
    });
  }

  EntriesTableCompanion copyWith({
    Value<int>? id,
    Value<int>? monthId,
    Value<BudgetCategory>? category,
    Value<DateTime>? date,
    Value<String>? note,
    Value<int>? amount,
  }) {
    return EntriesTableCompanion(
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<int>(monthId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $EntriesTableTable.$convertercategory.toSql(category.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $EntriesTableTable.$converterdate.toSql(date.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $AppStateTableTable extends AppStateTable
    with TableInfo<$AppStateTableTable, AppStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppStateRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppStateTableTable createAlias(String alias) {
    return $AppStateTableTable(attachedDatabase, alias);
  }
}

class AppStateRow extends DataClass implements Insertable<AppStateRow> {
  final String key;
  final String value;
  const AppStateRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppStateTableCompanion toCompanion(bool nullToAbsent) {
    return AppStateTableCompanion(key: Value(key), value: Value(value));
  }

  factory AppStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppStateRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppStateRow copyWith({String? key, String? value}) =>
      AppStateRow(key: key ?? this.key, value: value ?? this.value);
  AppStateRow copyWithCompanion(AppStateTableCompanion data) {
    return AppStateRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppStateRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppStateRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppStateTableCompanion extends UpdateCompanion<AppStateRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppStateTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppStateTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppStateRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppStateTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppStateTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStateTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlansTableTable extends PlansTable
    with TableInfo<$PlansTableTable, PlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> startDate =
      GeneratedColumn<String>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlansTableTable.$converterstartDate);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> endDate =
      GeneratedColumn<String>(
        'end_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PlansTableTable.$converterendDaten);
  @override
  late final GeneratedColumnWithTypeConverter<IncomeMode, String> incomeMode =
      GeneratedColumn<String>(
        'income_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IncomeMode>($PlansTableTable.$converterincomeMode);
  static const VerificationMeta _defaultMonthlyIncomeMeta =
      const VerificationMeta('defaultMonthlyIncome');
  @override
  late final GeneratedColumn<int> defaultMonthlyIncome = GeneratedColumn<int>(
    'default_monthly_income',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultDailyRateMeta = const VerificationMeta(
    'defaultDailyRate',
  );
  @override
  late final GeneratedColumn<int> defaultDailyRate = GeneratedColumn<int>(
    'default_daily_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    startDate,
    endDate,
    incomeMode,
    defaultMonthlyIncome,
    defaultDailyRate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('default_monthly_income')) {
      context.handle(
        _defaultMonthlyIncomeMeta,
        defaultMonthlyIncome.isAcceptableOrUnknown(
          data['default_monthly_income']!,
          _defaultMonthlyIncomeMeta,
        ),
      );
    }
    if (data.containsKey('default_daily_rate')) {
      context.handle(
        _defaultDailyRateMeta,
        defaultDailyRate.isAcceptableOrUnknown(
          data['default_daily_rate']!,
          _defaultDailyRateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: $PlansTableTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      endDate: $PlansTableTable.$converterendDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_date'],
        ),
      ),
      incomeMode: $PlansTableTable.$converterincomeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}income_mode'],
        )!,
      ),
      defaultMonthlyIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_monthly_income'],
      ),
      defaultDailyRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_daily_rate'],
      ),
    );
  }

  @override
  $PlansTableTable createAlias(String alias) {
    return $PlansTableTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterstartDate =
      const DateOnlyConverter();
  static TypeConverter<DateTime, String> $converterendDate =
      const DateOnlyConverter();
  static TypeConverter<DateTime?, String?> $converterendDaten =
      NullAwareTypeConverter.wrap($converterendDate);
  static JsonTypeConverter2<IncomeMode, String, String> $converterincomeMode =
      const EnumNameConverter<IncomeMode>(IncomeMode.values);
}

class PlanRow extends DataClass implements Insertable<PlanRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final IncomeMode incomeMode;
  final int? defaultMonthlyIncome;
  final int? defaultDailyRate;
  const PlanRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.startDate,
    this.endDate,
    required this.incomeMode,
    this.defaultMonthlyIncome,
    this.defaultDailyRate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    {
      map['start_date'] = Variable<String>(
        $PlansTableTable.$converterstartDate.toSql(startDate),
      );
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(
        $PlansTableTable.$converterendDaten.toSql(endDate),
      );
    }
    {
      map['income_mode'] = Variable<String>(
        $PlansTableTable.$converterincomeMode.toSql(incomeMode),
      );
    }
    if (!nullToAbsent || defaultMonthlyIncome != null) {
      map['default_monthly_income'] = Variable<int>(defaultMonthlyIncome);
    }
    if (!nullToAbsent || defaultDailyRate != null) {
      map['default_daily_rate'] = Variable<int>(defaultDailyRate);
    }
    return map;
  }

  PlansTableCompanion toCompanion(bool nullToAbsent) {
    return PlansTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      incomeMode: Value(incomeMode),
      defaultMonthlyIncome: defaultMonthlyIncome == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultMonthlyIncome),
      defaultDailyRate: defaultDailyRate == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDailyRate),
    );
  }

  factory PlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      incomeMode: $PlansTableTable.$converterincomeMode.fromJson(
        serializer.fromJson<String>(json['incomeMode']),
      ),
      defaultMonthlyIncome: serializer.fromJson<int?>(
        json['defaultMonthlyIncome'],
      ),
      defaultDailyRate: serializer.fromJson<int?>(json['defaultDailyRate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'incomeMode': serializer.toJson<String>(
        $PlansTableTable.$converterincomeMode.toJson(incomeMode),
      ),
      'defaultMonthlyIncome': serializer.toJson<int?>(defaultMonthlyIncome),
      'defaultDailyRate': serializer.toJson<int?>(defaultDailyRate),
    };
  }

  PlanRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? name,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    IncomeMode? incomeMode,
    Value<int?> defaultMonthlyIncome = const Value.absent(),
    Value<int?> defaultDailyRate = const Value.absent(),
  }) => PlanRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    incomeMode: incomeMode ?? this.incomeMode,
    defaultMonthlyIncome: defaultMonthlyIncome.present
        ? defaultMonthlyIncome.value
        : this.defaultMonthlyIncome,
    defaultDailyRate: defaultDailyRate.present
        ? defaultDailyRate.value
        : this.defaultDailyRate,
  );
  PlanRow copyWithCompanion(PlansTableCompanion data) {
    return PlanRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      incomeMode: data.incomeMode.present
          ? data.incomeMode.value
          : this.incomeMode,
      defaultMonthlyIncome: data.defaultMonthlyIncome.present
          ? data.defaultMonthlyIncome.value
          : this.defaultMonthlyIncome,
      defaultDailyRate: data.defaultDailyRate.present
          ? data.defaultDailyRate.value
          : this.defaultDailyRate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('defaultMonthlyIncome: $defaultMonthlyIncome, ')
          ..write('defaultDailyRate: $defaultDailyRate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    startDate,
    endDate,
    incomeMode,
    defaultMonthlyIncome,
    defaultDailyRate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.incomeMode == this.incomeMode &&
          other.defaultMonthlyIncome == this.defaultMonthlyIncome &&
          other.defaultDailyRate == this.defaultDailyRate);
}

class PlansTableCompanion extends UpdateCompanion<PlanRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<IncomeMode> incomeMode;
  final Value<int?> defaultMonthlyIncome;
  final Value<int?> defaultDailyRate;
  final Value<int> rowid;
  const PlansTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.incomeMode = const Value.absent(),
    this.defaultMonthlyIncome = const Value.absent(),
    this.defaultDailyRate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlansTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    required IncomeMode incomeMode,
    this.defaultMonthlyIncome = const Value.absent(),
    this.defaultDailyRate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       startDate = Value(startDate),
       incomeMode = Value(incomeMode);
  static Insertable<PlanRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? incomeMode,
    Expression<int>? defaultMonthlyIncome,
    Expression<int>? defaultDailyRate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (incomeMode != null) 'income_mode': incomeMode,
      if (defaultMonthlyIncome != null)
        'default_monthly_income': defaultMonthlyIncome,
      if (defaultDailyRate != null) 'default_daily_rate': defaultDailyRate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlansTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<IncomeMode>? incomeMode,
    Value<int?>? defaultMonthlyIncome,
    Value<int?>? defaultDailyRate,
    Value<int>? rowid,
  }) {
    return PlansTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      incomeMode: incomeMode ?? this.incomeMode,
      defaultMonthlyIncome: defaultMonthlyIncome ?? this.defaultMonthlyIncome,
      defaultDailyRate: defaultDailyRate ?? this.defaultDailyRate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(
        $PlansTableTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(
        $PlansTableTable.$converterendDaten.toSql(endDate.value),
      );
    }
    if (incomeMode.present) {
      map['income_mode'] = Variable<String>(
        $PlansTableTable.$converterincomeMode.toSql(incomeMode.value),
      );
    }
    if (defaultMonthlyIncome.present) {
      map['default_monthly_income'] = Variable<int>(defaultMonthlyIncome.value);
    }
    if (defaultDailyRate.present) {
      map['default_daily_rate'] = Variable<int>(defaultDailyRate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('defaultMonthlyIncome: $defaultMonthlyIncome, ')
          ..write('defaultDailyRate: $defaultDailyRate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTableTable extends CategoriesTable
    with TableInfo<$CategoriesTableTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CategoryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CategoryKind>($CategoriesTableTable.$converterkind);
  static const VerificationMeta _colorKeyMeta = const VerificationMeta(
    'colorKey',
  );
  @override
  late final GeneratedColumn<String> colorKey = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultPctMeta = const VerificationMeta(
    'defaultPct',
  );
  @override
  late final GeneratedColumn<int> defaultPct = GeneratedColumn<int>(
    'default_pct',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultAmountMeta = const VerificationMeta(
    'defaultAmount',
  );
  @override
  late final GeneratedColumn<int> defaultAmount = GeneratedColumn<int>(
    'default_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratePerDayMeta = const VerificationMeta(
    'ratePerDay',
  );
  @override
  late final GeneratedColumn<int> ratePerDay = GeneratedColumn<int>(
    'rate_per_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyCapMeta = const VerificationMeta(
    'monthlyCap',
  );
  @override
  late final GeneratedColumn<int> monthlyCap = GeneratedColumn<int>(
    'monthly_cap',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedFromMeta = const VerificationMeta(
    'archivedFrom',
  );
  @override
  late final GeneratedColumn<String> archivedFrom = GeneratedColumn<String>(
    'archived_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    name,
    kind,
    colorKey,
    iconKey,
    position,
    defaultPct,
    defaultAmount,
    ratePerDay,
    monthlyCap,
    archivedFrom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorKeyMeta,
        colorKey.isAcceptableOrUnknown(data['color']!, _colorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_colorKeyMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('default_pct')) {
      context.handle(
        _defaultPctMeta,
        defaultPct.isAcceptableOrUnknown(data['default_pct']!, _defaultPctMeta),
      );
    }
    if (data.containsKey('default_amount')) {
      context.handle(
        _defaultAmountMeta,
        defaultAmount.isAcceptableOrUnknown(
          data['default_amount']!,
          _defaultAmountMeta,
        ),
      );
    }
    if (data.containsKey('rate_per_day')) {
      context.handle(
        _ratePerDayMeta,
        ratePerDay.isAcceptableOrUnknown(
          data['rate_per_day']!,
          _ratePerDayMeta,
        ),
      );
    }
    if (data.containsKey('monthly_cap')) {
      context.handle(
        _monthlyCapMeta,
        monthlyCap.isAcceptableOrUnknown(data['monthly_cap']!, _monthlyCapMeta),
      );
    }
    if (data.containsKey('archived_from')) {
      context.handle(
        _archivedFromMeta,
        archivedFrom.isAcceptableOrUnknown(
          data['archived_from']!,
          _archivedFromMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $CategoriesTableTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      colorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      defaultPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_pct'],
      ),
      defaultAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_amount'],
      ),
      ratePerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_per_day'],
      ),
      monthlyCap: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_cap'],
      ),
      archivedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_from'],
      ),
    );
  }

  @override
  $CategoriesTableTable createAlias(String alias) {
    return $CategoriesTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoryKind, String, String> $converterkind =
      const EnumNameConverter<CategoryKind>(CategoryKind.values);
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String planId;
  final String name;
  final CategoryKind kind;

  /// Palette and icon tokens from DESIGN.md.
  final String colorKey;
  final String iconKey;
  final int position;
  final int? defaultPct;
  final int? defaultAmount;
  final int? ratePerDay;
  final int? monthlyCap;

  /// A month key such as `2027-02`, or null while in use.
  final String? archivedFrom;
  const CategoryRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.planId,
    required this.name,
    required this.kind,
    required this.colorKey,
    required this.iconKey,
    required this.position,
    this.defaultPct,
    this.defaultAmount,
    this.ratePerDay,
    this.monthlyCap,
    this.archivedFrom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['plan_id'] = Variable<String>(planId);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $CategoriesTableTable.$converterkind.toSql(kind),
      );
    }
    map['color'] = Variable<String>(colorKey);
    map['icon'] = Variable<String>(iconKey);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || defaultPct != null) {
      map['default_pct'] = Variable<int>(defaultPct);
    }
    if (!nullToAbsent || defaultAmount != null) {
      map['default_amount'] = Variable<int>(defaultAmount);
    }
    if (!nullToAbsent || ratePerDay != null) {
      map['rate_per_day'] = Variable<int>(ratePerDay);
    }
    if (!nullToAbsent || monthlyCap != null) {
      map['monthly_cap'] = Variable<int>(monthlyCap);
    }
    if (!nullToAbsent || archivedFrom != null) {
      map['archived_from'] = Variable<String>(archivedFrom);
    }
    return map;
  }

  CategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return CategoriesTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      planId: Value(planId),
      name: Value(name),
      kind: Value(kind),
      colorKey: Value(colorKey),
      iconKey: Value(iconKey),
      position: Value(position),
      defaultPct: defaultPct == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultPct),
      defaultAmount: defaultAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultAmount),
      ratePerDay: ratePerDay == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePerDay),
      monthlyCap: monthlyCap == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyCap),
      archivedFrom: archivedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedFrom),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      planId: serializer.fromJson<String>(json['planId']),
      name: serializer.fromJson<String>(json['name']),
      kind: $CategoriesTableTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      colorKey: serializer.fromJson<String>(json['colorKey']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      position: serializer.fromJson<int>(json['position']),
      defaultPct: serializer.fromJson<int?>(json['defaultPct']),
      defaultAmount: serializer.fromJson<int?>(json['defaultAmount']),
      ratePerDay: serializer.fromJson<int?>(json['ratePerDay']),
      monthlyCap: serializer.fromJson<int?>(json['monthlyCap']),
      archivedFrom: serializer.fromJson<String?>(json['archivedFrom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'planId': serializer.toJson<String>(planId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $CategoriesTableTable.$converterkind.toJson(kind),
      ),
      'colorKey': serializer.toJson<String>(colorKey),
      'iconKey': serializer.toJson<String>(iconKey),
      'position': serializer.toJson<int>(position),
      'defaultPct': serializer.toJson<int?>(defaultPct),
      'defaultAmount': serializer.toJson<int?>(defaultAmount),
      'ratePerDay': serializer.toJson<int?>(ratePerDay),
      'monthlyCap': serializer.toJson<int?>(monthlyCap),
      'archivedFrom': serializer.toJson<String?>(archivedFrom),
    };
  }

  CategoryRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? planId,
    String? name,
    CategoryKind? kind,
    String? colorKey,
    String? iconKey,
    int? position,
    Value<int?> defaultPct = const Value.absent(),
    Value<int?> defaultAmount = const Value.absent(),
    Value<int?> ratePerDay = const Value.absent(),
    Value<int?> monthlyCap = const Value.absent(),
    Value<String?> archivedFrom = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    planId: planId ?? this.planId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    colorKey: colorKey ?? this.colorKey,
    iconKey: iconKey ?? this.iconKey,
    position: position ?? this.position,
    defaultPct: defaultPct.present ? defaultPct.value : this.defaultPct,
    defaultAmount: defaultAmount.present
        ? defaultAmount.value
        : this.defaultAmount,
    ratePerDay: ratePerDay.present ? ratePerDay.value : this.ratePerDay,
    monthlyCap: monthlyCap.present ? monthlyCap.value : this.monthlyCap,
    archivedFrom: archivedFrom.present ? archivedFrom.value : this.archivedFrom,
  );
  CategoryRow copyWithCompanion(CategoriesTableCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      planId: data.planId.present ? data.planId.value : this.planId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      colorKey: data.colorKey.present ? data.colorKey.value : this.colorKey,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      position: data.position.present ? data.position.value : this.position,
      defaultPct: data.defaultPct.present
          ? data.defaultPct.value
          : this.defaultPct,
      defaultAmount: data.defaultAmount.present
          ? data.defaultAmount.value
          : this.defaultAmount,
      ratePerDay: data.ratePerDay.present
          ? data.ratePerDay.value
          : this.ratePerDay,
      monthlyCap: data.monthlyCap.present
          ? data.monthlyCap.value
          : this.monthlyCap,
      archivedFrom: data.archivedFrom.present
          ? data.archivedFrom.value
          : this.archivedFrom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('colorKey: $colorKey, ')
          ..write('iconKey: $iconKey, ')
          ..write('position: $position, ')
          ..write('defaultPct: $defaultPct, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('ratePerDay: $ratePerDay, ')
          ..write('monthlyCap: $monthlyCap, ')
          ..write('archivedFrom: $archivedFrom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    name,
    kind,
    colorKey,
    iconKey,
    position,
    defaultPct,
    defaultAmount,
    ratePerDay,
    monthlyCap,
    archivedFrom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.planId == this.planId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.colorKey == this.colorKey &&
          other.iconKey == this.iconKey &&
          other.position == this.position &&
          other.defaultPct == this.defaultPct &&
          other.defaultAmount == this.defaultAmount &&
          other.ratePerDay == this.ratePerDay &&
          other.monthlyCap == this.monthlyCap &&
          other.archivedFrom == this.archivedFrom);
}

class CategoriesTableCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> planId;
  final Value<String> name;
  final Value<CategoryKind> kind;
  final Value<String> colorKey;
  final Value<String> iconKey;
  final Value<int> position;
  final Value<int?> defaultPct;
  final Value<int?> defaultAmount;
  final Value<int?> ratePerDay;
  final Value<int?> monthlyCap;
  final Value<String?> archivedFrom;
  final Value<int> rowid;
  const CategoriesTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.planId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.colorKey = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.position = const Value.absent(),
    this.defaultPct = const Value.absent(),
    this.defaultAmount = const Value.absent(),
    this.ratePerDay = const Value.absent(),
    this.monthlyCap = const Value.absent(),
    this.archivedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String planId,
    required String name,
    required CategoryKind kind,
    required String colorKey,
    required String iconKey,
    required int position,
    this.defaultPct = const Value.absent(),
    this.defaultAmount = const Value.absent(),
    this.ratePerDay = const Value.absent(),
    this.monthlyCap = const Value.absent(),
    this.archivedFrom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       planId = Value(planId),
       name = Value(name),
       kind = Value(kind),
       colorKey = Value(colorKey),
       iconKey = Value(iconKey),
       position = Value(position);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? planId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? colorKey,
    Expression<String>? iconKey,
    Expression<int>? position,
    Expression<int>? defaultPct,
    Expression<int>? defaultAmount,
    Expression<int>? ratePerDay,
    Expression<int>? monthlyCap,
    Expression<String>? archivedFrom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (planId != null) 'plan_id': planId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (colorKey != null) 'color': colorKey,
      if (iconKey != null) 'icon': iconKey,
      if (position != null) 'position': position,
      if (defaultPct != null) 'default_pct': defaultPct,
      if (defaultAmount != null) 'default_amount': defaultAmount,
      if (ratePerDay != null) 'rate_per_day': ratePerDay,
      if (monthlyCap != null) 'monthly_cap': monthlyCap,
      if (archivedFrom != null) 'archived_from': archivedFrom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? planId,
    Value<String>? name,
    Value<CategoryKind>? kind,
    Value<String>? colorKey,
    Value<String>? iconKey,
    Value<int>? position,
    Value<int?>? defaultPct,
    Value<int?>? defaultAmount,
    Value<int?>? ratePerDay,
    Value<int?>? monthlyCap,
    Value<String?>? archivedFrom,
    Value<int>? rowid,
  }) {
    return CategoriesTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      planId: planId ?? this.planId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      colorKey: colorKey ?? this.colorKey,
      iconKey: iconKey ?? this.iconKey,
      position: position ?? this.position,
      defaultPct: defaultPct ?? this.defaultPct,
      defaultAmount: defaultAmount ?? this.defaultAmount,
      ratePerDay: ratePerDay ?? this.ratePerDay,
      monthlyCap: monthlyCap ?? this.monthlyCap,
      archivedFrom: archivedFrom ?? this.archivedFrom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CategoriesTableTable.$converterkind.toSql(kind.value),
      );
    }
    if (colorKey.present) {
      map['color'] = Variable<String>(colorKey.value);
    }
    if (iconKey.present) {
      map['icon'] = Variable<String>(iconKey.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (defaultPct.present) {
      map['default_pct'] = Variable<int>(defaultPct.value);
    }
    if (defaultAmount.present) {
      map['default_amount'] = Variable<int>(defaultAmount.value);
    }
    if (ratePerDay.present) {
      map['rate_per_day'] = Variable<int>(ratePerDay.value);
    }
    if (monthlyCap.present) {
      map['monthly_cap'] = Variable<int>(monthlyCap.value);
    }
    if (archivedFrom.present) {
      map['archived_from'] = Variable<String>(archivedFrom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('colorKey: $colorKey, ')
          ..write('iconKey: $iconKey, ')
          ..write('position: $position, ')
          ..write('defaultPct: $defaultPct, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('ratePerDay: $ratePerDay, ')
          ..write('monthlyCap: $monthlyCap, ')
          ..write('archivedFrom: $archivedFrom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanMonthsTableTable extends PlanMonthsTable
    with TableInfo<$PlanMonthsTableTable, PlanMonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanMonthsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plans (id)',
    ),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IncomeMode, String> incomeMode =
      GeneratedColumn<String>(
        'income_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IncomeMode>($PlanMonthsTableTable.$converterincomeMode);
  static const VerificationMeta _monthlyIncomeMeta = const VerificationMeta(
    'monthlyIncome',
  );
  @override
  late final GeneratedColumn<int> monthlyIncome = GeneratedColumn<int>(
    'monthly_income',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyRateMeta = const VerificationMeta(
    'dailyRate',
  );
  @override
  late final GeneratedColumn<int> dailyRate = GeneratedColumn<int>(
    'daily_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workdaysMeta = const VerificationMeta(
    'workdays',
  );
  @override
  late final GeneratedColumn<int> workdays = GeneratedColumn<int>(
    'workdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    year,
    month,
    incomeMode,
    monthlyIncome,
    dailyRate,
    workdays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_months';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanMonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('monthly_income')) {
      context.handle(
        _monthlyIncomeMeta,
        monthlyIncome.isAcceptableOrUnknown(
          data['monthly_income']!,
          _monthlyIncomeMeta,
        ),
      );
    }
    if (data.containsKey('daily_rate')) {
      context.handle(
        _dailyRateMeta,
        dailyRate.isAcceptableOrUnknown(data['daily_rate']!, _dailyRateMeta),
      );
    }
    if (data.containsKey('workdays')) {
      context.handle(
        _workdaysMeta,
        workdays.isAcceptableOrUnknown(data['workdays']!, _workdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_workdaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planId, year, month},
  ];
  @override
  PlanMonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanMonthRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      incomeMode: $PlanMonthsTableTable.$converterincomeMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}income_mode'],
        )!,
      ),
      monthlyIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_income'],
      ),
      dailyRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rate'],
      ),
      workdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workdays'],
      )!,
    );
  }

  @override
  $PlanMonthsTableTable createAlias(String alias) {
    return $PlanMonthsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IncomeMode, String, String> $converterincomeMode =
      const EnumNameConverter<IncomeMode>(IncomeMode.values);
}

class PlanMonthRow extends DataClass implements Insertable<PlanMonthRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String planId;
  final int year;
  final int month;
  final IncomeMode incomeMode;
  final int? monthlyIncome;
  final int? dailyRate;
  final int workdays;
  const PlanMonthRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.planId,
    required this.year,
    required this.month,
    required this.incomeMode,
    this.monthlyIncome,
    this.dailyRate,
    required this.workdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['plan_id'] = Variable<String>(planId);
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    {
      map['income_mode'] = Variable<String>(
        $PlanMonthsTableTable.$converterincomeMode.toSql(incomeMode),
      );
    }
    if (!nullToAbsent || monthlyIncome != null) {
      map['monthly_income'] = Variable<int>(monthlyIncome);
    }
    if (!nullToAbsent || dailyRate != null) {
      map['daily_rate'] = Variable<int>(dailyRate);
    }
    map['workdays'] = Variable<int>(workdays);
    return map;
  }

  PlanMonthsTableCompanion toCompanion(bool nullToAbsent) {
    return PlanMonthsTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      planId: Value(planId),
      year: Value(year),
      month: Value(month),
      incomeMode: Value(incomeMode),
      monthlyIncome: monthlyIncome == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyIncome),
      dailyRate: dailyRate == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyRate),
      workdays: Value(workdays),
    );
  }

  factory PlanMonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanMonthRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      planId: serializer.fromJson<String>(json['planId']),
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      incomeMode: $PlanMonthsTableTable.$converterincomeMode.fromJson(
        serializer.fromJson<String>(json['incomeMode']),
      ),
      monthlyIncome: serializer.fromJson<int?>(json['monthlyIncome']),
      dailyRate: serializer.fromJson<int?>(json['dailyRate']),
      workdays: serializer.fromJson<int>(json['workdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'planId': serializer.toJson<String>(planId),
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'incomeMode': serializer.toJson<String>(
        $PlanMonthsTableTable.$converterincomeMode.toJson(incomeMode),
      ),
      'monthlyIncome': serializer.toJson<int?>(monthlyIncome),
      'dailyRate': serializer.toJson<int?>(dailyRate),
      'workdays': serializer.toJson<int>(workdays),
    };
  }

  PlanMonthRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? planId,
    int? year,
    int? month,
    IncomeMode? incomeMode,
    Value<int?> monthlyIncome = const Value.absent(),
    Value<int?> dailyRate = const Value.absent(),
    int? workdays,
  }) => PlanMonthRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    planId: planId ?? this.planId,
    year: year ?? this.year,
    month: month ?? this.month,
    incomeMode: incomeMode ?? this.incomeMode,
    monthlyIncome: monthlyIncome.present
        ? monthlyIncome.value
        : this.monthlyIncome,
    dailyRate: dailyRate.present ? dailyRate.value : this.dailyRate,
    workdays: workdays ?? this.workdays,
  );
  PlanMonthRow copyWithCompanion(PlanMonthsTableCompanion data) {
    return PlanMonthRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      planId: data.planId.present ? data.planId.value : this.planId,
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      incomeMode: data.incomeMode.present
          ? data.incomeMode.value
          : this.incomeMode,
      monthlyIncome: data.monthlyIncome.present
          ? data.monthlyIncome.value
          : this.monthlyIncome,
      dailyRate: data.dailyRate.present ? data.dailyRate.value : this.dailyRate,
      workdays: data.workdays.present ? data.workdays.value : this.workdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanMonthRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('dailyRate: $dailyRate, ')
          ..write('workdays: $workdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    year,
    month,
    incomeMode,
    monthlyIncome,
    dailyRate,
    workdays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanMonthRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.planId == this.planId &&
          other.year == this.year &&
          other.month == this.month &&
          other.incomeMode == this.incomeMode &&
          other.monthlyIncome == this.monthlyIncome &&
          other.dailyRate == this.dailyRate &&
          other.workdays == this.workdays);
}

class PlanMonthsTableCompanion extends UpdateCompanion<PlanMonthRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> planId;
  final Value<int> year;
  final Value<int> month;
  final Value<IncomeMode> incomeMode;
  final Value<int?> monthlyIncome;
  final Value<int?> dailyRate;
  final Value<int> workdays;
  final Value<int> rowid;
  const PlanMonthsTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.planId = const Value.absent(),
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.incomeMode = const Value.absent(),
    this.monthlyIncome = const Value.absent(),
    this.dailyRate = const Value.absent(),
    this.workdays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanMonthsTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String planId,
    required int year,
    required int month,
    required IncomeMode incomeMode,
    this.monthlyIncome = const Value.absent(),
    this.dailyRate = const Value.absent(),
    required int workdays,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       planId = Value(planId),
       year = Value(year),
       month = Value(month),
       incomeMode = Value(incomeMode),
       workdays = Value(workdays);
  static Insertable<PlanMonthRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? planId,
    Expression<int>? year,
    Expression<int>? month,
    Expression<String>? incomeMode,
    Expression<int>? monthlyIncome,
    Expression<int>? dailyRate,
    Expression<int>? workdays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (planId != null) 'plan_id': planId,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (incomeMode != null) 'income_mode': incomeMode,
      if (monthlyIncome != null) 'monthly_income': monthlyIncome,
      if (dailyRate != null) 'daily_rate': dailyRate,
      if (workdays != null) 'workdays': workdays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanMonthsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? planId,
    Value<int>? year,
    Value<int>? month,
    Value<IncomeMode>? incomeMode,
    Value<int?>? monthlyIncome,
    Value<int?>? dailyRate,
    Value<int>? workdays,
    Value<int>? rowid,
  }) {
    return PlanMonthsTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      planId: planId ?? this.planId,
      year: year ?? this.year,
      month: month ?? this.month,
      incomeMode: incomeMode ?? this.incomeMode,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      dailyRate: dailyRate ?? this.dailyRate,
      workdays: workdays ?? this.workdays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (incomeMode.present) {
      map['income_mode'] = Variable<String>(
        $PlanMonthsTableTable.$converterincomeMode.toSql(incomeMode.value),
      );
    }
    if (monthlyIncome.present) {
      map['monthly_income'] = Variable<int>(monthlyIncome.value);
    }
    if (dailyRate.present) {
      map['daily_rate'] = Variable<int>(dailyRate.value);
    }
    if (workdays.present) {
      map['workdays'] = Variable<int>(workdays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanMonthsTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('dailyRate: $dailyRate, ')
          ..write('workdays: $workdays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthCategoriesTableTable extends MonthCategoriesTable
    with TableInfo<$MonthCategoriesTableTable, MonthCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthCategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_months (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _pctMeta = const VerificationMeta('pct');
  @override
  late final GeneratedColumn<int> pct = GeneratedColumn<int>(
    'pct',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monthId,
    categoryId,
    pct,
    amount,
    days,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'month_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('pct')) {
      context.handle(
        _pctMeta,
        pct.isAcceptableOrUnknown(data['pct']!, _pctMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {monthId, categoryId},
  ];
  @override
  MonthCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      pct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pct'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      ),
    );
  }

  @override
  $MonthCategoriesTableTable createAlias(String alias) {
    return $MonthCategoriesTableTable(attachedDatabase, alias);
  }
}

class MonthCategoryRow extends DataClass
    implements Insertable<MonthCategoryRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String monthId;
  final String categoryId;
  final int? pct;
  final int? amount;
  final int? days;
  const MonthCategoryRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.monthId,
    required this.categoryId,
    this.pct,
    this.amount,
    this.days,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['month_id'] = Variable<String>(monthId);
    map['category_id'] = Variable<String>(categoryId);
    if (!nullToAbsent || pct != null) {
      map['pct'] = Variable<int>(pct);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || days != null) {
      map['days'] = Variable<int>(days);
    }
    return map;
  }

  MonthCategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return MonthCategoriesTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      monthId: Value(monthId),
      categoryId: Value(categoryId),
      pct: pct == null && nullToAbsent ? const Value.absent() : Value(pct),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      days: days == null && nullToAbsent ? const Value.absent() : Value(days),
    );
  }

  factory MonthCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthCategoryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      monthId: serializer.fromJson<String>(json['monthId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      pct: serializer.fromJson<int?>(json['pct']),
      amount: serializer.fromJson<int?>(json['amount']),
      days: serializer.fromJson<int?>(json['days']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'monthId': serializer.toJson<String>(monthId),
      'categoryId': serializer.toJson<String>(categoryId),
      'pct': serializer.toJson<int?>(pct),
      'amount': serializer.toJson<int?>(amount),
      'days': serializer.toJson<int?>(days),
    };
  }

  MonthCategoryRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? monthId,
    String? categoryId,
    Value<int?> pct = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<int?> days = const Value.absent(),
  }) => MonthCategoryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    monthId: monthId ?? this.monthId,
    categoryId: categoryId ?? this.categoryId,
    pct: pct.present ? pct.value : this.pct,
    amount: amount.present ? amount.value : this.amount,
    days: days.present ? days.value : this.days,
  );
  MonthCategoryRow copyWithCompanion(MonthCategoriesTableCompanion data) {
    return MonthCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      pct: data.pct.present ? data.pct.value : this.pct,
      amount: data.amount.present ? data.amount.value : this.amount,
      days: data.days.present ? data.days.value : this.days,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthCategoryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monthId: $monthId, ')
          ..write('categoryId: $categoryId, ')
          ..write('pct: $pct, ')
          ..write('amount: $amount, ')
          ..write('days: $days')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monthId,
    categoryId,
    pct,
    amount,
    days,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthCategoryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.monthId == this.monthId &&
          other.categoryId == this.categoryId &&
          other.pct == this.pct &&
          other.amount == this.amount &&
          other.days == this.days);
}

class MonthCategoriesTableCompanion extends UpdateCompanion<MonthCategoryRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> monthId;
  final Value<String> categoryId;
  final Value<int?> pct;
  final Value<int?> amount;
  final Value<int?> days;
  final Value<int> rowid;
  const MonthCategoriesTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.monthId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.pct = const Value.absent(),
    this.amount = const Value.absent(),
    this.days = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthCategoriesTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String monthId,
    required String categoryId,
    this.pct = const Value.absent(),
    this.amount = const Value.absent(),
    this.days = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       monthId = Value(monthId),
       categoryId = Value(categoryId);
  static Insertable<MonthCategoryRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? monthId,
    Expression<String>? categoryId,
    Expression<int>? pct,
    Expression<int>? amount,
    Expression<int>? days,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (monthId != null) 'month_id': monthId,
      if (categoryId != null) 'category_id': categoryId,
      if (pct != null) 'pct': pct,
      if (amount != null) 'amount': amount,
      if (days != null) 'days': days,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthCategoriesTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? monthId,
    Value<String>? categoryId,
    Value<int?>? pct,
    Value<int?>? amount,
    Value<int?>? days,
    Value<int>? rowid,
  }) {
    return MonthCategoriesTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      monthId: monthId ?? this.monthId,
      categoryId: categoryId ?? this.categoryId,
      pct: pct ?? this.pct,
      amount: amount ?? this.amount,
      days: days ?? this.days,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (pct.present) {
      map['pct'] = Variable<int>(pct.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthCategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monthId: $monthId, ')
          ..write('categoryId: $categoryId, ')
          ..write('pct: $pct, ')
          ..write('amount: $amount, ')
          ..write('days: $days, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanEntriesTableTable extends PlanEntriesTable
    with TableInfo<$PlanEntriesTableTable, PlanEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_months (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanEntriesTableTable.$converterdate);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monthId,
    categoryId,
    date,
    note,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      date: $PlanEntriesTableTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $PlanEntriesTableTable createAlias(String alias) {
    return $PlanEntriesTableTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const DateOnlyConverter();
}

class PlanEntryRow extends DataClass implements Insertable<PlanEntryRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String monthId;
  final String categoryId;
  final DateTime date;
  final String note;
  final int amount;
  const PlanEntryRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.monthId,
    required this.categoryId,
    required this.date,
    required this.note,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['month_id'] = Variable<String>(monthId);
    map['category_id'] = Variable<String>(categoryId);
    {
      map['date'] = Variable<String>(
        $PlanEntriesTableTable.$converterdate.toSql(date),
      );
    }
    map['note'] = Variable<String>(note);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  PlanEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return PlanEntriesTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      monthId: Value(monthId),
      categoryId: Value(categoryId),
      date: Value(date),
      note: Value(note),
      amount: Value(amount),
    );
  }

  factory PlanEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanEntryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      monthId: serializer.fromJson<String>(json['monthId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'monthId': serializer.toJson<String>(monthId),
      'categoryId': serializer.toJson<String>(categoryId),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String>(note),
      'amount': serializer.toJson<int>(amount),
    };
  }

  PlanEntryRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? monthId,
    String? categoryId,
    DateTime? date,
    String? note,
    int? amount,
  }) => PlanEntryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    monthId: monthId ?? this.monthId,
    categoryId: categoryId ?? this.categoryId,
    date: date ?? this.date,
    note: note ?? this.note,
    amount: amount ?? this.amount,
  );
  PlanEntryRow copyWithCompanion(PlanEntriesTableCompanion data) {
    return PlanEntryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanEntryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monthId: $monthId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    monthId,
    categoryId,
    date,
    note,
    amount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanEntryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.monthId == this.monthId &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.note == this.note &&
          other.amount == this.amount);
}

class PlanEntriesTableCompanion extends UpdateCompanion<PlanEntryRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> monthId;
  final Value<String> categoryId;
  final Value<DateTime> date;
  final Value<String> note;
  final Value<int> amount;
  final Value<int> rowid;
  const PlanEntriesTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.monthId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanEntriesTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String monthId,
    required String categoryId,
    required DateTime date,
    required String note,
    required int amount,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       monthId = Value(monthId),
       categoryId = Value(categoryId),
       date = Value(date),
       note = Value(note),
       amount = Value(amount);
  static Insertable<PlanEntryRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? monthId,
    Expression<String>? categoryId,
    Expression<String>? date,
    Expression<String>? note,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (monthId != null) 'month_id': monthId,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanEntriesTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? monthId,
    Value<String>? categoryId,
    Value<DateTime>? date,
    Value<String>? note,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return PlanEntriesTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      monthId: monthId ?? this.monthId,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $PlanEntriesTableTable.$converterdate.toSql(date.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('monthId: $monthId, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $MonthsTableTable monthsTable = $MonthsTableTable(this);
  late final $EntriesTableTable entriesTable = $EntriesTableTable(this);
  late final $AppStateTableTable appStateTable = $AppStateTableTable(this);
  late final $PlansTableTable plansTable = $PlansTableTable(this);
  late final $CategoriesTableTable categoriesTable = $CategoriesTableTable(
    this,
  );
  late final $PlanMonthsTableTable planMonthsTable = $PlanMonthsTableTable(
    this,
  );
  late final $MonthCategoriesTableTable monthCategoriesTable =
      $MonthCategoriesTableTable(this);
  late final $PlanEntriesTableTable planEntriesTable = $PlanEntriesTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsTable,
    monthsTable,
    entriesTable,
    appStateTable,
    plansTable,
    categoriesTable,
    planMonthsTable,
    monthCategoriesTable,
    planEntriesTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'months',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      required DateTime internshipStart,
      required DateTime internshipEnd,
      required int commuteRatePerDay,
      required int maxMonthlyCommuteBudget,
      Value<int?> defaultDailyRate,
      required double defaultSavingsPct,
      required double defaultWantsPct,
      required double defaultFamilyPct,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      Value<DateTime> internshipStart,
      Value<DateTime> internshipEnd,
      Value<int> commuteRatePerDay,
      Value<int> maxMonthlyCommuteBudget,
      Value<int?> defaultDailyRate,
      Value<double> defaultSavingsPct,
      Value<double> defaultWantsPct,
      Value<double> defaultFamilyPct,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get internshipStart => $composableBuilder(
    column: $table.internshipStart,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get internshipEnd => $composableBuilder(
    column: $table.internshipEnd,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get commuteRatePerDay => $composableBuilder(
    column: $table.commuteRatePerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxMonthlyCommuteBudget => $composableBuilder(
    column: $table.maxMonthlyCommuteBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultSavingsPct => $composableBuilder(
    column: $table.defaultSavingsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultWantsPct => $composableBuilder(
    column: $table.defaultWantsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultFamilyPct => $composableBuilder(
    column: $table.defaultFamilyPct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get internshipStart => $composableBuilder(
    column: $table.internshipStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get internshipEnd => $composableBuilder(
    column: $table.internshipEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commuteRatePerDay => $composableBuilder(
    column: $table.commuteRatePerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxMonthlyCommuteBudget => $composableBuilder(
    column: $table.maxMonthlyCommuteBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultSavingsPct => $composableBuilder(
    column: $table.defaultSavingsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultWantsPct => $composableBuilder(
    column: $table.defaultWantsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultFamilyPct => $composableBuilder(
    column: $table.defaultFamilyPct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get internshipStart =>
      $composableBuilder(
        column: $table.internshipStart,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, String> get internshipEnd =>
      $composableBuilder(
        column: $table.internshipEnd,
        builder: (column) => column,
      );

  GeneratedColumn<int> get commuteRatePerDay => $composableBuilder(
    column: $table.commuteRatePerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxMonthlyCommuteBudget => $composableBuilder(
    column: $table.maxMonthlyCommuteBudget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultSavingsPct => $composableBuilder(
    column: $table.defaultSavingsPct,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultWantsPct => $composableBuilder(
    column: $table.defaultWantsPct,
    builder: (column) => column,
  );

  GeneratedColumn<double> get defaultFamilyPct => $composableBuilder(
    column: $table.defaultFamilyPct,
    builder: (column) => column,
  );
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingsRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> internshipStart = const Value.absent(),
                Value<DateTime> internshipEnd = const Value.absent(),
                Value<int> commuteRatePerDay = const Value.absent(),
                Value<int> maxMonthlyCommuteBudget = const Value.absent(),
                Value<int?> defaultDailyRate = const Value.absent(),
                Value<double> defaultSavingsPct = const Value.absent(),
                Value<double> defaultWantsPct = const Value.absent(),
                Value<double> defaultFamilyPct = const Value.absent(),
              }) => SettingsTableCompanion(
                id: id,
                internshipStart: internshipStart,
                internshipEnd: internshipEnd,
                commuteRatePerDay: commuteRatePerDay,
                maxMonthlyCommuteBudget: maxMonthlyCommuteBudget,
                defaultDailyRate: defaultDailyRate,
                defaultSavingsPct: defaultSavingsPct,
                defaultWantsPct: defaultWantsPct,
                defaultFamilyPct: defaultFamilyPct,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime internshipStart,
                required DateTime internshipEnd,
                required int commuteRatePerDay,
                required int maxMonthlyCommuteBudget,
                Value<int?> defaultDailyRate = const Value.absent(),
                required double defaultSavingsPct,
                required double defaultWantsPct,
                required double defaultFamilyPct,
              }) => SettingsTableCompanion.insert(
                id: id,
                internshipStart: internshipStart,
                internshipEnd: internshipEnd,
                commuteRatePerDay: commuteRatePerDay,
                maxMonthlyCommuteBudget: maxMonthlyCommuteBudget,
                defaultDailyRate: defaultDailyRate,
                defaultSavingsPct: defaultSavingsPct,
                defaultWantsPct: defaultWantsPct,
                defaultFamilyPct: defaultFamilyPct,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsTableTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingsRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$MonthsTableTableCreateCompanionBuilder =
    MonthsTableCompanion Function({
      Value<int> id,
      required int year,
      required int month,
      Value<int?> dailyRate,
      required int internshipDays,
      required int onsiteDays,
      required double savingsPct,
      required double wantsPct,
      required double familyPct,
    });
typedef $$MonthsTableTableUpdateCompanionBuilder =
    MonthsTableCompanion Function({
      Value<int> id,
      Value<int> year,
      Value<int> month,
      Value<int?> dailyRate,
      Value<int> internshipDays,
      Value<int> onsiteDays,
      Value<double> savingsPct,
      Value<double> wantsPct,
      Value<double> familyPct,
    });

final class $$MonthsTableTableReferences
    extends BaseReferences<_$AppDatabase, $MonthsTableTable, MonthRow> {
  $$MonthsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EntriesTableTable, List<EntryRow>>
  _entriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entriesTable,
    aliasName: 'months__id__entries__month_id',
  );

  $$EntriesTableTableProcessedTableManager get entriesTableRefs {
    final manager = $$EntriesTableTableTableManager(
      $_db,
      $_db.entriesTable,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MonthsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MonthsTableTable> {
  $$MonthsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRate => $composableBuilder(
    column: $table.dailyRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get internshipDays => $composableBuilder(
    column: $table.internshipDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onsiteDays => $composableBuilder(
    column: $table.onsiteDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savingsPct => $composableBuilder(
    column: $table.savingsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wantsPct => $composableBuilder(
    column: $table.wantsPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get familyPct => $composableBuilder(
    column: $table.familyPct,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> entriesTableRefs(
    Expression<bool> Function($$EntriesTableTableFilterComposer f) f,
  ) {
    final $$EntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entriesTable,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.entriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthsTableTable> {
  $$MonthsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRate => $composableBuilder(
    column: $table.dailyRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get internshipDays => $composableBuilder(
    column: $table.internshipDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onsiteDays => $composableBuilder(
    column: $table.onsiteDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savingsPct => $composableBuilder(
    column: $table.savingsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wantsPct => $composableBuilder(
    column: $table.wantsPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get familyPct => $composableBuilder(
    column: $table.familyPct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthsTableTable> {
  $$MonthsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get dailyRate =>
      $composableBuilder(column: $table.dailyRate, builder: (column) => column);

  GeneratedColumn<int> get internshipDays => $composableBuilder(
    column: $table.internshipDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onsiteDays => $composableBuilder(
    column: $table.onsiteDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get savingsPct => $composableBuilder(
    column: $table.savingsPct,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wantsPct =>
      $composableBuilder(column: $table.wantsPct, builder: (column) => column);

  GeneratedColumn<double> get familyPct =>
      $composableBuilder(column: $table.familyPct, builder: (column) => column);

  Expression<T> entriesTableRefs<T extends Object>(
    Expression<T> Function($$EntriesTableTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entriesTable,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.entriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthsTableTable,
          MonthRow,
          $$MonthsTableTableFilterComposer,
          $$MonthsTableTableOrderingComposer,
          $$MonthsTableTableAnnotationComposer,
          $$MonthsTableTableCreateCompanionBuilder,
          $$MonthsTableTableUpdateCompanionBuilder,
          (MonthRow, $$MonthsTableTableReferences),
          MonthRow,
          PrefetchHooks Function({bool entriesTableRefs})
        > {
  $$MonthsTableTableTableManager(_$AppDatabase db, $MonthsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int?> dailyRate = const Value.absent(),
                Value<int> internshipDays = const Value.absent(),
                Value<int> onsiteDays = const Value.absent(),
                Value<double> savingsPct = const Value.absent(),
                Value<double> wantsPct = const Value.absent(),
                Value<double> familyPct = const Value.absent(),
              }) => MonthsTableCompanion(
                id: id,
                year: year,
                month: month,
                dailyRate: dailyRate,
                internshipDays: internshipDays,
                onsiteDays: onsiteDays,
                savingsPct: savingsPct,
                wantsPct: wantsPct,
                familyPct: familyPct,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int year,
                required int month,
                Value<int?> dailyRate = const Value.absent(),
                required int internshipDays,
                required int onsiteDays,
                required double savingsPct,
                required double wantsPct,
                required double familyPct,
              }) => MonthsTableCompanion.insert(
                id: id,
                year: year,
                month: month,
                dailyRate: dailyRate,
                internshipDays: internshipDays,
                onsiteDays: onsiteDays,
                savingsPct: savingsPct,
                wantsPct: wantsPct,
                familyPct: familyPct,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthsTableTable, MonthRow>(table),
                  $$MonthsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entriesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesTableRefs) db.entriesTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesTableRefs)
                    await $_getPrefetchedDataByColumns<
                      MonthRow,
                      $MonthsTableTable,
                      EntryRow,
                      $EntriesTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$MonthsTableTableReferences
                          ._entriesTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MonthsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).entriesTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'month_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MonthsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthsTableTable,
      MonthRow,
      $$MonthsTableTableFilterComposer,
      $$MonthsTableTableOrderingComposer,
      $$MonthsTableTableAnnotationComposer,
      $$MonthsTableTableCreateCompanionBuilder,
      $$MonthsTableTableUpdateCompanionBuilder,
      (MonthRow, $$MonthsTableTableReferences),
      MonthRow,
      PrefetchHooks Function({bool entriesTableRefs})
    >;
typedef $$EntriesTableTableCreateCompanionBuilder =
    EntriesTableCompanion Function({
      Value<int> id,
      required int monthId,
      required BudgetCategory category,
      required DateTime date,
      required String note,
      required int amount,
    });
typedef $$EntriesTableTableUpdateCompanionBuilder =
    EntriesTableCompanion Function({
      Value<int> id,
      Value<int> monthId,
      Value<BudgetCategory> category,
      Value<DateTime> date,
      Value<String> note,
      Value<int> amount,
    });

final class $$EntriesTableTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTableTable, EntryRow> {
  $$EntriesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthsTableTable _monthIdTable(_$AppDatabase db) =>
      db.monthsTable.createAlias('entries__month_id__months__id');

  $$MonthsTableTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<int>('month_id')!;

    final manager = $$MonthsTableTableTableManager(
      $_db,
      $_db.monthsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTableTable> {
  $$EntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BudgetCategory, BudgetCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthsTableTableFilterComposer get monthId {
    final $$MonthsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.monthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableTableFilterComposer(
            $db: $db,
            $table: $db.monthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTableTable> {
  $$EntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthsTableTableOrderingComposer get monthId {
    final $$MonthsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.monthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableTableOrderingComposer(
            $db: $db,
            $table: $db.monthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTableTable> {
  $$EntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BudgetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$MonthsTableTableAnnotationComposer get monthId {
    final $$MonthsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.monthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.monthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTableTable,
          EntryRow,
          $$EntriesTableTableFilterComposer,
          $$EntriesTableTableOrderingComposer,
          $$EntriesTableTableAnnotationComposer,
          $$EntriesTableTableCreateCompanionBuilder,
          $$EntriesTableTableUpdateCompanionBuilder,
          (EntryRow, $$EntriesTableTableReferences),
          EntryRow,
          PrefetchHooks Function({bool monthId})
        > {
  $$EntriesTableTableTableManager(_$AppDatabase db, $EntriesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthId = const Value.absent(),
                Value<BudgetCategory> category = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> amount = const Value.absent(),
              }) => EntriesTableCompanion(
                id: id,
                monthId: monthId,
                category: category,
                date: date,
                note: note,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int monthId,
                required BudgetCategory category,
                required DateTime date,
                required String note,
                required int amount,
              }) => EntriesTableCompanion.insert(
                id: id,
                monthId: monthId,
                category: category,
                date: date,
                note: note,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTableTable, EntryRow>(table),
                  $$EntriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (monthId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthId,
                        referencedTable: $$EntriesTableTableReferences
                            ._monthIdTable(db),
                        referencedColumn: $$EntriesTableTableReferences
                            ._monthIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTableTable,
      EntryRow,
      $$EntriesTableTableFilterComposer,
      $$EntriesTableTableOrderingComposer,
      $$EntriesTableTableAnnotationComposer,
      $$EntriesTableTableCreateCompanionBuilder,
      $$EntriesTableTableUpdateCompanionBuilder,
      (EntryRow, $$EntriesTableTableReferences),
      EntryRow,
      PrefetchHooks Function({bool monthId})
    >;
typedef $$AppStateTableTableCreateCompanionBuilder =
    AppStateTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppStateTableTableUpdateCompanionBuilder =
    AppStateTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppStateTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppStateTableTable,
          AppStateRow,
          $$AppStateTableTableFilterComposer,
          $$AppStateTableTableOrderingComposer,
          $$AppStateTableTableAnnotationComposer,
          $$AppStateTableTableCreateCompanionBuilder,
          $$AppStateTableTableUpdateCompanionBuilder,
          (
            AppStateRow,
            BaseReferences<_$AppDatabase, $AppStateTableTable, AppStateRow>,
          ),
          AppStateRow,
          PrefetchHooks Function()
        > {
  $$AppStateTableTableTableManager(_$AppDatabase db, $AppStateTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStateTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppStateTableCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppStateTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppStateTableTable, AppStateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppStateTableTable,
                    AppStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppStateTableTable,
      AppStateRow,
      $$AppStateTableTableFilterComposer,
      $$AppStateTableTableOrderingComposer,
      $$AppStateTableTableAnnotationComposer,
      $$AppStateTableTableCreateCompanionBuilder,
      $$AppStateTableTableUpdateCompanionBuilder,
      (
        AppStateRow,
        BaseReferences<_$AppDatabase, $AppStateTableTable, AppStateRow>,
      ),
      AppStateRow,
      PrefetchHooks Function()
    >;
typedef $$PlansTableTableCreateCompanionBuilder = PlansTableCompanion Function({
  required String id,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  required String name,
  required DateTime startDate,
  Value<DateTime?> endDate,
  required IncomeMode incomeMode,
  Value<int?> defaultMonthlyIncome,
  Value<int?> defaultDailyRate,
  Value<int> rowid,
});
typedef $$PlansTableTableUpdateCompanionBuilder = PlansTableCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> name,
  Value<DateTime> startDate,
  Value<DateTime?> endDate,
  Value<IncomeMode> incomeMode,
  Value<int?> defaultMonthlyIncome,
  Value<int?> defaultDailyRate,
  Value<int> rowid,
});

final class $$PlansTableTableReferences
    extends BaseReferences<_$AppDatabase, $PlansTableTable, PlanRow> {
  $$PlansTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CategoriesTableTable, List<CategoryRow>>
  _categoriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.categoriesTable,
    aliasName: 'plans__id__categories__plan_id',
  );

  $$CategoriesTableTableProcessedTableManager get categoriesTableRefs {
    final manager = $$CategoriesTableTableTableManager(
      $_db,
      $_db.categoriesTable,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanMonthsTableTable, List<PlanMonthRow>>
  _planMonthsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planMonthsTable,
    aliasName: 'plans__id__plan_months__plan_id',
  );

  $$PlanMonthsTableTableProcessedTableManager get planMonthsTableRefs {
    final manager = $$PlanMonthsTableTableTableManager(
      $_db,
      $_db.planMonthsTable,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planMonthsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlansTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlansTableTable> {
  $$PlansTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get endDate =>
      $composableBuilder(
        column: $table.endDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<IncomeMode, IncomeMode, String>
  get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> categoriesTableRefs(
    Expression<bool> Function($$CategoriesTableTableFilterComposer f) f,
  ) {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planMonthsTableRefs(
    Expression<bool> Function($$PlanMonthsTableTableFilterComposer f) f,
  ) {
    final $$PlanMonthsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableFilterComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlansTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlansTableTable> {
  $$PlansTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlansTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlansTableTable> {
  $$PlansTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IncomeMode, String> get incomeMode =>
      $composableBuilder(
        column: $table.incomeMode,
        builder: (column) => column,
      );

  GeneratedColumn<int> get defaultMonthlyIncome => $composableBuilder(
    column: $table.defaultMonthlyIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDailyRate => $composableBuilder(
    column: $table.defaultDailyRate,
    builder: (column) => column,
  );

  Expression<T> categoriesTableRefs<T extends Object>(
    Expression<T> Function($$CategoriesTableTableAnnotationComposer a) f,
  ) {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planMonthsTableRefs<T extends Object>(
    Expression<T> Function($$PlanMonthsTableTableAnnotationComposer a) f,
  ) {
    final $$PlanMonthsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlansTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlansTableTable,
          PlanRow,
          $$PlansTableTableFilterComposer,
          $$PlansTableTableOrderingComposer,
          $$PlansTableTableAnnotationComposer,
          $$PlansTableTableCreateCompanionBuilder,
          $$PlansTableTableUpdateCompanionBuilder,
          (PlanRow, $$PlansTableTableReferences),
          PlanRow,
          PrefetchHooks Function({
            bool categoriesTableRefs,
            bool planMonthsTableRefs,
          })
        > {
  $$PlansTableTableTableManager(_$AppDatabase db, $PlansTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlansTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlansTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlansTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<IncomeMode> incomeMode = const Value.absent(),
                Value<int?> defaultMonthlyIncome = const Value.absent(),
                Value<int?> defaultDailyRate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                startDate: startDate,
                endDate: endDate,
                incomeMode: incomeMode,
                defaultMonthlyIncome: defaultMonthlyIncome,
                defaultDailyRate: defaultDailyRate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                required IncomeMode incomeMode,
                Value<int?> defaultMonthlyIncome = const Value.absent(),
                Value<int?> defaultDailyRate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                startDate: startDate,
                endDate: endDate,
                incomeMode: incomeMode,
                defaultMonthlyIncome: defaultMonthlyIncome,
                defaultDailyRate: defaultDailyRate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlansTableTable, PlanRow>(table),
                  $$PlansTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoriesTableRefs = false, planMonthsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoriesTableRefs) db.categoriesTable,
                    if (planMonthsTableRefs) db.planMonthsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanRow,
                          $PlansTableTable,
                          CategoryRow,
                          $CategoriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableTableReferences
                              ._categoriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableTableReferences(
                                db,
                                table,
                                p0,
                              ).categoriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planMonthsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanRow,
                          $PlansTableTable,
                          PlanMonthRow,
                          $PlanMonthsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlansTableTableReferences
                              ._planMonthsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlansTableTableReferences(
                                db,
                                table,
                                p0,
                              ).planMonthsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlansTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlansTableTable,
      PlanRow,
      $$PlansTableTableFilterComposer,
      $$PlansTableTableOrderingComposer,
      $$PlansTableTableAnnotationComposer,
      $$PlansTableTableCreateCompanionBuilder,
      $$PlansTableTableUpdateCompanionBuilder,
      (PlanRow, $$PlansTableTableReferences),
      PlanRow,
      PrefetchHooks Function({
        bool categoriesTableRefs,
        bool planMonthsTableRefs,
      })
    >;
typedef $$CategoriesTableTableCreateCompanionBuilder =
    CategoriesTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String planId,
      required String name,
      required CategoryKind kind,
      required String colorKey,
      required String iconKey,
      required int position,
      Value<int?> defaultPct,
      Value<int?> defaultAmount,
      Value<int?> ratePerDay,
      Value<int?> monthlyCap,
      Value<String?> archivedFrom,
      Value<int> rowid,
    });
typedef $$CategoriesTableTableUpdateCompanionBuilder =
    CategoriesTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> planId,
      Value<String> name,
      Value<CategoryKind> kind,
      Value<String> colorKey,
      Value<String> iconKey,
      Value<int> position,
      Value<int?> defaultPct,
      Value<int?> defaultAmount,
      Value<int?> ratePerDay,
      Value<int?> monthlyCap,
      Value<String?> archivedFrom,
      Value<int> rowid,
    });

final class $$CategoriesTableTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTableTable, CategoryRow> {
  $$CategoriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlansTableTable _planIdTable(_$AppDatabase db) =>
      db.plansTable.createAlias('categories__plan_id__plans__id');

  $$PlansTableTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$PlansTableTableTableManager(
      $_db,
      $_db.plansTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MonthCategoriesTableTable, List<MonthCategoryRow>>
  _monthCategoriesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.monthCategoriesTable,
        aliasName: 'categories__id__month_categories__category_id',
      );

  $$MonthCategoriesTableTableProcessedTableManager
  get monthCategoriesTableRefs {
    final manager = $$MonthCategoriesTableTableTableManager(
      $_db,
      $_db.monthCategoriesTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _monthCategoriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanEntriesTableTable, List<PlanEntryRow>>
  _planEntriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planEntriesTable,
    aliasName: 'categories__id__plan_entries__category_id',
  );

  $$PlanEntriesTableTableProcessedTableManager get planEntriesTableRefs {
    final manager = $$PlanEntriesTableTableTableManager(
      $_db,
      $_db.planEntriesTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoryKind, CategoryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultPct => $composableBuilder(
    column: $table.defaultPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratePerDay => $composableBuilder(
    column: $table.ratePerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyCap => $composableBuilder(
    column: $table.monthlyCap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedFrom => $composableBuilder(
    column: $table.archivedFrom,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableTableFilterComposer get planId {
    final $$PlansTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableFilterComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> monthCategoriesTableRefs(
    Expression<bool> Function($$MonthCategoriesTableTableFilterComposer f) f,
  ) {
    final $$MonthCategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.monthCategoriesTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthCategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.monthCategoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planEntriesTableRefs(
    Expression<bool> Function($$PlanEntriesTableTableFilterComposer f) f,
  ) {
    final $$PlanEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planEntriesTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.planEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultPct => $composableBuilder(
    column: $table.defaultPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratePerDay => $composableBuilder(
    column: $table.ratePerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyCap => $composableBuilder(
    column: $table.monthlyCap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedFrom => $composableBuilder(
    column: $table.archivedFrom,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableTableOrderingComposer get planId {
    final $$PlansTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableOrderingComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get colorKey =>
      $composableBuilder(column: $table.colorKey, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get defaultPct => $composableBuilder(
    column: $table.defaultPct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratePerDay => $composableBuilder(
    column: $table.ratePerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyCap => $composableBuilder(
    column: $table.monthlyCap,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedFrom => $composableBuilder(
    column: $table.archivedFrom,
    builder: (column) => column,
  );

  $$PlansTableTableAnnotationComposer get planId {
    final $$PlansTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableAnnotationComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> monthCategoriesTableRefs<T extends Object>(
    Expression<T> Function($$MonthCategoriesTableTableAnnotationComposer a) f,
  ) {
    final $$MonthCategoriesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.monthCategoriesTable,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MonthCategoriesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.monthCategoriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planEntriesTableRefs<T extends Object>(
    Expression<T> Function($$PlanEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$PlanEntriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planEntriesTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanEntriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.planEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTableTable,
          CategoryRow,
          $$CategoriesTableTableFilterComposer,
          $$CategoriesTableTableOrderingComposer,
          $$CategoriesTableTableAnnotationComposer,
          $$CategoriesTableTableCreateCompanionBuilder,
          $$CategoriesTableTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableTableReferences),
          CategoryRow,
          PrefetchHooks Function({
            bool planId,
            bool monthCategoriesTableRefs,
            bool planEntriesTableRefs,
          })
        > {
  $$CategoriesTableTableTableManager(
    _$AppDatabase db,
    $CategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<CategoryKind> kind = const Value.absent(),
                Value<String> colorKey = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> defaultPct = const Value.absent(),
                Value<int?> defaultAmount = const Value.absent(),
                Value<int?> ratePerDay = const Value.absent(),
                Value<int?> monthlyCap = const Value.absent(),
                Value<String?> archivedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                name: name,
                kind: kind,
                colorKey: colorKey,
                iconKey: iconKey,
                position: position,
                defaultPct: defaultPct,
                defaultAmount: defaultAmount,
                ratePerDay: ratePerDay,
                monthlyCap: monthlyCap,
                archivedFrom: archivedFrom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String planId,
                required String name,
                required CategoryKind kind,
                required String colorKey,
                required String iconKey,
                required int position,
                Value<int?> defaultPct = const Value.absent(),
                Value<int?> defaultAmount = const Value.absent(),
                Value<int?> ratePerDay = const Value.absent(),
                Value<int?> monthlyCap = const Value.absent(),
                Value<String?> archivedFrom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                name: name,
                kind: kind,
                colorKey: colorKey,
                iconKey: iconKey,
                position: position,
                defaultPct: defaultPct,
                defaultAmount: defaultAmount,
                ratePerDay: ratePerDay,
                monthlyCap: monthlyCap,
                archivedFrom: archivedFrom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTableTable, CategoryRow>(table),
                  $$CategoriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                monthCategoriesTableRefs = false,
                planEntriesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (monthCategoriesTableRefs) db.monthCategoriesTable,
                    if (planEntriesTableRefs) db.planEntriesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$CategoriesTableTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$CategoriesTableTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (monthCategoriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTableTable,
                          MonthCategoryRow,
                          $MonthCategoriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableTableReferences
                              ._monthCategoriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).monthCategoriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (planEntriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTableTable,
                          PlanEntryRow,
                          $PlanEntriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableTableReferences
                              ._planEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).planEntriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTableTable,
      CategoryRow,
      $$CategoriesTableTableFilterComposer,
      $$CategoriesTableTableOrderingComposer,
      $$CategoriesTableTableAnnotationComposer,
      $$CategoriesTableTableCreateCompanionBuilder,
      $$CategoriesTableTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableTableReferences),
      CategoryRow,
      PrefetchHooks Function({
        bool planId,
        bool monthCategoriesTableRefs,
        bool planEntriesTableRefs,
      })
    >;
typedef $$PlanMonthsTableTableCreateCompanionBuilder =
    PlanMonthsTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String planId,
      required int year,
      required int month,
      required IncomeMode incomeMode,
      Value<int?> monthlyIncome,
      Value<int?> dailyRate,
      required int workdays,
      Value<int> rowid,
    });
typedef $$PlanMonthsTableTableUpdateCompanionBuilder =
    PlanMonthsTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> planId,
      Value<int> year,
      Value<int> month,
      Value<IncomeMode> incomeMode,
      Value<int?> monthlyIncome,
      Value<int?> dailyRate,
      Value<int> workdays,
      Value<int> rowid,
    });

final class $$PlanMonthsTableTableReferences
    extends BaseReferences<_$AppDatabase, $PlanMonthsTableTable, PlanMonthRow> {
  $$PlanMonthsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlansTableTable _planIdTable(_$AppDatabase db) =>
      db.plansTable.createAlias('plan_months__plan_id__plans__id');

  $$PlansTableTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$PlansTableTableTableManager(
      $_db,
      $_db.plansTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MonthCategoriesTableTable, List<MonthCategoryRow>>
  _monthCategoriesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.monthCategoriesTable,
        aliasName: 'plan_months__id__month_categories__month_id',
      );

  $$MonthCategoriesTableTableProcessedTableManager
  get monthCategoriesTableRefs {
    final manager = $$MonthCategoriesTableTableTableManager(
      $_db,
      $_db.monthCategoriesTable,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _monthCategoriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanEntriesTableTable, List<PlanEntryRow>>
  _planEntriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planEntriesTable,
    aliasName: 'plan_months__id__plan_entries__month_id',
  );

  $$PlanEntriesTableTableProcessedTableManager get planEntriesTableRefs {
    final manager = $$PlanEntriesTableTableTableManager(
      $_db,
      $_db.planEntriesTable,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanMonthsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlanMonthsTableTable> {
  $$PlanMonthsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IncomeMode, IncomeMode, String>
  get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRate => $composableBuilder(
    column: $table.dailyRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get workdays => $composableBuilder(
    column: $table.workdays,
    builder: (column) => ColumnFilters(column),
  );

  $$PlansTableTableFilterComposer get planId {
    final $$PlansTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableFilterComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> monthCategoriesTableRefs(
    Expression<bool> Function($$MonthCategoriesTableTableFilterComposer f) f,
  ) {
    final $$MonthCategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.monthCategoriesTable,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthCategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.monthCategoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planEntriesTableRefs(
    Expression<bool> Function($$PlanEntriesTableTableFilterComposer f) f,
  ) {
    final $$PlanEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planEntriesTable,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.planEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanMonthsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanMonthsTableTable> {
  $$PlanMonthsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRate => $composableBuilder(
    column: $table.dailyRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get workdays => $composableBuilder(
    column: $table.workdays,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlansTableTableOrderingComposer get planId {
    final $$PlansTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableOrderingComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanMonthsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanMonthsTableTable> {
  $$PlanMonthsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IncomeMode, String> get incomeMode =>
      $composableBuilder(
        column: $table.incomeMode,
        builder: (column) => column,
      );

  GeneratedColumn<int> get monthlyIncome => $composableBuilder(
    column: $table.monthlyIncome,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyRate =>
      $composableBuilder(column: $table.dailyRate, builder: (column) => column);

  GeneratedColumn<int> get workdays =>
      $composableBuilder(column: $table.workdays, builder: (column) => column);

  $$PlansTableTableAnnotationComposer get planId {
    final $$PlansTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.plansTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableTableAnnotationComposer(
            $db: $db,
            $table: $db.plansTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> monthCategoriesTableRefs<T extends Object>(
    Expression<T> Function($$MonthCategoriesTableTableAnnotationComposer a) f,
  ) {
    final $$MonthCategoriesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.monthCategoriesTable,
          getReferencedColumn: (t) => t.monthId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MonthCategoriesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.monthCategoriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> planEntriesTableRefs<T extends Object>(
    Expression<T> Function($$PlanEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$PlanEntriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planEntriesTable,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanEntriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.planEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanMonthsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanMonthsTableTable,
          PlanMonthRow,
          $$PlanMonthsTableTableFilterComposer,
          $$PlanMonthsTableTableOrderingComposer,
          $$PlanMonthsTableTableAnnotationComposer,
          $$PlanMonthsTableTableCreateCompanionBuilder,
          $$PlanMonthsTableTableUpdateCompanionBuilder,
          (PlanMonthRow, $$PlanMonthsTableTableReferences),
          PlanMonthRow,
          PrefetchHooks Function({
            bool planId,
            bool monthCategoriesTableRefs,
            bool planEntriesTableRefs,
          })
        > {
  $$PlanMonthsTableTableTableManager(
    _$AppDatabase db,
    $PlanMonthsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanMonthsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanMonthsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanMonthsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<IncomeMode> incomeMode = const Value.absent(),
                Value<int?> monthlyIncome = const Value.absent(),
                Value<int?> dailyRate = const Value.absent(),
                Value<int> workdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanMonthsTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                year: year,
                month: month,
                incomeMode: incomeMode,
                monthlyIncome: monthlyIncome,
                dailyRate: dailyRate,
                workdays: workdays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String planId,
                required int year,
                required int month,
                required IncomeMode incomeMode,
                Value<int?> monthlyIncome = const Value.absent(),
                Value<int?> dailyRate = const Value.absent(),
                required int workdays,
                Value<int> rowid = const Value.absent(),
              }) => PlanMonthsTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                year: year,
                month: month,
                incomeMode: incomeMode,
                monthlyIncome: monthlyIncome,
                dailyRate: dailyRate,
                workdays: workdays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanMonthsTableTable, PlanMonthRow>(table),
                  $$PlanMonthsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                monthCategoriesTableRefs = false,
                planEntriesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (monthCategoriesTableRefs) db.monthCategoriesTable,
                    if (planEntriesTableRefs) db.planEntriesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanMonthsTableTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanMonthsTableTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (monthCategoriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanMonthRow,
                          $PlanMonthsTableTable,
                          MonthCategoryRow,
                          $MonthCategoriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanMonthsTableTableReferences
                              ._monthCategoriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanMonthsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).monthCategoriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                      if (planEntriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanMonthRow,
                          $PlanMonthsTableTable,
                          PlanEntryRow,
                          $PlanEntriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanMonthsTableTableReferences
                              ._planEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanMonthsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).planEntriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlanMonthsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanMonthsTableTable,
      PlanMonthRow,
      $$PlanMonthsTableTableFilterComposer,
      $$PlanMonthsTableTableOrderingComposer,
      $$PlanMonthsTableTableAnnotationComposer,
      $$PlanMonthsTableTableCreateCompanionBuilder,
      $$PlanMonthsTableTableUpdateCompanionBuilder,
      (PlanMonthRow, $$PlanMonthsTableTableReferences),
      PlanMonthRow,
      PrefetchHooks Function({
        bool planId,
        bool monthCategoriesTableRefs,
        bool planEntriesTableRefs,
      })
    >;
typedef $$MonthCategoriesTableTableCreateCompanionBuilder =
    MonthCategoriesTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String monthId,
      required String categoryId,
      Value<int?> pct,
      Value<int?> amount,
      Value<int?> days,
      Value<int> rowid,
    });
typedef $$MonthCategoriesTableTableUpdateCompanionBuilder =
    MonthCategoriesTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> monthId,
      Value<String> categoryId,
      Value<int?> pct,
      Value<int?> amount,
      Value<int?> days,
      Value<int> rowid,
    });

final class $$MonthCategoriesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MonthCategoriesTableTable,
          MonthCategoryRow
        > {
  $$MonthCategoriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlanMonthsTableTable _monthIdTable(_$AppDatabase db) => db
      .planMonthsTable
      .createAlias('month_categories__month_id__plan_months__id');

  $$PlanMonthsTableTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$PlanMonthsTableTableTableManager(
      $_db,
      $_db.planMonthsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTableTable _categoryIdTable(_$AppDatabase db) => db
      .categoriesTable
      .createAlias('month_categories__category_id__categories__id');

  $$CategoriesTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableTableManager(
      $_db,
      $_db.categoriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MonthCategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTableTable> {
  $$MonthCategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pct => $composableBuilder(
    column: $table.pct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  $$PlanMonthsTableTableFilterComposer get monthId {
    final $$PlanMonthsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableFilterComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthCategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTableTable> {
  $$MonthCategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pct => $composableBuilder(
    column: $table.pct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlanMonthsTableTableOrderingComposer get monthId {
    final $$PlanMonthsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableOrderingComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthCategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthCategoriesTableTable> {
  $$MonthCategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get pct =>
      $composableBuilder(column: $table.pct, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  $$PlanMonthsTableTableAnnotationComposer get monthId {
    final $$PlanMonthsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthCategoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthCategoriesTableTable,
          MonthCategoryRow,
          $$MonthCategoriesTableTableFilterComposer,
          $$MonthCategoriesTableTableOrderingComposer,
          $$MonthCategoriesTableTableAnnotationComposer,
          $$MonthCategoriesTableTableCreateCompanionBuilder,
          $$MonthCategoriesTableTableUpdateCompanionBuilder,
          (MonthCategoryRow, $$MonthCategoriesTableTableReferences),
          MonthCategoryRow,
          PrefetchHooks Function({bool monthId, bool categoryId})
        > {
  $$MonthCategoriesTableTableTableManager(
    _$AppDatabase db,
    $MonthCategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthCategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthCategoriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MonthCategoriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int?> pct = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int?> days = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthCategoriesTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monthId: monthId,
                categoryId: categoryId,
                pct: pct,
                amount: amount,
                days: days,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String monthId,
                required String categoryId,
                Value<int?> pct = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int?> days = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthCategoriesTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monthId: monthId,
                categoryId: categoryId,
                pct: pct,
                amount: amount,
                days: days,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthCategoriesTableTable, MonthCategoryRow>(
                    table,
                  ),
                  $$MonthCategoriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthId = false, categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (monthId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthId,
                        referencedTable: $$MonthCategoriesTableTableReferences
                            ._monthIdTable(db),
                        referencedColumn: $$MonthCategoriesTableTableReferences
                            ._monthIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$MonthCategoriesTableTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$MonthCategoriesTableTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MonthCategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthCategoriesTableTable,
      MonthCategoryRow,
      $$MonthCategoriesTableTableFilterComposer,
      $$MonthCategoriesTableTableOrderingComposer,
      $$MonthCategoriesTableTableAnnotationComposer,
      $$MonthCategoriesTableTableCreateCompanionBuilder,
      $$MonthCategoriesTableTableUpdateCompanionBuilder,
      (MonthCategoryRow, $$MonthCategoriesTableTableReferences),
      MonthCategoryRow,
      PrefetchHooks Function({bool monthId, bool categoryId})
    >;
typedef $$PlanEntriesTableTableCreateCompanionBuilder =
    PlanEntriesTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String monthId,
      required String categoryId,
      required DateTime date,
      required String note,
      required int amount,
      Value<int> rowid,
    });
typedef $$PlanEntriesTableTableUpdateCompanionBuilder =
    PlanEntriesTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> monthId,
      Value<String> categoryId,
      Value<DateTime> date,
      Value<String> note,
      Value<int> amount,
      Value<int> rowid,
    });

final class $$PlanEntriesTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $PlanEntriesTableTable, PlanEntryRow> {
  $$PlanEntriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlanMonthsTableTable _monthIdTable(_$AppDatabase db) =>
      db.planMonthsTable.createAlias('plan_entries__month_id__plan_months__id');

  $$PlanMonthsTableTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$PlanMonthsTableTableTableManager(
      $_db,
      $_db.planMonthsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTableTable _categoryIdTable(_$AppDatabase db) => db
      .categoriesTable
      .createAlias('plan_entries__category_id__categories__id');

  $$CategoriesTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableTableManager(
      $_db,
      $_db.categoriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlanEntriesTableTable> {
  $$PlanEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$PlanMonthsTableTableFilterComposer get monthId {
    final $$PlanMonthsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableFilterComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanEntriesTableTable> {
  $$PlanEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlanMonthsTableTableOrderingComposer get monthId {
    final $$PlanMonthsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableOrderingComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanEntriesTableTable> {
  $$PlanEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$PlanMonthsTableTableAnnotationComposer get monthId {
    final $$PlanMonthsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.planMonthsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanMonthsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.planMonthsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanEntriesTableTable,
          PlanEntryRow,
          $$PlanEntriesTableTableFilterComposer,
          $$PlanEntriesTableTableOrderingComposer,
          $$PlanEntriesTableTableAnnotationComposer,
          $$PlanEntriesTableTableCreateCompanionBuilder,
          $$PlanEntriesTableTableUpdateCompanionBuilder,
          (PlanEntryRow, $$PlanEntriesTableTableReferences),
          PlanEntryRow,
          PrefetchHooks Function({bool monthId, bool categoryId})
        > {
  $$PlanEntriesTableTableTableManager(
    _$AppDatabase db,
    $PlanEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanEntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanEntriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanEntriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanEntriesTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monthId: monthId,
                categoryId: categoryId,
                date: date,
                note: note,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String monthId,
                required String categoryId,
                required DateTime date,
                required String note,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => PlanEntriesTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                monthId: monthId,
                categoryId: categoryId,
                date: date,
                note: note,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanEntriesTableTable, PlanEntryRow>(table),
                  $$PlanEntriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthId = false, categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (monthId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthId,
                        referencedTable: $$PlanEntriesTableTableReferences
                            ._monthIdTable(db),
                        referencedColumn: $$PlanEntriesTableTableReferences
                            ._monthIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$PlanEntriesTableTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$PlanEntriesTableTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlanEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanEntriesTableTable,
      PlanEntryRow,
      $$PlanEntriesTableTableFilterComposer,
      $$PlanEntriesTableTableOrderingComposer,
      $$PlanEntriesTableTableAnnotationComposer,
      $$PlanEntriesTableTableCreateCompanionBuilder,
      $$PlanEntriesTableTableUpdateCompanionBuilder,
      (PlanEntryRow, $$PlanEntriesTableTableReferences),
      PlanEntryRow,
      PrefetchHooks Function({bool monthId, bool categoryId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
  $$MonthsTableTableTableManager get monthsTable =>
      $$MonthsTableTableTableManager(_db, _db.monthsTable);
  $$EntriesTableTableTableManager get entriesTable =>
      $$EntriesTableTableTableManager(_db, _db.entriesTable);
  $$AppStateTableTableTableManager get appStateTable =>
      $$AppStateTableTableTableManager(_db, _db.appStateTable);
  $$PlansTableTableTableManager get plansTable =>
      $$PlansTableTableTableManager(_db, _db.plansTable);
  $$CategoriesTableTableTableManager get categoriesTable =>
      $$CategoriesTableTableTableManager(_db, _db.categoriesTable);
  $$PlanMonthsTableTableTableManager get planMonthsTable =>
      $$PlanMonthsTableTableTableManager(_db, _db.planMonthsTable);
  $$MonthCategoriesTableTableTableManager get monthCategoriesTable =>
      $$MonthCategoriesTableTableTableManager(_db, _db.monthCategoriesTable);
  $$PlanEntriesTableTableTableManager get planEntriesTable =>
      $$PlanEntriesTableTableTableManager(_db, _db.planEntriesTable);
}
