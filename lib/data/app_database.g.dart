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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  late final $MonthsTableTable monthsTable = $MonthsTableTable(this);
  late final $EntriesTableTable entriesTable = $EntriesTableTable(this);
  late final $AppStateTableTable appStateTable = $AppStateTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settingsTable,
    monthsTable,
    entriesTable,
    appStateTable,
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
}
