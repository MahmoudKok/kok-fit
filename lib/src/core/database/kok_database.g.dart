// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kok_database.dart';

// ignore_for_file: type=lint
class $WeightMeasurementsTable extends WeightMeasurements
    with TableInfo<$WeightMeasurementsTable, WeightMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightMeasurementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _weightGramsMeta = const VerificationMeta(
    'weightGrams',
  );
  @override
  late final GeneratedColumn<int> weightGrams = GeneratedColumn<int>(
    'weight_grams',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (typeof(weight_grams) = \'integer\' AND weight_grams > 0)',
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> measuredAt =
      GeneratedColumn<int>(
        'measured_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeightMeasurementsTable.$convertermeasuredAt);
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (local_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(local_date, \'+0 days\') IS local_date)',
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeightMeasurementsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WeightMeasurementsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weightGrams,
    measuredAt,
    localDate,
    utcOffsetMinutes,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_grams')) {
      context.handle(
        _weightGramsMeta,
        weightGrams.isAcceptableOrUnknown(
          data['weight_grams']!,
          _weightGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightGramsMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight_grams'],
      )!,
      measuredAt: $WeightMeasurementsTable.$convertermeasuredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}measured_at'],
        )!,
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: $WeightMeasurementsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $WeightMeasurementsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $WeightMeasurementsTable createAlias(String alias) {
    return $WeightMeasurementsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertermeasuredAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcTimestampConverter();
}

class WeightMeasurement extends DataClass
    implements Insertable<WeightMeasurement> {
  final int id;
  final int weightGrams;
  final DateTime measuredAt;
  final String localDate;
  final int utcOffsetMinutes;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WeightMeasurement({
    required this.id,
    required this.weightGrams,
    required this.measuredAt,
    required this.localDate,
    required this.utcOffsetMinutes,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['weight_grams'] = Variable<int>(weightGrams);
    {
      map['measured_at'] = Variable<int>(
        $WeightMeasurementsTable.$convertermeasuredAt.toSql(measuredAt),
      );
    }
    map['local_date'] = Variable<String>(localDate);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['created_at'] = Variable<int>(
        $WeightMeasurementsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $WeightMeasurementsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  WeightMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return WeightMeasurementsCompanion(
      id: Value(id),
      weightGrams: Value(weightGrams),
      measuredAt: Value(measuredAt),
      localDate: Value(localDate),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WeightMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightMeasurement(
      id: serializer.fromJson<int>(json['id']),
      weightGrams: serializer.fromJson<int>(json['weightGrams']),
      measuredAt: serializer.fromJson<DateTime>(json['measuredAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weightGrams': serializer.toJson<int>(weightGrams),
      'measuredAt': serializer.toJson<DateTime>(measuredAt),
      'localDate': serializer.toJson<String>(localDate),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WeightMeasurement copyWith({
    int? id,
    int? weightGrams,
    DateTime? measuredAt,
    String? localDate,
    int? utcOffsetMinutes,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WeightMeasurement(
    id: id ?? this.id,
    weightGrams: weightGrams ?? this.weightGrams,
    measuredAt: measuredAt ?? this.measuredAt,
    localDate: localDate ?? this.localDate,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WeightMeasurement copyWithCompanion(WeightMeasurementsCompanion data) {
    return WeightMeasurement(
      id: data.id.present ? data.id.value : this.id,
      weightGrams: data.weightGrams.present
          ? data.weightGrams.value
          : this.weightGrams,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightMeasurement(')
          ..write('id: $id, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    weightGrams,
    measuredAt,
    localDate,
    utcOffsetMinutes,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightMeasurement &&
          other.id == this.id &&
          other.weightGrams == this.weightGrams &&
          other.measuredAt == this.measuredAt &&
          other.localDate == this.localDate &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WeightMeasurementsCompanion extends UpdateCompanion<WeightMeasurement> {
  final Value<int> id;
  final Value<int> weightGrams;
  final Value<DateTime> measuredAt;
  final Value<String> localDate;
  final Value<int> utcOffsetMinutes;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const WeightMeasurementsCompanion({
    this.id = const Value.absent(),
    this.weightGrams = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WeightMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required int weightGrams,
    required DateTime measuredAt,
    required String localDate,
    required int utcOffsetMinutes,
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : weightGrams = Value(weightGrams),
       measuredAt = Value(measuredAt),
       localDate = Value(localDate),
       utcOffsetMinutes = Value(utcOffsetMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WeightMeasurement> custom({
    Expression<int>? id,
    Expression<int>? weightGrams,
    Expression<int>? measuredAt,
    Expression<String>? localDate,
    Expression<int>? utcOffsetMinutes,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weightGrams != null) 'weight_grams': weightGrams,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (localDate != null) 'local_date': localDate,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WeightMeasurementsCompanion copyWith({
    Value<int>? id,
    Value<int>? weightGrams,
    Value<DateTime>? measuredAt,
    Value<String>? localDate,
    Value<int>? utcOffsetMinutes,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return WeightMeasurementsCompanion(
      id: id ?? this.id,
      weightGrams: weightGrams ?? this.weightGrams,
      measuredAt: measuredAt ?? this.measuredAt,
      localDate: localDate ?? this.localDate,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightGrams.present) {
      map['weight_grams'] = Variable<int>(weightGrams.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<int>(
        $WeightMeasurementsTable.$convertermeasuredAt.toSql(measuredAt.value),
      );
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $WeightMeasurementsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $WeightMeasurementsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('weightGrams: $weightGrams, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HealthCategoriesTable extends HealthCategories
    with TableInfo<$HealthCategoriesTable, HealthCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, label},
  ];
  @override
  HealthCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
    );
  }

  @override
  $HealthCategoriesTable createAlias(String alias) {
    return $HealthCategoriesTable(attachedDatabase, alias);
  }
}

class HealthCategory extends DataClass implements Insertable<HealthCategory> {
  final int id;
  final String kind;
  final String label;
  const HealthCategory({
    required this.id,
    required this.kind,
    required this.label,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    return map;
  }

  HealthCategoriesCompanion toCompanion(bool nullToAbsent) {
    return HealthCategoriesCompanion(
      id: Value(id),
      kind: Value(kind),
      label: Value(label),
    );
  }

  factory HealthCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthCategory(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
    };
  }

  HealthCategory copyWith({int? id, String? kind, String? label}) =>
      HealthCategory(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        label: label ?? this.label,
      );
  HealthCategory copyWithCompanion(HealthCategoriesCompanion data) {
    return HealthCategory(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthCategory(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthCategory &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.label == this.label);
}

class HealthCategoriesCompanion extends UpdateCompanion<HealthCategory> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> label;
  const HealthCategoriesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
  });
  HealthCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String label,
  }) : kind = Value(kind),
       label = Value(label);
  static Insertable<HealthCategory> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? label,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
    });
  }

  HealthCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? label,
  }) {
    return HealthCategoriesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }
}

class $MealRecordsTable extends MealRecords
    with TableInfo<$MealRecordsTable, MealRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _categoryLabelMeta = const VerificationMeta(
    'categoryLabel',
  );
  @override
  late final GeneratedColumn<String> categoryLabel = GeneratedColumn<String>(
    'category_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<int> calories = GeneratedColumn<int>(
    'calories',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMilligramsMeta = const VerificationMeta(
    'proteinMilligrams',
  );
  @override
  late final GeneratedColumn<int> proteinMilligrams = GeneratedColumn<int>(
    'protein_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbohydrateMilligramsMeta =
      const VerificationMeta('carbohydrateMilligrams');
  @override
  late final GeneratedColumn<int> carbohydrateMilligrams = GeneratedColumn<int>(
    'carbohydrate_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMilligramsMeta = const VerificationMeta(
    'fatMilligrams',
  );
  @override
  late final GeneratedColumn<int> fatMilligrams = GeneratedColumn<int>(
    'fat_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMillisMeta = const VerificationMeta(
    'quantityMillis',
  );
  @override
  late final GeneratedColumn<int> quantityMillis = GeneratedColumn<int>(
    'quantity_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMillisMeta = const VerificationMeta(
    'priceMillis',
  );
  @override
  late final GeneratedColumn<int> priceMillis = GeneratedColumn<int>(
    'price_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> occurredAt =
      GeneratedColumn<int>(
        'occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealRecordsTable.$converteroccurredAt);
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealRecordsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealRecordsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    categoryLabel,
    calories,
    proteinMilligrams,
    carbohydrateMilligrams,
    fatMilligrams,
    quantityMillis,
    quantityUnit,
    priceMillis,
    currency,
    note,
    occurredAt,
    localDate,
    utcOffsetMinutes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_label')) {
      context.handle(
        _categoryLabelMeta,
        categoryLabel.isAcceptableOrUnknown(
          data['category_label']!,
          _categoryLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryLabelMeta);
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein_milligrams')) {
      context.handle(
        _proteinMilligramsMeta,
        proteinMilligrams.isAcceptableOrUnknown(
          data['protein_milligrams']!,
          _proteinMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('carbohydrate_milligrams')) {
      context.handle(
        _carbohydrateMilligramsMeta,
        carbohydrateMilligrams.isAcceptableOrUnknown(
          data['carbohydrate_milligrams']!,
          _carbohydrateMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('fat_milligrams')) {
      context.handle(
        _fatMilligramsMeta,
        fatMilligrams.isAcceptableOrUnknown(
          data['fat_milligrams']!,
          _fatMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('quantity_millis')) {
      context.handle(
        _quantityMillisMeta,
        quantityMillis.isAcceptableOrUnknown(
          data['quantity_millis']!,
          _quantityMillisMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('price_millis')) {
      context.handle(
        _priceMillisMeta,
        priceMillis.isAcceptableOrUnknown(
          data['price_millis']!,
          _priceMillisMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_label'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calories'],
      ),
      proteinMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_milligrams'],
      ),
      carbohydrateMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbohydrate_milligrams'],
      ),
      fatMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_milligrams'],
      ),
      quantityMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_millis'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      priceMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_millis'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: $MealRecordsTable.$converteroccurredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}occurred_at'],
        )!,
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      createdAt: $MealRecordsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MealRecordsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $MealRecordsTable createAlias(String alias) {
    return $MealRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteroccurredAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcTimestampConverter();
}

class MealRecord extends DataClass implements Insertable<MealRecord> {
  final int id;
  final String name;
  final String categoryId;
  final String categoryLabel;
  final int? calories;
  final int? proteinMilligrams;
  final int? carbohydrateMilligrams;
  final int? fatMilligrams;
  final int? quantityMillis;
  final String? quantityUnit;
  final int? priceMillis;
  final String? currency;
  final String? note;
  final DateTime occurredAt;
  final String localDate;
  final int utcOffsetMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MealRecord({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryLabel,
    this.calories,
    this.proteinMilligrams,
    this.carbohydrateMilligrams,
    this.fatMilligrams,
    this.quantityMillis,
    this.quantityUnit,
    this.priceMillis,
    this.currency,
    this.note,
    required this.occurredAt,
    required this.localDate,
    required this.utcOffsetMinutes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    map['category_label'] = Variable<String>(categoryLabel);
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<int>(calories);
    }
    if (!nullToAbsent || proteinMilligrams != null) {
      map['protein_milligrams'] = Variable<int>(proteinMilligrams);
    }
    if (!nullToAbsent || carbohydrateMilligrams != null) {
      map['carbohydrate_milligrams'] = Variable<int>(carbohydrateMilligrams);
    }
    if (!nullToAbsent || fatMilligrams != null) {
      map['fat_milligrams'] = Variable<int>(fatMilligrams);
    }
    if (!nullToAbsent || quantityMillis != null) {
      map['quantity_millis'] = Variable<int>(quantityMillis);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    if (!nullToAbsent || priceMillis != null) {
      map['price_millis'] = Variable<int>(priceMillis);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['occurred_at'] = Variable<int>(
        $MealRecordsTable.$converteroccurredAt.toSql(occurredAt),
      );
    }
    map['local_date'] = Variable<String>(localDate);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    {
      map['created_at'] = Variable<int>(
        $MealRecordsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MealRecordsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  MealRecordsCompanion toCompanion(bool nullToAbsent) {
    return MealRecordsCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: Value(categoryId),
      categoryLabel: Value(categoryLabel),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      proteinMilligrams: proteinMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinMilligrams),
      carbohydrateMilligrams: carbohydrateMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(carbohydrateMilligrams),
      fatMilligrams: fatMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(fatMilligrams),
      quantityMillis: quantityMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityMillis),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      priceMillis: priceMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMillis),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      localDate: Value(localDate),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MealRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealRecord(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryLabel: serializer.fromJson<String>(json['categoryLabel']),
      calories: serializer.fromJson<int?>(json['calories']),
      proteinMilligrams: serializer.fromJson<int?>(json['proteinMilligrams']),
      carbohydrateMilligrams: serializer.fromJson<int?>(
        json['carbohydrateMilligrams'],
      ),
      fatMilligrams: serializer.fromJson<int?>(json['fatMilligrams']),
      quantityMillis: serializer.fromJson<int?>(json['quantityMillis']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      priceMillis: serializer.fromJson<int?>(json['priceMillis']),
      currency: serializer.fromJson<String?>(json['currency']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryLabel': serializer.toJson<String>(categoryLabel),
      'calories': serializer.toJson<int?>(calories),
      'proteinMilligrams': serializer.toJson<int?>(proteinMilligrams),
      'carbohydrateMilligrams': serializer.toJson<int?>(carbohydrateMilligrams),
      'fatMilligrams': serializer.toJson<int?>(fatMilligrams),
      'quantityMillis': serializer.toJson<int?>(quantityMillis),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'priceMillis': serializer.toJson<int?>(priceMillis),
      'currency': serializer.toJson<String?>(currency),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'localDate': serializer.toJson<String>(localDate),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MealRecord copyWith({
    int? id,
    String? name,
    String? categoryId,
    String? categoryLabel,
    Value<int?> calories = const Value.absent(),
    Value<int?> proteinMilligrams = const Value.absent(),
    Value<int?> carbohydrateMilligrams = const Value.absent(),
    Value<int?> fatMilligrams = const Value.absent(),
    Value<int?> quantityMillis = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    Value<int?> priceMillis = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    String? localDate,
    int? utcOffsetMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MealRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    categoryLabel: categoryLabel ?? this.categoryLabel,
    calories: calories.present ? calories.value : this.calories,
    proteinMilligrams: proteinMilligrams.present
        ? proteinMilligrams.value
        : this.proteinMilligrams,
    carbohydrateMilligrams: carbohydrateMilligrams.present
        ? carbohydrateMilligrams.value
        : this.carbohydrateMilligrams,
    fatMilligrams: fatMilligrams.present
        ? fatMilligrams.value
        : this.fatMilligrams,
    quantityMillis: quantityMillis.present
        ? quantityMillis.value
        : this.quantityMillis,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    priceMillis: priceMillis.present ? priceMillis.value : this.priceMillis,
    currency: currency.present ? currency.value : this.currency,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    localDate: localDate ?? this.localDate,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MealRecord copyWithCompanion(MealRecordsCompanion data) {
    return MealRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryLabel: data.categoryLabel.present
          ? data.categoryLabel.value
          : this.categoryLabel,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinMilligrams: data.proteinMilligrams.present
          ? data.proteinMilligrams.value
          : this.proteinMilligrams,
      carbohydrateMilligrams: data.carbohydrateMilligrams.present
          ? data.carbohydrateMilligrams.value
          : this.carbohydrateMilligrams,
      fatMilligrams: data.fatMilligrams.present
          ? data.fatMilligrams.value
          : this.fatMilligrams,
      quantityMillis: data.quantityMillis.present
          ? data.quantityMillis.value
          : this.quantityMillis,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      priceMillis: data.priceMillis.present
          ? data.priceMillis.value
          : this.priceMillis,
      currency: data.currency.present ? data.currency.value : this.currency,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinMilligrams: $proteinMilligrams, ')
          ..write('carbohydrateMilligrams: $carbohydrateMilligrams, ')
          ..write('fatMilligrams: $fatMilligrams, ')
          ..write('quantityMillis: $quantityMillis, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('priceMillis: $priceMillis, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryId,
    categoryLabel,
    calories,
    proteinMilligrams,
    carbohydrateMilligrams,
    fatMilligrams,
    quantityMillis,
    quantityUnit,
    priceMillis,
    currency,
    note,
    occurredAt,
    localDate,
    utcOffsetMinutes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.categoryLabel == this.categoryLabel &&
          other.calories == this.calories &&
          other.proteinMilligrams == this.proteinMilligrams &&
          other.carbohydrateMilligrams == this.carbohydrateMilligrams &&
          other.fatMilligrams == this.fatMilligrams &&
          other.quantityMillis == this.quantityMillis &&
          other.quantityUnit == this.quantityUnit &&
          other.priceMillis == this.priceMillis &&
          other.currency == this.currency &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.localDate == this.localDate &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MealRecordsCompanion extends UpdateCompanion<MealRecord> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<String> categoryLabel;
  final Value<int?> calories;
  final Value<int?> proteinMilligrams;
  final Value<int?> carbohydrateMilligrams;
  final Value<int?> fatMilligrams;
  final Value<int?> quantityMillis;
  final Value<String?> quantityUnit;
  final Value<int?> priceMillis;
  final Value<String?> currency;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<String> localDate;
  final Value<int> utcOffsetMinutes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MealRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryLabel = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinMilligrams = const Value.absent(),
    this.carbohydrateMilligrams = const Value.absent(),
    this.fatMilligrams = const Value.absent(),
    this.quantityMillis = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.priceMillis = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MealRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String categoryId,
    required String categoryLabel,
    this.calories = const Value.absent(),
    this.proteinMilligrams = const Value.absent(),
    this.carbohydrateMilligrams = const Value.absent(),
    this.fatMilligrams = const Value.absent(),
    this.quantityMillis = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.priceMillis = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime occurredAt,
    required String localDate,
    required int utcOffsetMinutes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       categoryId = Value(categoryId),
       categoryLabel = Value(categoryLabel),
       occurredAt = Value(occurredAt),
       localDate = Value(localDate),
       utcOffsetMinutes = Value(utcOffsetMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MealRecord> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? categoryLabel,
    Expression<int>? calories,
    Expression<int>? proteinMilligrams,
    Expression<int>? carbohydrateMilligrams,
    Expression<int>? fatMilligrams,
    Expression<int>? quantityMillis,
    Expression<String>? quantityUnit,
    Expression<int>? priceMillis,
    Expression<String>? currency,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<String>? localDate,
    Expression<int>? utcOffsetMinutes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryLabel != null) 'category_label': categoryLabel,
      if (calories != null) 'calories': calories,
      if (proteinMilligrams != null) 'protein_milligrams': proteinMilligrams,
      if (carbohydrateMilligrams != null)
        'carbohydrate_milligrams': carbohydrateMilligrams,
      if (fatMilligrams != null) 'fat_milligrams': fatMilligrams,
      if (quantityMillis != null) 'quantity_millis': quantityMillis,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (priceMillis != null) 'price_millis': priceMillis,
      if (currency != null) 'currency': currency,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (localDate != null) 'local_date': localDate,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MealRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? categoryId,
    Value<String>? categoryLabel,
    Value<int?>? calories,
    Value<int?>? proteinMilligrams,
    Value<int?>? carbohydrateMilligrams,
    Value<int?>? fatMilligrams,
    Value<int?>? quantityMillis,
    Value<String?>? quantityUnit,
    Value<int?>? priceMillis,
    Value<String?>? currency,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<String>? localDate,
    Value<int>? utcOffsetMinutes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MealRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      calories: calories ?? this.calories,
      proteinMilligrams: proteinMilligrams ?? this.proteinMilligrams,
      carbohydrateMilligrams:
          carbohydrateMilligrams ?? this.carbohydrateMilligrams,
      fatMilligrams: fatMilligrams ?? this.fatMilligrams,
      quantityMillis: quantityMillis ?? this.quantityMillis,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      priceMillis: priceMillis ?? this.priceMillis,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      localDate: localDate ?? this.localDate,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryLabel.present) {
      map['category_label'] = Variable<String>(categoryLabel.value);
    }
    if (calories.present) {
      map['calories'] = Variable<int>(calories.value);
    }
    if (proteinMilligrams.present) {
      map['protein_milligrams'] = Variable<int>(proteinMilligrams.value);
    }
    if (carbohydrateMilligrams.present) {
      map['carbohydrate_milligrams'] = Variable<int>(
        carbohydrateMilligrams.value,
      );
    }
    if (fatMilligrams.present) {
      map['fat_milligrams'] = Variable<int>(fatMilligrams.value);
    }
    if (quantityMillis.present) {
      map['quantity_millis'] = Variable<int>(quantityMillis.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (priceMillis.present) {
      map['price_millis'] = Variable<int>(priceMillis.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(
        $MealRecordsTable.$converteroccurredAt.toSql(occurredAt.value),
      );
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MealRecordsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MealRecordsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinMilligrams: $proteinMilligrams, ')
          ..write('carbohydrateMilligrams: $carbohydrateMilligrams, ')
          ..write('fatMilligrams: $fatMilligrams, ')
          ..write('quantityMillis: $quantityMillis, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('priceMillis: $priceMillis, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ActivityRecordsTable extends ActivityRecords
    with TableInfo<$ActivityRecordsTable, ActivityRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _categoryLabelMeta = const VerificationMeta(
    'categoryLabel',
  );
  @override
  late final GeneratedColumn<String> categoryLabel = GeneratedColumn<String>(
    'category_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caloriesBurnedMeta = const VerificationMeta(
    'caloriesBurned',
  );
  @override
  late final GeneratedColumn<int> caloriesBurned = GeneratedColumn<int>(
    'calories_burned',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMetresMeta = const VerificationMeta(
    'distanceMetres',
  );
  @override
  late final GeneratedColumn<int> distanceMetres = GeneratedColumn<int>(
    'distance_metres',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<String> intensity = GeneratedColumn<String>(
    'intensity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> occurredAt =
      GeneratedColumn<int>(
        'occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ActivityRecordsTable.$converteroccurredAt);
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ActivityRecordsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ActivityRecordsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    categoryLabel,
    durationMinutes,
    caloriesBurned,
    distanceMetres,
    intensity,
    note,
    occurredAt,
    localDate,
    utcOffsetMinutes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_label')) {
      context.handle(
        _categoryLabelMeta,
        categoryLabel.isAcceptableOrUnknown(
          data['category_label']!,
          _categoryLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryLabelMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('calories_burned')) {
      context.handle(
        _caloriesBurnedMeta,
        caloriesBurned.isAcceptableOrUnknown(
          data['calories_burned']!,
          _caloriesBurnedMeta,
        ),
      );
    }
    if (data.containsKey('distance_metres')) {
      context.handle(
        _distanceMetresMeta,
        distanceMetres.isAcceptableOrUnknown(
          data['distance_metres']!,
          _distanceMetresMeta,
        ),
      );
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_label'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      caloriesBurned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calories_burned'],
      ),
      distanceMetres: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_metres'],
      ),
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intensity'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: $ActivityRecordsTable.$converteroccurredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}occurred_at'],
        )!,
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      createdAt: $ActivityRecordsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ActivityRecordsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $ActivityRecordsTable createAlias(String alias) {
    return $ActivityRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteroccurredAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcTimestampConverter();
}

class ActivityRecord extends DataClass implements Insertable<ActivityRecord> {
  final int id;
  final String name;
  final String categoryId;
  final String categoryLabel;
  final int durationMinutes;
  final int? caloriesBurned;
  final int? distanceMetres;
  final String? intensity;
  final String? note;
  final DateTime occurredAt;
  final String localDate;
  final int utcOffsetMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ActivityRecord({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryLabel,
    required this.durationMinutes,
    this.caloriesBurned,
    this.distanceMetres,
    this.intensity,
    this.note,
    required this.occurredAt,
    required this.localDate,
    required this.utcOffsetMinutes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    map['category_label'] = Variable<String>(categoryLabel);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    if (!nullToAbsent || caloriesBurned != null) {
      map['calories_burned'] = Variable<int>(caloriesBurned);
    }
    if (!nullToAbsent || distanceMetres != null) {
      map['distance_metres'] = Variable<int>(distanceMetres);
    }
    if (!nullToAbsent || intensity != null) {
      map['intensity'] = Variable<String>(intensity);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['occurred_at'] = Variable<int>(
        $ActivityRecordsTable.$converteroccurredAt.toSql(occurredAt),
      );
    }
    map['local_date'] = Variable<String>(localDate);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    {
      map['created_at'] = Variable<int>(
        $ActivityRecordsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $ActivityRecordsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  ActivityRecordsCompanion toCompanion(bool nullToAbsent) {
    return ActivityRecordsCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: Value(categoryId),
      categoryLabel: Value(categoryLabel),
      durationMinutes: Value(durationMinutes),
      caloriesBurned: caloriesBurned == null && nullToAbsent
          ? const Value.absent()
          : Value(caloriesBurned),
      distanceMetres: distanceMetres == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMetres),
      intensity: intensity == null && nullToAbsent
          ? const Value.absent()
          : Value(intensity),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      localDate: Value(localDate),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ActivityRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRecord(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryLabel: serializer.fromJson<String>(json['categoryLabel']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      caloriesBurned: serializer.fromJson<int?>(json['caloriesBurned']),
      distanceMetres: serializer.fromJson<int?>(json['distanceMetres']),
      intensity: serializer.fromJson<String?>(json['intensity']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryLabel': serializer.toJson<String>(categoryLabel),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'caloriesBurned': serializer.toJson<int?>(caloriesBurned),
      'distanceMetres': serializer.toJson<int?>(distanceMetres),
      'intensity': serializer.toJson<String?>(intensity),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'localDate': serializer.toJson<String>(localDate),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ActivityRecord copyWith({
    int? id,
    String? name,
    String? categoryId,
    String? categoryLabel,
    int? durationMinutes,
    Value<int?> caloriesBurned = const Value.absent(),
    Value<int?> distanceMetres = const Value.absent(),
    Value<String?> intensity = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    String? localDate,
    int? utcOffsetMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ActivityRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    categoryLabel: categoryLabel ?? this.categoryLabel,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    caloriesBurned: caloriesBurned.present
        ? caloriesBurned.value
        : this.caloriesBurned,
    distanceMetres: distanceMetres.present
        ? distanceMetres.value
        : this.distanceMetres,
    intensity: intensity.present ? intensity.value : this.intensity,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    localDate: localDate ?? this.localDate,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ActivityRecord copyWithCompanion(ActivityRecordsCompanion data) {
    return ActivityRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryLabel: data.categoryLabel.present
          ? data.categoryLabel.value
          : this.categoryLabel,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      caloriesBurned: data.caloriesBurned.present
          ? data.caloriesBurned.value
          : this.caloriesBurned,
      distanceMetres: data.distanceMetres.present
          ? data.distanceMetres.value
          : this.distanceMetres,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('caloriesBurned: $caloriesBurned, ')
          ..write('distanceMetres: $distanceMetres, ')
          ..write('intensity: $intensity, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryId,
    categoryLabel,
    durationMinutes,
    caloriesBurned,
    distanceMetres,
    intensity,
    note,
    occurredAt,
    localDate,
    utcOffsetMinutes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.categoryLabel == this.categoryLabel &&
          other.durationMinutes == this.durationMinutes &&
          other.caloriesBurned == this.caloriesBurned &&
          other.distanceMetres == this.distanceMetres &&
          other.intensity == this.intensity &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.localDate == this.localDate &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ActivityRecordsCompanion extends UpdateCompanion<ActivityRecord> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<String> categoryLabel;
  final Value<int> durationMinutes;
  final Value<int?> caloriesBurned;
  final Value<int?> distanceMetres;
  final Value<String?> intensity;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<String> localDate;
  final Value<int> utcOffsetMinutes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ActivityRecordsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryLabel = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.caloriesBurned = const Value.absent(),
    this.distanceMetres = const Value.absent(),
    this.intensity = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ActivityRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String categoryId,
    required String categoryLabel,
    required int durationMinutes,
    this.caloriesBurned = const Value.absent(),
    this.distanceMetres = const Value.absent(),
    this.intensity = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime occurredAt,
    required String localDate,
    required int utcOffsetMinutes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       categoryId = Value(categoryId),
       categoryLabel = Value(categoryLabel),
       durationMinutes = Value(durationMinutes),
       occurredAt = Value(occurredAt),
       localDate = Value(localDate),
       utcOffsetMinutes = Value(utcOffsetMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ActivityRecord> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? categoryLabel,
    Expression<int>? durationMinutes,
    Expression<int>? caloriesBurned,
    Expression<int>? distanceMetres,
    Expression<String>? intensity,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<String>? localDate,
    Expression<int>? utcOffsetMinutes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryLabel != null) 'category_label': categoryLabel,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (caloriesBurned != null) 'calories_burned': caloriesBurned,
      if (distanceMetres != null) 'distance_metres': distanceMetres,
      if (intensity != null) 'intensity': intensity,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (localDate != null) 'local_date': localDate,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ActivityRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? categoryId,
    Value<String>? categoryLabel,
    Value<int>? durationMinutes,
    Value<int?>? caloriesBurned,
    Value<int?>? distanceMetres,
    Value<String?>? intensity,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<String>? localDate,
    Value<int>? utcOffsetMinutes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ActivityRecordsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      distanceMetres: distanceMetres ?? this.distanceMetres,
      intensity: intensity ?? this.intensity,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      localDate: localDate ?? this.localDate,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryLabel.present) {
      map['category_label'] = Variable<String>(categoryLabel.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (caloriesBurned.present) {
      map['calories_burned'] = Variable<int>(caloriesBurned.value);
    }
    if (distanceMetres.present) {
      map['distance_metres'] = Variable<int>(distanceMetres.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<String>(intensity.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(
        $ActivityRecordsTable.$converteroccurredAt.toSql(occurredAt.value),
      );
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ActivityRecordsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ActivityRecordsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRecordsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('caloriesBurned: $caloriesBurned, ')
          ..write('distanceMetres: $distanceMetres, ')
          ..write('intensity: $intensity, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('localDate: $localDate, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PersonalProfilesTable extends PersonalProfiles
    with TableInfo<$PersonalProfilesTable, PersonalProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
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
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<String> dateOfBirth = GeneratedColumn<String>(
    'date_of_birth',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMillimetresMeta = const VerificationMeta(
    'heightMillimetres',
  );
  @override
  late final GeneratedColumn<int> heightMillimetres = GeneratedColumn<int>(
    'height_millimetres',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _initialWeightGramsMeta =
      const VerificationMeta('initialWeightGrams');
  @override
  late final GeneratedColumn<int> initialWeightGrams = GeneratedColumn<int>(
    'initial_weight_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _journeyStartDateMeta = const VerificationMeta(
    'journeyStartDate',
  );
  @override
  late final GeneratedColumn<String> journeyStartDate = GeneratedColumn<String>(
    'journey_start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _biologicalSexMeta = const VerificationMeta(
    'biologicalSex',
  );
  @override
  late final GeneratedColumn<String> biologicalSex = GeneratedColumn<String>(
    'biological_sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityLevelMeta = const VerificationMeta(
    'activityLevel',
  );
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredWeightUnitMeta =
      const VerificationMeta('preferredWeightUnit');
  @override
  late final GeneratedColumn<String> preferredWeightUnit =
      GeneratedColumn<String>(
        'preferred_weight_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _preferredHeightUnitMeta =
      const VerificationMeta('preferredHeightUnit');
  @override
  late final GeneratedColumn<String> preferredHeightUnit =
      GeneratedColumn<String>(
        'preferred_height_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _preferredCurrencyMeta = const VerificationMeta(
    'preferredCurrency',
  );
  @override
  late final GeneratedColumn<String> preferredCurrency =
      GeneratedColumn<String>(
        'preferred_currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('SYP'),
      );
  static const VerificationMeta _localPictureReferenceMeta =
      const VerificationMeta('localPictureReference');
  @override
  late final GeneratedColumn<String> localPictureReference =
      GeneratedColumn<String>(
        'local_picture_reference',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    dateOfBirth,
    heightMillimetres,
    initialWeightGrams,
    journeyStartDate,
    biologicalSex,
    activityLevel,
    preferredWeightUnit,
    preferredHeightUnit,
    preferredCurrency,
    localPictureReference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    }
    if (data.containsKey('height_millimetres')) {
      context.handle(
        _heightMillimetresMeta,
        heightMillimetres.isAcceptableOrUnknown(
          data['height_millimetres']!,
          _heightMillimetresMeta,
        ),
      );
    }
    if (data.containsKey('initial_weight_grams')) {
      context.handle(
        _initialWeightGramsMeta,
        initialWeightGrams.isAcceptableOrUnknown(
          data['initial_weight_grams']!,
          _initialWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('journey_start_date')) {
      context.handle(
        _journeyStartDateMeta,
        journeyStartDate.isAcceptableOrUnknown(
          data['journey_start_date']!,
          _journeyStartDateMeta,
        ),
      );
    }
    if (data.containsKey('biological_sex')) {
      context.handle(
        _biologicalSexMeta,
        biologicalSex.isAcceptableOrUnknown(
          data['biological_sex']!,
          _biologicalSexMeta,
        ),
      );
    }
    if (data.containsKey('activity_level')) {
      context.handle(
        _activityLevelMeta,
        activityLevel.isAcceptableOrUnknown(
          data['activity_level']!,
          _activityLevelMeta,
        ),
      );
    }
    if (data.containsKey('preferred_weight_unit')) {
      context.handle(
        _preferredWeightUnitMeta,
        preferredWeightUnit.isAcceptableOrUnknown(
          data['preferred_weight_unit']!,
          _preferredWeightUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preferredWeightUnitMeta);
    }
    if (data.containsKey('preferred_height_unit')) {
      context.handle(
        _preferredHeightUnitMeta,
        preferredHeightUnit.isAcceptableOrUnknown(
          data['preferred_height_unit']!,
          _preferredHeightUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preferredHeightUnitMeta);
    }
    if (data.containsKey('preferred_currency')) {
      context.handle(
        _preferredCurrencyMeta,
        preferredCurrency.isAcceptableOrUnknown(
          data['preferred_currency']!,
          _preferredCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('local_picture_reference')) {
      context.handle(
        _localPictureReferenceMeta,
        localPictureReference.isAcceptableOrUnknown(
          data['local_picture_reference']!,
          _localPictureReferenceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_of_birth'],
      ),
      heightMillimetres: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_millimetres'],
      ),
      initialWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_weight_grams'],
      ),
      journeyStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_start_date'],
      ),
      biologicalSex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}biological_sex'],
      ),
      activityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_level'],
      ),
      preferredWeightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_weight_unit'],
      )!,
      preferredHeightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_height_unit'],
      )!,
      preferredCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_currency'],
      )!,
      localPictureReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_picture_reference'],
      ),
    );
  }

  @override
  $PersonalProfilesTable createAlias(String alias) {
    return $PersonalProfilesTable(attachedDatabase, alias);
  }
}

class PersonalProfileRow extends DataClass
    implements Insertable<PersonalProfileRow> {
  final int id;
  final String name;
  final String? dateOfBirth;
  final int? heightMillimetres;
  final int? initialWeightGrams;
  final String? journeyStartDate;
  final String? biologicalSex;
  final String? activityLevel;
  final String preferredWeightUnit;
  final String preferredHeightUnit;
  final String preferredCurrency;
  final String? localPictureReference;
  const PersonalProfileRow({
    required this.id,
    required this.name,
    this.dateOfBirth,
    this.heightMillimetres,
    this.initialWeightGrams,
    this.journeyStartDate,
    this.biologicalSex,
    this.activityLevel,
    required this.preferredWeightUnit,
    required this.preferredHeightUnit,
    required this.preferredCurrency,
    this.localPictureReference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || dateOfBirth != null) {
      map['date_of_birth'] = Variable<String>(dateOfBirth);
    }
    if (!nullToAbsent || heightMillimetres != null) {
      map['height_millimetres'] = Variable<int>(heightMillimetres);
    }
    if (!nullToAbsent || initialWeightGrams != null) {
      map['initial_weight_grams'] = Variable<int>(initialWeightGrams);
    }
    if (!nullToAbsent || journeyStartDate != null) {
      map['journey_start_date'] = Variable<String>(journeyStartDate);
    }
    if (!nullToAbsent || biologicalSex != null) {
      map['biological_sex'] = Variable<String>(biologicalSex);
    }
    if (!nullToAbsent || activityLevel != null) {
      map['activity_level'] = Variable<String>(activityLevel);
    }
    map['preferred_weight_unit'] = Variable<String>(preferredWeightUnit);
    map['preferred_height_unit'] = Variable<String>(preferredHeightUnit);
    map['preferred_currency'] = Variable<String>(preferredCurrency);
    if (!nullToAbsent || localPictureReference != null) {
      map['local_picture_reference'] = Variable<String>(localPictureReference);
    }
    return map;
  }

  PersonalProfilesCompanion toCompanion(bool nullToAbsent) {
    return PersonalProfilesCompanion(
      id: Value(id),
      name: Value(name),
      dateOfBirth: dateOfBirth == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOfBirth),
      heightMillimetres: heightMillimetres == null && nullToAbsent
          ? const Value.absent()
          : Value(heightMillimetres),
      initialWeightGrams: initialWeightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(initialWeightGrams),
      journeyStartDate: journeyStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(journeyStartDate),
      biologicalSex: biologicalSex == null && nullToAbsent
          ? const Value.absent()
          : Value(biologicalSex),
      activityLevel: activityLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(activityLevel),
      preferredWeightUnit: Value(preferredWeightUnit),
      preferredHeightUnit: Value(preferredHeightUnit),
      preferredCurrency: Value(preferredCurrency),
      localPictureReference: localPictureReference == null && nullToAbsent
          ? const Value.absent()
          : Value(localPictureReference),
    );
  }

  factory PersonalProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalProfileRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dateOfBirth: serializer.fromJson<String?>(json['dateOfBirth']),
      heightMillimetres: serializer.fromJson<int?>(json['heightMillimetres']),
      initialWeightGrams: serializer.fromJson<int?>(json['initialWeightGrams']),
      journeyStartDate: serializer.fromJson<String?>(json['journeyStartDate']),
      biologicalSex: serializer.fromJson<String?>(json['biologicalSex']),
      activityLevel: serializer.fromJson<String?>(json['activityLevel']),
      preferredWeightUnit: serializer.fromJson<String>(
        json['preferredWeightUnit'],
      ),
      preferredHeightUnit: serializer.fromJson<String>(
        json['preferredHeightUnit'],
      ),
      preferredCurrency: serializer.fromJson<String>(json['preferredCurrency']),
      localPictureReference: serializer.fromJson<String?>(
        json['localPictureReference'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'dateOfBirth': serializer.toJson<String?>(dateOfBirth),
      'heightMillimetres': serializer.toJson<int?>(heightMillimetres),
      'initialWeightGrams': serializer.toJson<int?>(initialWeightGrams),
      'journeyStartDate': serializer.toJson<String?>(journeyStartDate),
      'biologicalSex': serializer.toJson<String?>(biologicalSex),
      'activityLevel': serializer.toJson<String?>(activityLevel),
      'preferredWeightUnit': serializer.toJson<String>(preferredWeightUnit),
      'preferredHeightUnit': serializer.toJson<String>(preferredHeightUnit),
      'preferredCurrency': serializer.toJson<String>(preferredCurrency),
      'localPictureReference': serializer.toJson<String?>(
        localPictureReference,
      ),
    };
  }

  PersonalProfileRow copyWith({
    int? id,
    String? name,
    Value<String?> dateOfBirth = const Value.absent(),
    Value<int?> heightMillimetres = const Value.absent(),
    Value<int?> initialWeightGrams = const Value.absent(),
    Value<String?> journeyStartDate = const Value.absent(),
    Value<String?> biologicalSex = const Value.absent(),
    Value<String?> activityLevel = const Value.absent(),
    String? preferredWeightUnit,
    String? preferredHeightUnit,
    String? preferredCurrency,
    Value<String?> localPictureReference = const Value.absent(),
  }) => PersonalProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    dateOfBirth: dateOfBirth.present ? dateOfBirth.value : this.dateOfBirth,
    heightMillimetres: heightMillimetres.present
        ? heightMillimetres.value
        : this.heightMillimetres,
    initialWeightGrams: initialWeightGrams.present
        ? initialWeightGrams.value
        : this.initialWeightGrams,
    journeyStartDate: journeyStartDate.present
        ? journeyStartDate.value
        : this.journeyStartDate,
    biologicalSex: biologicalSex.present
        ? biologicalSex.value
        : this.biologicalSex,
    activityLevel: activityLevel.present
        ? activityLevel.value
        : this.activityLevel,
    preferredWeightUnit: preferredWeightUnit ?? this.preferredWeightUnit,
    preferredHeightUnit: preferredHeightUnit ?? this.preferredHeightUnit,
    preferredCurrency: preferredCurrency ?? this.preferredCurrency,
    localPictureReference: localPictureReference.present
        ? localPictureReference.value
        : this.localPictureReference,
  );
  PersonalProfileRow copyWithCompanion(PersonalProfilesCompanion data) {
    return PersonalProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      heightMillimetres: data.heightMillimetres.present
          ? data.heightMillimetres.value
          : this.heightMillimetres,
      initialWeightGrams: data.initialWeightGrams.present
          ? data.initialWeightGrams.value
          : this.initialWeightGrams,
      journeyStartDate: data.journeyStartDate.present
          ? data.journeyStartDate.value
          : this.journeyStartDate,
      biologicalSex: data.biologicalSex.present
          ? data.biologicalSex.value
          : this.biologicalSex,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      preferredWeightUnit: data.preferredWeightUnit.present
          ? data.preferredWeightUnit.value
          : this.preferredWeightUnit,
      preferredHeightUnit: data.preferredHeightUnit.present
          ? data.preferredHeightUnit.value
          : this.preferredHeightUnit,
      preferredCurrency: data.preferredCurrency.present
          ? data.preferredCurrency.value
          : this.preferredCurrency,
      localPictureReference: data.localPictureReference.present
          ? data.localPictureReference.value
          : this.localPictureReference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('heightMillimetres: $heightMillimetres, ')
          ..write('initialWeightGrams: $initialWeightGrams, ')
          ..write('journeyStartDate: $journeyStartDate, ')
          ..write('biologicalSex: $biologicalSex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('preferredWeightUnit: $preferredWeightUnit, ')
          ..write('preferredHeightUnit: $preferredHeightUnit, ')
          ..write('preferredCurrency: $preferredCurrency, ')
          ..write('localPictureReference: $localPictureReference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dateOfBirth,
    heightMillimetres,
    initialWeightGrams,
    journeyStartDate,
    biologicalSex,
    activityLevel,
    preferredWeightUnit,
    preferredHeightUnit,
    preferredCurrency,
    localPictureReference,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.dateOfBirth == this.dateOfBirth &&
          other.heightMillimetres == this.heightMillimetres &&
          other.initialWeightGrams == this.initialWeightGrams &&
          other.journeyStartDate == this.journeyStartDate &&
          other.biologicalSex == this.biologicalSex &&
          other.activityLevel == this.activityLevel &&
          other.preferredWeightUnit == this.preferredWeightUnit &&
          other.preferredHeightUnit == this.preferredHeightUnit &&
          other.preferredCurrency == this.preferredCurrency &&
          other.localPictureReference == this.localPictureReference);
}

class PersonalProfilesCompanion extends UpdateCompanion<PersonalProfileRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> dateOfBirth;
  final Value<int?> heightMillimetres;
  final Value<int?> initialWeightGrams;
  final Value<String?> journeyStartDate;
  final Value<String?> biologicalSex;
  final Value<String?> activityLevel;
  final Value<String> preferredWeightUnit;
  final Value<String> preferredHeightUnit;
  final Value<String> preferredCurrency;
  final Value<String?> localPictureReference;
  const PersonalProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.heightMillimetres = const Value.absent(),
    this.initialWeightGrams = const Value.absent(),
    this.journeyStartDate = const Value.absent(),
    this.biologicalSex = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.preferredWeightUnit = const Value.absent(),
    this.preferredHeightUnit = const Value.absent(),
    this.preferredCurrency = const Value.absent(),
    this.localPictureReference = const Value.absent(),
  });
  PersonalProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.dateOfBirth = const Value.absent(),
    this.heightMillimetres = const Value.absent(),
    this.initialWeightGrams = const Value.absent(),
    this.journeyStartDate = const Value.absent(),
    this.biologicalSex = const Value.absent(),
    this.activityLevel = const Value.absent(),
    required String preferredWeightUnit,
    required String preferredHeightUnit,
    this.preferredCurrency = const Value.absent(),
    this.localPictureReference = const Value.absent(),
  }) : name = Value(name),
       preferredWeightUnit = Value(preferredWeightUnit),
       preferredHeightUnit = Value(preferredHeightUnit);
  static Insertable<PersonalProfileRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? dateOfBirth,
    Expression<int>? heightMillimetres,
    Expression<int>? initialWeightGrams,
    Expression<String>? journeyStartDate,
    Expression<String>? biologicalSex,
    Expression<String>? activityLevel,
    Expression<String>? preferredWeightUnit,
    Expression<String>? preferredHeightUnit,
    Expression<String>? preferredCurrency,
    Expression<String>? localPictureReference,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (heightMillimetres != null) 'height_millimetres': heightMillimetres,
      if (initialWeightGrams != null)
        'initial_weight_grams': initialWeightGrams,
      if (journeyStartDate != null) 'journey_start_date': journeyStartDate,
      if (biologicalSex != null) 'biological_sex': biologicalSex,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (preferredWeightUnit != null)
        'preferred_weight_unit': preferredWeightUnit,
      if (preferredHeightUnit != null)
        'preferred_height_unit': preferredHeightUnit,
      if (preferredCurrency != null) 'preferred_currency': preferredCurrency,
      if (localPictureReference != null)
        'local_picture_reference': localPictureReference,
    });
  }

  PersonalProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? dateOfBirth,
    Value<int?>? heightMillimetres,
    Value<int?>? initialWeightGrams,
    Value<String?>? journeyStartDate,
    Value<String?>? biologicalSex,
    Value<String?>? activityLevel,
    Value<String>? preferredWeightUnit,
    Value<String>? preferredHeightUnit,
    Value<String>? preferredCurrency,
    Value<String?>? localPictureReference,
  }) {
    return PersonalProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      heightMillimetres: heightMillimetres ?? this.heightMillimetres,
      initialWeightGrams: initialWeightGrams ?? this.initialWeightGrams,
      journeyStartDate: journeyStartDate ?? this.journeyStartDate,
      biologicalSex: biologicalSex ?? this.biologicalSex,
      activityLevel: activityLevel ?? this.activityLevel,
      preferredWeightUnit: preferredWeightUnit ?? this.preferredWeightUnit,
      preferredHeightUnit: preferredHeightUnit ?? this.preferredHeightUnit,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      localPictureReference:
          localPictureReference ?? this.localPictureReference,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<String>(dateOfBirth.value);
    }
    if (heightMillimetres.present) {
      map['height_millimetres'] = Variable<int>(heightMillimetres.value);
    }
    if (initialWeightGrams.present) {
      map['initial_weight_grams'] = Variable<int>(initialWeightGrams.value);
    }
    if (journeyStartDate.present) {
      map['journey_start_date'] = Variable<String>(journeyStartDate.value);
    }
    if (biologicalSex.present) {
      map['biological_sex'] = Variable<String>(biologicalSex.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (preferredWeightUnit.present) {
      map['preferred_weight_unit'] = Variable<String>(
        preferredWeightUnit.value,
      );
    }
    if (preferredHeightUnit.present) {
      map['preferred_height_unit'] = Variable<String>(
        preferredHeightUnit.value,
      );
    }
    if (preferredCurrency.present) {
      map['preferred_currency'] = Variable<String>(preferredCurrency.value);
    }
    if (localPictureReference.present) {
      map['local_picture_reference'] = Variable<String>(
        localPictureReference.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('heightMillimetres: $heightMillimetres, ')
          ..write('initialWeightGrams: $initialWeightGrams, ')
          ..write('journeyStartDate: $journeyStartDate, ')
          ..write('biologicalSex: $biologicalSex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('preferredWeightUnit: $preferredWeightUnit, ')
          ..write('preferredHeightUnit: $preferredHeightUnit, ')
          ..write('preferredCurrency: $preferredCurrency, ')
          ..write('localPictureReference: $localPictureReference')
          ..write(')'))
        .toString();
  }
}

class $GoalRevisionsTable extends GoalRevisions
    with TableInfo<$GoalRevisionsTable, GoalRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRevisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalTypeMeta = const VerificationMeta(
    'goalType',
  );
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
    'goal_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (goal_type IN (\'lose\', \'maintain\', \'gain\'))',
  );
  static const VerificationMeta _targetWeightGramsMeta = const VerificationMeta(
    'targetWeightGrams',
  );
  @override
  late final GeneratedColumn<int> targetWeightGrams = GeneratedColumn<int>(
    'target_weight_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (target_weight_grams IS NULL OR (typeof(target_weight_grams) = \'integer\' AND target_weight_grams > 0))',
  );
  static const VerificationMeta _baselineWeightGramsMeta =
      const VerificationMeta('baselineWeightGrams');
  @override
  late final GeneratedColumn<int> baselineWeightGrams = GeneratedColumn<int>(
    'baseline_weight_grams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (baseline_weight_grams IS NULL OR (typeof(baseline_weight_grams) = \'integer\' AND baseline_weight_grams > 0))',
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (target_date IS NULL OR (target_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(target_date, \'+0 days\') IS target_date))',
  );
  static const VerificationMeta _dailyCalorieTargetMeta =
      const VerificationMeta('dailyCalorieTarget');
  @override
  late final GeneratedColumn<int> dailyCalorieTarget = GeneratedColumn<int>(
    'daily_calorie_target',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (daily_calorie_target IS NULL OR (typeof(daily_calorie_target) = \'integer\' AND daily_calorie_target > 0))',
  );
  static const VerificationMeta _effectiveDateMeta = const VerificationMeta(
    'effectiveDate',
  );
  @override
  late final GeneratedColumn<String> effectiveDate = GeneratedColumn<String>(
    'effective_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (effective_date GLOB \'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\' AND date(effective_date, \'+0 days\') IS effective_date)',
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($GoalRevisionsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalType,
    targetWeightGrams,
    baselineWeightGrams,
    targetDate,
    dailyCalorieTarget,
    effectiveDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_type')) {
      context.handle(
        _goalTypeMeta,
        goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta),
      );
    }
    if (data.containsKey('target_weight_grams')) {
      context.handle(
        _targetWeightGramsMeta,
        targetWeightGrams.isAcceptableOrUnknown(
          data['target_weight_grams']!,
          _targetWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('baseline_weight_grams')) {
      context.handle(
        _baselineWeightGramsMeta,
        baselineWeightGrams.isAcceptableOrUnknown(
          data['baseline_weight_grams']!,
          _baselineWeightGramsMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('daily_calorie_target')) {
      context.handle(
        _dailyCalorieTargetMeta,
        dailyCalorieTarget.isAcceptableOrUnknown(
          data['daily_calorie_target']!,
          _dailyCalorieTargetMeta,
        ),
      );
    }
    if (data.containsKey('effective_date')) {
      context.handle(
        _effectiveDateMeta,
        effectiveDate.isAcceptableOrUnknown(
          data['effective_date']!,
          _effectiveDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_type'],
      ),
      targetWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_weight_grams'],
      ),
      baselineWeightGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}baseline_weight_grams'],
      ),
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      dailyCalorieTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_calorie_target'],
      ),
      effectiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_date'],
      )!,
      createdAt: $GoalRevisionsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $GoalRevisionsTable createAlias(String alias) {
    return $GoalRevisionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcTimestampConverter();
}

class GoalRevisionRow extends DataClass implements Insertable<GoalRevisionRow> {
  final int id;
  final String? goalType;
  final int? targetWeightGrams;
  final int? baselineWeightGrams;
  final String? targetDate;
  final int? dailyCalorieTarget;
  final String effectiveDate;
  final DateTime createdAt;
  const GoalRevisionRow({
    required this.id,
    this.goalType,
    this.targetWeightGrams,
    this.baselineWeightGrams,
    this.targetDate,
    this.dailyCalorieTarget,
    required this.effectiveDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || goalType != null) {
      map['goal_type'] = Variable<String>(goalType);
    }
    if (!nullToAbsent || targetWeightGrams != null) {
      map['target_weight_grams'] = Variable<int>(targetWeightGrams);
    }
    if (!nullToAbsent || baselineWeightGrams != null) {
      map['baseline_weight_grams'] = Variable<int>(baselineWeightGrams);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || dailyCalorieTarget != null) {
      map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget);
    }
    map['effective_date'] = Variable<String>(effectiveDate);
    {
      map['created_at'] = Variable<int>(
        $GoalRevisionsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  GoalRevisionsCompanion toCompanion(bool nullToAbsent) {
    return GoalRevisionsCompanion(
      id: Value(id),
      goalType: goalType == null && nullToAbsent
          ? const Value.absent()
          : Value(goalType),
      targetWeightGrams: targetWeightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightGrams),
      baselineWeightGrams: baselineWeightGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineWeightGrams),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      dailyCalorieTarget: dailyCalorieTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyCalorieTarget),
      effectiveDate: Value(effectiveDate),
      createdAt: Value(createdAt),
    );
  }

  factory GoalRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRevisionRow(
      id: serializer.fromJson<int>(json['id']),
      goalType: serializer.fromJson<String?>(json['goalType']),
      targetWeightGrams: serializer.fromJson<int?>(json['targetWeightGrams']),
      baselineWeightGrams: serializer.fromJson<int?>(
        json['baselineWeightGrams'],
      ),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      dailyCalorieTarget: serializer.fromJson<int?>(json['dailyCalorieTarget']),
      effectiveDate: serializer.fromJson<String>(json['effectiveDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalType': serializer.toJson<String?>(goalType),
      'targetWeightGrams': serializer.toJson<int?>(targetWeightGrams),
      'baselineWeightGrams': serializer.toJson<int?>(baselineWeightGrams),
      'targetDate': serializer.toJson<String?>(targetDate),
      'dailyCalorieTarget': serializer.toJson<int?>(dailyCalorieTarget),
      'effectiveDate': serializer.toJson<String>(effectiveDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GoalRevisionRow copyWith({
    int? id,
    Value<String?> goalType = const Value.absent(),
    Value<int?> targetWeightGrams = const Value.absent(),
    Value<int?> baselineWeightGrams = const Value.absent(),
    Value<String?> targetDate = const Value.absent(),
    Value<int?> dailyCalorieTarget = const Value.absent(),
    String? effectiveDate,
    DateTime? createdAt,
  }) => GoalRevisionRow(
    id: id ?? this.id,
    goalType: goalType.present ? goalType.value : this.goalType,
    targetWeightGrams: targetWeightGrams.present
        ? targetWeightGrams.value
        : this.targetWeightGrams,
    baselineWeightGrams: baselineWeightGrams.present
        ? baselineWeightGrams.value
        : this.baselineWeightGrams,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    dailyCalorieTarget: dailyCalorieTarget.present
        ? dailyCalorieTarget.value
        : this.dailyCalorieTarget,
    effectiveDate: effectiveDate ?? this.effectiveDate,
    createdAt: createdAt ?? this.createdAt,
  );
  GoalRevisionRow copyWithCompanion(GoalRevisionsCompanion data) {
    return GoalRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      targetWeightGrams: data.targetWeightGrams.present
          ? data.targetWeightGrams.value
          : this.targetWeightGrams,
      baselineWeightGrams: data.baselineWeightGrams.present
          ? data.baselineWeightGrams.value
          : this.baselineWeightGrams,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      dailyCalorieTarget: data.dailyCalorieTarget.present
          ? data.dailyCalorieTarget.value
          : this.dailyCalorieTarget,
      effectiveDate: data.effectiveDate.present
          ? data.effectiveDate.value
          : this.effectiveDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRevisionRow(')
          ..write('id: $id, ')
          ..write('goalType: $goalType, ')
          ..write('targetWeightGrams: $targetWeightGrams, ')
          ..write('baselineWeightGrams: $baselineWeightGrams, ')
          ..write('targetDate: $targetDate, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goalType,
    targetWeightGrams,
    baselineWeightGrams,
    targetDate,
    dailyCalorieTarget,
    effectiveDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRevisionRow &&
          other.id == this.id &&
          other.goalType == this.goalType &&
          other.targetWeightGrams == this.targetWeightGrams &&
          other.baselineWeightGrams == this.baselineWeightGrams &&
          other.targetDate == this.targetDate &&
          other.dailyCalorieTarget == this.dailyCalorieTarget &&
          other.effectiveDate == this.effectiveDate &&
          other.createdAt == this.createdAt);
}

class GoalRevisionsCompanion extends UpdateCompanion<GoalRevisionRow> {
  final Value<int> id;
  final Value<String?> goalType;
  final Value<int?> targetWeightGrams;
  final Value<int?> baselineWeightGrams;
  final Value<String?> targetDate;
  final Value<int?> dailyCalorieTarget;
  final Value<String> effectiveDate;
  final Value<DateTime> createdAt;
  const GoalRevisionsCompanion({
    this.id = const Value.absent(),
    this.goalType = const Value.absent(),
    this.targetWeightGrams = const Value.absent(),
    this.baselineWeightGrams = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GoalRevisionsCompanion.insert({
    this.id = const Value.absent(),
    this.goalType = const Value.absent(),
    this.targetWeightGrams = const Value.absent(),
    this.baselineWeightGrams = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    required String effectiveDate,
    required DateTime createdAt,
  }) : effectiveDate = Value(effectiveDate),
       createdAt = Value(createdAt);
  static Insertable<GoalRevisionRow> custom({
    Expression<int>? id,
    Expression<String>? goalType,
    Expression<int>? targetWeightGrams,
    Expression<int>? baselineWeightGrams,
    Expression<String>? targetDate,
    Expression<int>? dailyCalorieTarget,
    Expression<String>? effectiveDate,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalType != null) 'goal_type': goalType,
      if (targetWeightGrams != null) 'target_weight_grams': targetWeightGrams,
      if (baselineWeightGrams != null)
        'baseline_weight_grams': baselineWeightGrams,
      if (targetDate != null) 'target_date': targetDate,
      if (dailyCalorieTarget != null)
        'daily_calorie_target': dailyCalorieTarget,
      if (effectiveDate != null) 'effective_date': effectiveDate,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GoalRevisionsCompanion copyWith({
    Value<int>? id,
    Value<String?>? goalType,
    Value<int?>? targetWeightGrams,
    Value<int?>? baselineWeightGrams,
    Value<String?>? targetDate,
    Value<int?>? dailyCalorieTarget,
    Value<String>? effectiveDate,
    Value<DateTime>? createdAt,
  }) {
    return GoalRevisionsCompanion(
      id: id ?? this.id,
      goalType: goalType ?? this.goalType,
      targetWeightGrams: targetWeightGrams ?? this.targetWeightGrams,
      baselineWeightGrams: baselineWeightGrams ?? this.baselineWeightGrams,
      targetDate: targetDate ?? this.targetDate,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (targetWeightGrams.present) {
      map['target_weight_grams'] = Variable<int>(targetWeightGrams.value);
    }
    if (baselineWeightGrams.present) {
      map['baseline_weight_grams'] = Variable<int>(baselineWeightGrams.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (dailyCalorieTarget.present) {
      map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget.value);
    }
    if (effectiveDate.present) {
      map['effective_date'] = Variable<String>(effectiveDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $GoalRevisionsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('goalType: $goalType, ')
          ..write('targetWeightGrams: $targetWeightGrams, ')
          ..write('baselineWeightGrams: $baselineWeightGrams, ')
          ..write('targetDate: $targetDate, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MealTemplatesTable extends MealTemplates
    with TableInfo<$MealTemplatesTable, MealTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _categoryLabelMeta = const VerificationMeta(
    'categoryLabel',
  );
  @override
  late final GeneratedColumn<String> categoryLabel = GeneratedColumn<String>(
    'category_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<int> calories = GeneratedColumn<int>(
    'calories',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMilligramsMeta = const VerificationMeta(
    'proteinMilligrams',
  );
  @override
  late final GeneratedColumn<int> proteinMilligrams = GeneratedColumn<int>(
    'protein_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbohydrateMilligramsMeta =
      const VerificationMeta('carbohydrateMilligrams');
  @override
  late final GeneratedColumn<int> carbohydrateMilligrams = GeneratedColumn<int>(
    'carbohydrate_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMilligramsMeta = const VerificationMeta(
    'fatMilligrams',
  );
  @override
  late final GeneratedColumn<int> fatMilligrams = GeneratedColumn<int>(
    'fat_milligrams',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMillisMeta = const VerificationMeta(
    'quantityMillis',
  );
  @override
  late final GeneratedColumn<int> quantityMillis = GeneratedColumn<int>(
    'quantity_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMillisMeta = const VerificationMeta(
    'priceMillis',
  );
  @override
  late final GeneratedColumn<int> priceMillis = GeneratedColumn<int>(
    'price_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealTemplatesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealTemplatesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    categoryLabel,
    calories,
    proteinMilligrams,
    carbohydrateMilligrams,
    fatMilligrams,
    quantityMillis,
    quantityUnit,
    priceMillis,
    currency,
    note,
    favorite,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('category_label')) {
      context.handle(
        _categoryLabelMeta,
        categoryLabel.isAcceptableOrUnknown(
          data['category_label']!,
          _categoryLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryLabelMeta);
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein_milligrams')) {
      context.handle(
        _proteinMilligramsMeta,
        proteinMilligrams.isAcceptableOrUnknown(
          data['protein_milligrams']!,
          _proteinMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('carbohydrate_milligrams')) {
      context.handle(
        _carbohydrateMilligramsMeta,
        carbohydrateMilligrams.isAcceptableOrUnknown(
          data['carbohydrate_milligrams']!,
          _carbohydrateMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('fat_milligrams')) {
      context.handle(
        _fatMilligramsMeta,
        fatMilligrams.isAcceptableOrUnknown(
          data['fat_milligrams']!,
          _fatMilligramsMeta,
        ),
      );
    }
    if (data.containsKey('quantity_millis')) {
      context.handle(
        _quantityMillisMeta,
        quantityMillis.isAcceptableOrUnknown(
          data['quantity_millis']!,
          _quantityMillisMeta,
        ),
      );
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    }
    if (data.containsKey('price_millis')) {
      context.handle(
        _priceMillisMeta,
        priceMillis.isAcceptableOrUnknown(
          data['price_millis']!,
          _priceMillisMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      categoryLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_label'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calories'],
      ),
      proteinMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_milligrams'],
      ),
      carbohydrateMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbohydrate_milligrams'],
      ),
      fatMilligrams: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_milligrams'],
      ),
      quantityMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_millis'],
      ),
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      ),
      priceMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_millis'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      createdAt: $MealTemplatesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MealTemplatesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $MealTemplatesTable createAlias(String alias) {
    return $MealTemplatesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcTimestampConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcTimestampConverter();
}

class MealTemplateRow extends DataClass implements Insertable<MealTemplateRow> {
  final int id;
  final String name;
  final String categoryId;
  final String categoryLabel;
  final int? calories;
  final int? proteinMilligrams;
  final int? carbohydrateMilligrams;
  final int? fatMilligrams;
  final int? quantityMillis;
  final String? quantityUnit;
  final int? priceMillis;
  final String? currency;
  final String? note;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MealTemplateRow({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryLabel,
    this.calories,
    this.proteinMilligrams,
    this.carbohydrateMilligrams,
    this.fatMilligrams,
    this.quantityMillis,
    this.quantityUnit,
    this.priceMillis,
    this.currency,
    this.note,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    map['category_label'] = Variable<String>(categoryLabel);
    if (!nullToAbsent || calories != null) {
      map['calories'] = Variable<int>(calories);
    }
    if (!nullToAbsent || proteinMilligrams != null) {
      map['protein_milligrams'] = Variable<int>(proteinMilligrams);
    }
    if (!nullToAbsent || carbohydrateMilligrams != null) {
      map['carbohydrate_milligrams'] = Variable<int>(carbohydrateMilligrams);
    }
    if (!nullToAbsent || fatMilligrams != null) {
      map['fat_milligrams'] = Variable<int>(fatMilligrams);
    }
    if (!nullToAbsent || quantityMillis != null) {
      map['quantity_millis'] = Variable<int>(quantityMillis);
    }
    if (!nullToAbsent || quantityUnit != null) {
      map['quantity_unit'] = Variable<String>(quantityUnit);
    }
    if (!nullToAbsent || priceMillis != null) {
      map['price_millis'] = Variable<int>(priceMillis);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['favorite'] = Variable<bool>(favorite);
    {
      map['created_at'] = Variable<int>(
        $MealTemplatesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MealTemplatesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  MealTemplatesCompanion toCompanion(bool nullToAbsent) {
    return MealTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: Value(categoryId),
      categoryLabel: Value(categoryLabel),
      calories: calories == null && nullToAbsent
          ? const Value.absent()
          : Value(calories),
      proteinMilligrams: proteinMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinMilligrams),
      carbohydrateMilligrams: carbohydrateMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(carbohydrateMilligrams),
      fatMilligrams: fatMilligrams == null && nullToAbsent
          ? const Value.absent()
          : Value(fatMilligrams),
      quantityMillis: quantityMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityMillis),
      quantityUnit: quantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityUnit),
      priceMillis: priceMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(priceMillis),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      favorite: Value(favorite),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MealTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealTemplateRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      categoryLabel: serializer.fromJson<String>(json['categoryLabel']),
      calories: serializer.fromJson<int?>(json['calories']),
      proteinMilligrams: serializer.fromJson<int?>(json['proteinMilligrams']),
      carbohydrateMilligrams: serializer.fromJson<int?>(
        json['carbohydrateMilligrams'],
      ),
      fatMilligrams: serializer.fromJson<int?>(json['fatMilligrams']),
      quantityMillis: serializer.fromJson<int?>(json['quantityMillis']),
      quantityUnit: serializer.fromJson<String?>(json['quantityUnit']),
      priceMillis: serializer.fromJson<int?>(json['priceMillis']),
      currency: serializer.fromJson<String?>(json['currency']),
      note: serializer.fromJson<String?>(json['note']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'categoryLabel': serializer.toJson<String>(categoryLabel),
      'calories': serializer.toJson<int?>(calories),
      'proteinMilligrams': serializer.toJson<int?>(proteinMilligrams),
      'carbohydrateMilligrams': serializer.toJson<int?>(carbohydrateMilligrams),
      'fatMilligrams': serializer.toJson<int?>(fatMilligrams),
      'quantityMillis': serializer.toJson<int?>(quantityMillis),
      'quantityUnit': serializer.toJson<String?>(quantityUnit),
      'priceMillis': serializer.toJson<int?>(priceMillis),
      'currency': serializer.toJson<String?>(currency),
      'note': serializer.toJson<String?>(note),
      'favorite': serializer.toJson<bool>(favorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MealTemplateRow copyWith({
    int? id,
    String? name,
    String? categoryId,
    String? categoryLabel,
    Value<int?> calories = const Value.absent(),
    Value<int?> proteinMilligrams = const Value.absent(),
    Value<int?> carbohydrateMilligrams = const Value.absent(),
    Value<int?> fatMilligrams = const Value.absent(),
    Value<int?> quantityMillis = const Value.absent(),
    Value<String?> quantityUnit = const Value.absent(),
    Value<int?> priceMillis = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MealTemplateRow(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    categoryLabel: categoryLabel ?? this.categoryLabel,
    calories: calories.present ? calories.value : this.calories,
    proteinMilligrams: proteinMilligrams.present
        ? proteinMilligrams.value
        : this.proteinMilligrams,
    carbohydrateMilligrams: carbohydrateMilligrams.present
        ? carbohydrateMilligrams.value
        : this.carbohydrateMilligrams,
    fatMilligrams: fatMilligrams.present
        ? fatMilligrams.value
        : this.fatMilligrams,
    quantityMillis: quantityMillis.present
        ? quantityMillis.value
        : this.quantityMillis,
    quantityUnit: quantityUnit.present ? quantityUnit.value : this.quantityUnit,
    priceMillis: priceMillis.present ? priceMillis.value : this.priceMillis,
    currency: currency.present ? currency.value : this.currency,
    note: note.present ? note.value : this.note,
    favorite: favorite ?? this.favorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MealTemplateRow copyWithCompanion(MealTemplatesCompanion data) {
    return MealTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryLabel: data.categoryLabel.present
          ? data.categoryLabel.value
          : this.categoryLabel,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinMilligrams: data.proteinMilligrams.present
          ? data.proteinMilligrams.value
          : this.proteinMilligrams,
      carbohydrateMilligrams: data.carbohydrateMilligrams.present
          ? data.carbohydrateMilligrams.value
          : this.carbohydrateMilligrams,
      fatMilligrams: data.fatMilligrams.present
          ? data.fatMilligrams.value
          : this.fatMilligrams,
      quantityMillis: data.quantityMillis.present
          ? data.quantityMillis.value
          : this.quantityMillis,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      priceMillis: data.priceMillis.present
          ? data.priceMillis.value
          : this.priceMillis,
      currency: data.currency.present ? data.currency.value : this.currency,
      note: data.note.present ? data.note.value : this.note,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinMilligrams: $proteinMilligrams, ')
          ..write('carbohydrateMilligrams: $carbohydrateMilligrams, ')
          ..write('fatMilligrams: $fatMilligrams, ')
          ..write('quantityMillis: $quantityMillis, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('priceMillis: $priceMillis, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    categoryId,
    categoryLabel,
    calories,
    proteinMilligrams,
    carbohydrateMilligrams,
    fatMilligrams,
    quantityMillis,
    quantityUnit,
    priceMillis,
    currency,
    note,
    favorite,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealTemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.categoryLabel == this.categoryLabel &&
          other.calories == this.calories &&
          other.proteinMilligrams == this.proteinMilligrams &&
          other.carbohydrateMilligrams == this.carbohydrateMilligrams &&
          other.fatMilligrams == this.fatMilligrams &&
          other.quantityMillis == this.quantityMillis &&
          other.quantityUnit == this.quantityUnit &&
          other.priceMillis == this.priceMillis &&
          other.currency == this.currency &&
          other.note == this.note &&
          other.favorite == this.favorite &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MealTemplatesCompanion extends UpdateCompanion<MealTemplateRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<String> categoryLabel;
  final Value<int?> calories;
  final Value<int?> proteinMilligrams;
  final Value<int?> carbohydrateMilligrams;
  final Value<int?> fatMilligrams;
  final Value<int?> quantityMillis;
  final Value<String?> quantityUnit;
  final Value<int?> priceMillis;
  final Value<String?> currency;
  final Value<String?> note;
  final Value<bool> favorite;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MealTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryLabel = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinMilligrams = const Value.absent(),
    this.carbohydrateMilligrams = const Value.absent(),
    this.fatMilligrams = const Value.absent(),
    this.quantityMillis = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.priceMillis = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.favorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MealTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String categoryId,
    required String categoryLabel,
    this.calories = const Value.absent(),
    this.proteinMilligrams = const Value.absent(),
    this.carbohydrateMilligrams = const Value.absent(),
    this.fatMilligrams = const Value.absent(),
    this.quantityMillis = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.priceMillis = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.favorite = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : name = Value(name),
       categoryId = Value(categoryId),
       categoryLabel = Value(categoryLabel),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MealTemplateRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? categoryLabel,
    Expression<int>? calories,
    Expression<int>? proteinMilligrams,
    Expression<int>? carbohydrateMilligrams,
    Expression<int>? fatMilligrams,
    Expression<int>? quantityMillis,
    Expression<String>? quantityUnit,
    Expression<int>? priceMillis,
    Expression<String>? currency,
    Expression<String>? note,
    Expression<bool>? favorite,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryLabel != null) 'category_label': categoryLabel,
      if (calories != null) 'calories': calories,
      if (proteinMilligrams != null) 'protein_milligrams': proteinMilligrams,
      if (carbohydrateMilligrams != null)
        'carbohydrate_milligrams': carbohydrateMilligrams,
      if (fatMilligrams != null) 'fat_milligrams': fatMilligrams,
      if (quantityMillis != null) 'quantity_millis': quantityMillis,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (priceMillis != null) 'price_millis': priceMillis,
      if (currency != null) 'currency': currency,
      if (note != null) 'note': note,
      if (favorite != null) 'favorite': favorite,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MealTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? categoryId,
    Value<String>? categoryLabel,
    Value<int?>? calories,
    Value<int?>? proteinMilligrams,
    Value<int?>? carbohydrateMilligrams,
    Value<int?>? fatMilligrams,
    Value<int?>? quantityMillis,
    Value<String?>? quantityUnit,
    Value<int?>? priceMillis,
    Value<String?>? currency,
    Value<String?>? note,
    Value<bool>? favorite,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return MealTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      calories: calories ?? this.calories,
      proteinMilligrams: proteinMilligrams ?? this.proteinMilligrams,
      carbohydrateMilligrams:
          carbohydrateMilligrams ?? this.carbohydrateMilligrams,
      fatMilligrams: fatMilligrams ?? this.fatMilligrams,
      quantityMillis: quantityMillis ?? this.quantityMillis,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      priceMillis: priceMillis ?? this.priceMillis,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryLabel.present) {
      map['category_label'] = Variable<String>(categoryLabel.value);
    }
    if (calories.present) {
      map['calories'] = Variable<int>(calories.value);
    }
    if (proteinMilligrams.present) {
      map['protein_milligrams'] = Variable<int>(proteinMilligrams.value);
    }
    if (carbohydrateMilligrams.present) {
      map['carbohydrate_milligrams'] = Variable<int>(
        carbohydrateMilligrams.value,
      );
    }
    if (fatMilligrams.present) {
      map['fat_milligrams'] = Variable<int>(fatMilligrams.value);
    }
    if (quantityMillis.present) {
      map['quantity_millis'] = Variable<int>(quantityMillis.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (priceMillis.present) {
      map['price_millis'] = Variable<int>(priceMillis.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MealTemplatesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MealTemplatesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryLabel: $categoryLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinMilligrams: $proteinMilligrams, ')
          ..write('carbohydrateMilligrams: $carbohydrateMilligrams, ')
          ..write('fatMilligrams: $fatMilligrams, ')
          ..write('quantityMillis: $quantityMillis, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('priceMillis: $priceMillis, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalRemindersTable extends LocalReminders
    with TableInfo<$LocalRemindersTable, LocalReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    check: () => ComparableExpr(minuteOfDay).isBetweenValues(0, 1439),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMaskMeta = const VerificationMeta(
    'weekdayMask',
  );
  @override
  late final GeneratedColumn<int> weekdayMask = GeneratedColumn<int>(
    'weekday_mask',
    aliasedName,
    false,
    check: () => ComparableExpr(weekdayMask).isBetweenValues(1, 127),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    title,
    minuteOfDay,
    weekdayMask,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    if (data.containsKey('weekday_mask')) {
      context.handle(
        _weekdayMaskMeta,
        weekdayMask.isAcceptableOrUnknown(
          data['weekday_mask']!,
          _weekdayMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekdayMaskMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
      weekdayMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday_mask'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $LocalRemindersTable createAlias(String alias) {
    return $LocalRemindersTable(attachedDatabase, alias);
  }
}

class LocalReminder extends DataClass implements Insertable<LocalReminder> {
  final int id;
  final String category;
  final String? title;
  final int minuteOfDay;
  final int weekdayMask;
  final bool enabled;
  const LocalReminder({
    required this.id,
    required this.category,
    this.title,
    required this.minuteOfDay,
    required this.weekdayMask,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['weekday_mask'] = Variable<int>(weekdayMask);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  LocalRemindersCompanion toCompanion(bool nullToAbsent) {
    return LocalRemindersCompanion(
      id: Value(id),
      category: Value(category),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      minuteOfDay: Value(minuteOfDay),
      weekdayMask: Value(weekdayMask),
      enabled: Value(enabled),
    );
  }

  factory LocalReminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReminder(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String?>(json['title']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      weekdayMask: serializer.fromJson<int>(json['weekdayMask']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String?>(title),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'weekdayMask': serializer.toJson<int>(weekdayMask),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  LocalReminder copyWith({
    int? id,
    String? category,
    Value<String?> title = const Value.absent(),
    int? minuteOfDay,
    int? weekdayMask,
    bool? enabled,
  }) => LocalReminder(
    id: id ?? this.id,
    category: category ?? this.category,
    title: title.present ? title.value : this.title,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    weekdayMask: weekdayMask ?? this.weekdayMask,
    enabled: enabled ?? this.enabled,
  );
  LocalReminder copyWithCompanion(LocalRemindersCompanion data) {
    return LocalReminder(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      weekdayMask: data.weekdayMask.present
          ? data.weekdayMask.value
          : this.weekdayMask,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReminder(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, category, title, minuteOfDay, weekdayMask, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReminder &&
          other.id == this.id &&
          other.category == this.category &&
          other.title == this.title &&
          other.minuteOfDay == this.minuteOfDay &&
          other.weekdayMask == this.weekdayMask &&
          other.enabled == this.enabled);
}

class LocalRemindersCompanion extends UpdateCompanion<LocalReminder> {
  final Value<int> id;
  final Value<String> category;
  final Value<String?> title;
  final Value<int> minuteOfDay;
  final Value<int> weekdayMask;
  final Value<bool> enabled;
  const LocalRemindersCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.weekdayMask = const Value.absent(),
    this.enabled = const Value.absent(),
  });
  LocalRemindersCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    this.title = const Value.absent(),
    required int minuteOfDay,
    required int weekdayMask,
    this.enabled = const Value.absent(),
  }) : category = Value(category),
       minuteOfDay = Value(minuteOfDay),
       weekdayMask = Value(weekdayMask);
  static Insertable<LocalReminder> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? title,
    Expression<int>? minuteOfDay,
    Expression<int>? weekdayMask,
    Expression<bool>? enabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (weekdayMask != null) 'weekday_mask': weekdayMask,
      if (enabled != null) 'enabled': enabled,
    });
  }

  LocalRemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String?>? title,
    Value<int>? minuteOfDay,
    Value<int>? weekdayMask,
    Value<bool>? enabled,
  }) {
    return LocalRemindersCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      weekdayMask: weekdayMask ?? this.weekdayMask,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (weekdayMask.present) {
      map['weekday_mask'] = Variable<int>(weekdayMask.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRemindersCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }
}

abstract class _$KokDatabase extends GeneratedDatabase {
  _$KokDatabase(QueryExecutor e) : super(e);
  $KokDatabaseManager get managers => $KokDatabaseManager(this);
  late final $WeightMeasurementsTable weightMeasurements =
      $WeightMeasurementsTable(this);
  late final $HealthCategoriesTable healthCategories = $HealthCategoriesTable(
    this,
  );
  late final $MealRecordsTable mealRecords = $MealRecordsTable(this);
  late final $ActivityRecordsTable activityRecords = $ActivityRecordsTable(
    this,
  );
  late final $PersonalProfilesTable personalProfiles = $PersonalProfilesTable(
    this,
  );
  late final $GoalRevisionsTable goalRevisions = $GoalRevisionsTable(this);
  late final $MealTemplatesTable mealTemplates = $MealTemplatesTable(this);
  late final $LocalRemindersTable localReminders = $LocalRemindersTable(this);
  late final Index weightMeasurementsMeasuredAtIdx = Index(
    'weight_measurements_measured_at_idx',
    'CREATE INDEX IF NOT EXISTS weight_measurements_measured_at_idx ON weight_measurements (measured_at)',
  );
  late final Index weightMeasurementsLocalDateIdx = Index(
    'weight_measurements_local_date_idx',
    'CREATE INDEX IF NOT EXISTS weight_measurements_local_date_idx ON weight_measurements (local_date)',
  );
  late final Index mealRecordsOccurredAtIdx = Index(
    'meal_records_occurred_at_idx',
    'CREATE INDEX meal_records_occurred_at_idx ON meal_records (occurred_at, id)',
  );
  late final Index mealRecordsLocalDateIdx = Index(
    'meal_records_local_date_idx',
    'CREATE INDEX meal_records_local_date_idx ON meal_records (local_date, occurred_at, id)',
  );
  late final Index activityRecordsOccurredAtIdx = Index(
    'activity_records_occurred_at_idx',
    'CREATE INDEX activity_records_occurred_at_idx ON activity_records (occurred_at, id)',
  );
  late final Index activityRecordsLocalDateIdx = Index(
    'activity_records_local_date_idx',
    'CREATE INDEX activity_records_local_date_idx ON activity_records (local_date, occurred_at, id)',
  );
  late final Index goalRevisionsEffectiveDateIdx = Index(
    'goal_revisions_effective_date_idx',
    'CREATE INDEX IF NOT EXISTS goal_revisions_effective_date_idx ON goal_revisions (effective_date, created_at, id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    weightMeasurements,
    healthCategories,
    mealRecords,
    activityRecords,
    personalProfiles,
    goalRevisions,
    mealTemplates,
    localReminders,
    weightMeasurementsMeasuredAtIdx,
    weightMeasurementsLocalDateIdx,
    mealRecordsOccurredAtIdx,
    mealRecordsLocalDateIdx,
    activityRecordsOccurredAtIdx,
    activityRecordsLocalDateIdx,
    goalRevisionsEffectiveDateIdx,
  ];
}

typedef $$WeightMeasurementsTableCreateCompanionBuilder =
    WeightMeasurementsCompanion Function({
      Value<int> id,
      required int weightGrams,
      required DateTime measuredAt,
      required String localDate,
      required int utcOffsetMinutes,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$WeightMeasurementsTableUpdateCompanionBuilder =
    WeightMeasurementsCompanion Function({
      Value<int> id,
      Value<int> weightGrams,
      Value<DateTime> measuredAt,
      Value<String> localDate,
      Value<int> utcOffsetMinutes,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$WeightMeasurementsTableFilterComposer
    extends Composer<_$KokDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableFilterComposer({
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

  ColumnFilters<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get measuredAt =>
      $composableBuilder(
        column: $table.measuredAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$WeightMeasurementsTableOrderingComposer
    extends Composer<_$KokDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableOrderingComposer({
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

  ColumnOrderings<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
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
}

class $$WeightMeasurementsTableAnnotationComposer
    extends Composer<_$KokDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weightGrams => $composableBuilder(
    column: $table.weightGrams,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get measuredAt =>
      $composableBuilder(
        column: $table.measuredAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WeightMeasurementsTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $WeightMeasurementsTable,
          WeightMeasurement,
          $$WeightMeasurementsTableFilterComposer,
          $$WeightMeasurementsTableOrderingComposer,
          $$WeightMeasurementsTableAnnotationComposer,
          $$WeightMeasurementsTableCreateCompanionBuilder,
          $$WeightMeasurementsTableUpdateCompanionBuilder,
          (
            WeightMeasurement,
            BaseReferences<
              _$KokDatabase,
              $WeightMeasurementsTable,
              WeightMeasurement
            >,
          ),
          WeightMeasurement,
          PrefetchHooks Function()
        > {
  $$WeightMeasurementsTableTableManager(
    _$KokDatabase db,
    $WeightMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightMeasurementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> weightGrams = const Value.absent(),
                Value<DateTime> measuredAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => WeightMeasurementsCompanion(
                id: id,
                weightGrams: weightGrams,
                measuredAt: measuredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int weightGrams,
                required DateTime measuredAt,
                required String localDate,
                required int utcOffsetMinutes,
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => WeightMeasurementsCompanion.insert(
                id: id,
                weightGrams: weightGrams,
                measuredAt: measuredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightMeasurementsTable, WeightMeasurement>(
                    table,
                  ),
                  BaseReferences<
                    _$KokDatabase,
                    $WeightMeasurementsTable,
                    WeightMeasurement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $WeightMeasurementsTable,
      WeightMeasurement,
      $$WeightMeasurementsTableFilterComposer,
      $$WeightMeasurementsTableOrderingComposer,
      $$WeightMeasurementsTableAnnotationComposer,
      $$WeightMeasurementsTableCreateCompanionBuilder,
      $$WeightMeasurementsTableUpdateCompanionBuilder,
      (
        WeightMeasurement,
        BaseReferences<
          _$KokDatabase,
          $WeightMeasurementsTable,
          WeightMeasurement
        >,
      ),
      WeightMeasurement,
      PrefetchHooks Function()
    >;
typedef $$HealthCategoriesTableCreateCompanionBuilder =
    HealthCategoriesCompanion Function({
      Value<int> id,
      required String kind,
      required String label,
    });
typedef $$HealthCategoriesTableUpdateCompanionBuilder =
    HealthCategoriesCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> label,
    });

class $$HealthCategoriesTableFilterComposer
    extends Composer<_$KokDatabase, $HealthCategoriesTable> {
  $$HealthCategoriesTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthCategoriesTableOrderingComposer
    extends Composer<_$KokDatabase, $HealthCategoriesTable> {
  $$HealthCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthCategoriesTableAnnotationComposer
    extends Composer<_$KokDatabase, $HealthCategoriesTable> {
  $$HealthCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);
}

class $$HealthCategoriesTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $HealthCategoriesTable,
          HealthCategory,
          $$HealthCategoriesTableFilterComposer,
          $$HealthCategoriesTableOrderingComposer,
          $$HealthCategoriesTableAnnotationComposer,
          $$HealthCategoriesTableCreateCompanionBuilder,
          $$HealthCategoriesTableUpdateCompanionBuilder,
          (
            HealthCategory,
            BaseReferences<
              _$KokDatabase,
              $HealthCategoriesTable,
              HealthCategory
            >,
          ),
          HealthCategory,
          PrefetchHooks Function()
        > {
  $$HealthCategoriesTableTableManager(
    _$KokDatabase db,
    $HealthCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> label = const Value.absent(),
          }) => HealthCategoriesCompanion(id: id, kind: kind, label: label),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String label,
              }) => HealthCategoriesCompanion.insert(
                id: id,
                kind: kind,
                label: label,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthCategoriesTable, HealthCategory>(table),
                  BaseReferences<
                    _$KokDatabase,
                    $HealthCategoriesTable,
                    HealthCategory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $HealthCategoriesTable,
      HealthCategory,
      $$HealthCategoriesTableFilterComposer,
      $$HealthCategoriesTableOrderingComposer,
      $$HealthCategoriesTableAnnotationComposer,
      $$HealthCategoriesTableCreateCompanionBuilder,
      $$HealthCategoriesTableUpdateCompanionBuilder,
      (
        HealthCategory,
        BaseReferences<_$KokDatabase, $HealthCategoriesTable, HealthCategory>,
      ),
      HealthCategory,
      PrefetchHooks Function()
    >;
typedef $$MealRecordsTableCreateCompanionBuilder =
    MealRecordsCompanion Function({
      Value<int> id,
      required String name,
      required String categoryId,
      required String categoryLabel,
      Value<int?> calories,
      Value<int?> proteinMilligrams,
      Value<int?> carbohydrateMilligrams,
      Value<int?> fatMilligrams,
      Value<int?> quantityMillis,
      Value<String?> quantityUnit,
      Value<int?> priceMillis,
      Value<String?> currency,
      Value<String?> note,
      required DateTime occurredAt,
      required String localDate,
      required int utcOffsetMinutes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$MealRecordsTableUpdateCompanionBuilder =
    MealRecordsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> categoryId,
      Value<String> categoryLabel,
      Value<int?> calories,
      Value<int?> proteinMilligrams,
      Value<int?> carbohydrateMilligrams,
      Value<int?> fatMilligrams,
      Value<int?> quantityMillis,
      Value<String?> quantityUnit,
      Value<int?> priceMillis,
      Value<String?> currency,
      Value<String?> note,
      Value<DateTime> occurredAt,
      Value<String> localDate,
      Value<int> utcOffsetMinutes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$MealRecordsTableFilterComposer
    extends Composer<_$KokDatabase, $MealRecordsTable> {
  $$MealRecordsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$MealRecordsTableOrderingComposer
    extends Composer<_$KokDatabase, $MealRecordsTable> {
  $$MealRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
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
}

class $$MealRecordsTableAnnotationComposer
    extends Composer<_$KokDatabase, $MealRecordsTable> {
  $$MealRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MealRecordsTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $MealRecordsTable,
          MealRecord,
          $$MealRecordsTableFilterComposer,
          $$MealRecordsTableOrderingComposer,
          $$MealRecordsTableAnnotationComposer,
          $$MealRecordsTableCreateCompanionBuilder,
          $$MealRecordsTableUpdateCompanionBuilder,
          (
            MealRecord,
            BaseReferences<_$KokDatabase, $MealRecordsTable, MealRecord>,
          ),
          MealRecord,
          PrefetchHooks Function()
        > {
  $$MealRecordsTableTableManager(_$KokDatabase db, $MealRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryLabel = const Value.absent(),
                Value<int?> calories = const Value.absent(),
                Value<int?> proteinMilligrams = const Value.absent(),
                Value<int?> carbohydrateMilligrams = const Value.absent(),
                Value<int?> fatMilligrams = const Value.absent(),
                Value<int?> quantityMillis = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> priceMillis = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MealRecordsCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                calories: calories,
                proteinMilligrams: proteinMilligrams,
                carbohydrateMilligrams: carbohydrateMilligrams,
                fatMilligrams: fatMilligrams,
                quantityMillis: quantityMillis,
                quantityUnit: quantityUnit,
                priceMillis: priceMillis,
                currency: currency,
                note: note,
                occurredAt: occurredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String categoryId,
                required String categoryLabel,
                Value<int?> calories = const Value.absent(),
                Value<int?> proteinMilligrams = const Value.absent(),
                Value<int?> carbohydrateMilligrams = const Value.absent(),
                Value<int?> fatMilligrams = const Value.absent(),
                Value<int?> quantityMillis = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> priceMillis = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime occurredAt,
                required String localDate,
                required int utcOffsetMinutes,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => MealRecordsCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                calories: calories,
                proteinMilligrams: proteinMilligrams,
                carbohydrateMilligrams: carbohydrateMilligrams,
                fatMilligrams: fatMilligrams,
                quantityMillis: quantityMillis,
                quantityUnit: quantityUnit,
                priceMillis: priceMillis,
                currency: currency,
                note: note,
                occurredAt: occurredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealRecordsTable, MealRecord>(table),
                  BaseReferences<_$KokDatabase, $MealRecordsTable, MealRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $MealRecordsTable,
      MealRecord,
      $$MealRecordsTableFilterComposer,
      $$MealRecordsTableOrderingComposer,
      $$MealRecordsTableAnnotationComposer,
      $$MealRecordsTableCreateCompanionBuilder,
      $$MealRecordsTableUpdateCompanionBuilder,
      (
        MealRecord,
        BaseReferences<_$KokDatabase, $MealRecordsTable, MealRecord>,
      ),
      MealRecord,
      PrefetchHooks Function()
    >;
typedef $$ActivityRecordsTableCreateCompanionBuilder =
    ActivityRecordsCompanion Function({
      Value<int> id,
      required String name,
      required String categoryId,
      required String categoryLabel,
      required int durationMinutes,
      Value<int?> caloriesBurned,
      Value<int?> distanceMetres,
      Value<String?> intensity,
      Value<String?> note,
      required DateTime occurredAt,
      required String localDate,
      required int utcOffsetMinutes,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ActivityRecordsTableUpdateCompanionBuilder =
    ActivityRecordsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> categoryId,
      Value<String> categoryLabel,
      Value<int> durationMinutes,
      Value<int?> caloriesBurned,
      Value<int?> distanceMetres,
      Value<String?> intensity,
      Value<String?> note,
      Value<DateTime> occurredAt,
      Value<String> localDate,
      Value<int> utcOffsetMinutes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$ActivityRecordsTableFilterComposer
    extends Composer<_$KokDatabase, $ActivityRecordsTable> {
  $$ActivityRecordsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distanceMetres => $composableBuilder(
    column: $table.distanceMetres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ActivityRecordsTableOrderingComposer
    extends Composer<_$KokDatabase, $ActivityRecordsTable> {
  $$ActivityRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distanceMetres => $composableBuilder(
    column: $table.distanceMetres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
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
}

class $$ActivityRecordsTableAnnotationComposer
    extends Composer<_$KokDatabase, $ActivityRecordsTable> {
  $$ActivityRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distanceMetres => $composableBuilder(
    column: $table.distanceMetres,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ActivityRecordsTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $ActivityRecordsTable,
          ActivityRecord,
          $$ActivityRecordsTableFilterComposer,
          $$ActivityRecordsTableOrderingComposer,
          $$ActivityRecordsTableAnnotationComposer,
          $$ActivityRecordsTableCreateCompanionBuilder,
          $$ActivityRecordsTableUpdateCompanionBuilder,
          (
            ActivityRecord,
            BaseReferences<
              _$KokDatabase,
              $ActivityRecordsTable,
              ActivityRecord
            >,
          ),
          ActivityRecord,
          PrefetchHooks Function()
        > {
  $$ActivityRecordsTableTableManager(
    _$KokDatabase db,
    $ActivityRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryLabel = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<int?> caloriesBurned = const Value.absent(),
                Value<int?> distanceMetres = const Value.absent(),
                Value<String?> intensity = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ActivityRecordsCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                durationMinutes: durationMinutes,
                caloriesBurned: caloriesBurned,
                distanceMetres: distanceMetres,
                intensity: intensity,
                note: note,
                occurredAt: occurredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String categoryId,
                required String categoryLabel,
                required int durationMinutes,
                Value<int?> caloriesBurned = const Value.absent(),
                Value<int?> distanceMetres = const Value.absent(),
                Value<String?> intensity = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime occurredAt,
                required String localDate,
                required int utcOffsetMinutes,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ActivityRecordsCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                durationMinutes: durationMinutes,
                caloriesBurned: caloriesBurned,
                distanceMetres: distanceMetres,
                intensity: intensity,
                note: note,
                occurredAt: occurredAt,
                localDate: localDate,
                utcOffsetMinutes: utcOffsetMinutes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityRecordsTable, ActivityRecord>(table),
                  BaseReferences<
                    _$KokDatabase,
                    $ActivityRecordsTable,
                    ActivityRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $ActivityRecordsTable,
      ActivityRecord,
      $$ActivityRecordsTableFilterComposer,
      $$ActivityRecordsTableOrderingComposer,
      $$ActivityRecordsTableAnnotationComposer,
      $$ActivityRecordsTableCreateCompanionBuilder,
      $$ActivityRecordsTableUpdateCompanionBuilder,
      (
        ActivityRecord,
        BaseReferences<_$KokDatabase, $ActivityRecordsTable, ActivityRecord>,
      ),
      ActivityRecord,
      PrefetchHooks Function()
    >;
typedef $$PersonalProfilesTableCreateCompanionBuilder =
    PersonalProfilesCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> dateOfBirth,
      Value<int?> heightMillimetres,
      Value<int?> initialWeightGrams,
      Value<String?> journeyStartDate,
      Value<String?> biologicalSex,
      Value<String?> activityLevel,
      required String preferredWeightUnit,
      required String preferredHeightUnit,
      Value<String> preferredCurrency,
      Value<String?> localPictureReference,
    });
typedef $$PersonalProfilesTableUpdateCompanionBuilder =
    PersonalProfilesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> dateOfBirth,
      Value<int?> heightMillimetres,
      Value<int?> initialWeightGrams,
      Value<String?> journeyStartDate,
      Value<String?> biologicalSex,
      Value<String?> activityLevel,
      Value<String> preferredWeightUnit,
      Value<String> preferredHeightUnit,
      Value<String> preferredCurrency,
      Value<String?> localPictureReference,
    });

class $$PersonalProfilesTableFilterComposer
    extends Composer<_$KokDatabase, $PersonalProfilesTable> {
  $$PersonalProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightMillimetres => $composableBuilder(
    column: $table.heightMillimetres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialWeightGrams => $composableBuilder(
    column: $table.initialWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journeyStartDate => $composableBuilder(
    column: $table.journeyStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredHeightUnit => $composableBuilder(
    column: $table.preferredHeightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredCurrency => $composableBuilder(
    column: $table.preferredCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPictureReference => $composableBuilder(
    column: $table.localPictureReference,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalProfilesTableOrderingComposer
    extends Composer<_$KokDatabase, $PersonalProfilesTable> {
  $$PersonalProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightMillimetres => $composableBuilder(
    column: $table.heightMillimetres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialWeightGrams => $composableBuilder(
    column: $table.initialWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journeyStartDate => $composableBuilder(
    column: $table.journeyStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredHeightUnit => $composableBuilder(
    column: $table.preferredHeightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredCurrency => $composableBuilder(
    column: $table.preferredCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPictureReference => $composableBuilder(
    column: $table.localPictureReference,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalProfilesTableAnnotationComposer
    extends Composer<_$KokDatabase, $PersonalProfilesTable> {
  $$PersonalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heightMillimetres => $composableBuilder(
    column: $table.heightMillimetres,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialWeightGrams => $composableBuilder(
    column: $table.initialWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get journeyStartDate => $composableBuilder(
    column: $table.journeyStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get biologicalSex => $composableBuilder(
    column: $table.biologicalSex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredWeightUnit => $composableBuilder(
    column: $table.preferredWeightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredHeightUnit => $composableBuilder(
    column: $table.preferredHeightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredCurrency => $composableBuilder(
    column: $table.preferredCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPictureReference => $composableBuilder(
    column: $table.localPictureReference,
    builder: (column) => column,
  );
}

class $$PersonalProfilesTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $PersonalProfilesTable,
          PersonalProfileRow,
          $$PersonalProfilesTableFilterComposer,
          $$PersonalProfilesTableOrderingComposer,
          $$PersonalProfilesTableAnnotationComposer,
          $$PersonalProfilesTableCreateCompanionBuilder,
          $$PersonalProfilesTableUpdateCompanionBuilder,
          (
            PersonalProfileRow,
            BaseReferences<
              _$KokDatabase,
              $PersonalProfilesTable,
              PersonalProfileRow
            >,
          ),
          PersonalProfileRow,
          PrefetchHooks Function()
        > {
  $$PersonalProfilesTableTableManager(
    _$KokDatabase db,
    $PersonalProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> dateOfBirth = const Value.absent(),
                Value<int?> heightMillimetres = const Value.absent(),
                Value<int?> initialWeightGrams = const Value.absent(),
                Value<String?> journeyStartDate = const Value.absent(),
                Value<String?> biologicalSex = const Value.absent(),
                Value<String?> activityLevel = const Value.absent(),
                Value<String> preferredWeightUnit = const Value.absent(),
                Value<String> preferredHeightUnit = const Value.absent(),
                Value<String> preferredCurrency = const Value.absent(),
                Value<String?> localPictureReference = const Value.absent(),
              }) => PersonalProfilesCompanion(
                id: id,
                name: name,
                dateOfBirth: dateOfBirth,
                heightMillimetres: heightMillimetres,
                initialWeightGrams: initialWeightGrams,
                journeyStartDate: journeyStartDate,
                biologicalSex: biologicalSex,
                activityLevel: activityLevel,
                preferredWeightUnit: preferredWeightUnit,
                preferredHeightUnit: preferredHeightUnit,
                preferredCurrency: preferredCurrency,
                localPictureReference: localPictureReference,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> dateOfBirth = const Value.absent(),
                Value<int?> heightMillimetres = const Value.absent(),
                Value<int?> initialWeightGrams = const Value.absent(),
                Value<String?> journeyStartDate = const Value.absent(),
                Value<String?> biologicalSex = const Value.absent(),
                Value<String?> activityLevel = const Value.absent(),
                required String preferredWeightUnit,
                required String preferredHeightUnit,
                Value<String> preferredCurrency = const Value.absent(),
                Value<String?> localPictureReference = const Value.absent(),
              }) => PersonalProfilesCompanion.insert(
                id: id,
                name: name,
                dateOfBirth: dateOfBirth,
                heightMillimetres: heightMillimetres,
                initialWeightGrams: initialWeightGrams,
                journeyStartDate: journeyStartDate,
                biologicalSex: biologicalSex,
                activityLevel: activityLevel,
                preferredWeightUnit: preferredWeightUnit,
                preferredHeightUnit: preferredHeightUnit,
                preferredCurrency: preferredCurrency,
                localPictureReference: localPictureReference,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalProfilesTable, PersonalProfileRow>(
                    table,
                  ),
                  BaseReferences<
                    _$KokDatabase,
                    $PersonalProfilesTable,
                    PersonalProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $PersonalProfilesTable,
      PersonalProfileRow,
      $$PersonalProfilesTableFilterComposer,
      $$PersonalProfilesTableOrderingComposer,
      $$PersonalProfilesTableAnnotationComposer,
      $$PersonalProfilesTableCreateCompanionBuilder,
      $$PersonalProfilesTableUpdateCompanionBuilder,
      (
        PersonalProfileRow,
        BaseReferences<
          _$KokDatabase,
          $PersonalProfilesTable,
          PersonalProfileRow
        >,
      ),
      PersonalProfileRow,
      PrefetchHooks Function()
    >;
typedef $$GoalRevisionsTableCreateCompanionBuilder =
    GoalRevisionsCompanion Function({
      Value<int> id,
      Value<String?> goalType,
      Value<int?> targetWeightGrams,
      Value<int?> baselineWeightGrams,
      Value<String?> targetDate,
      Value<int?> dailyCalorieTarget,
      required String effectiveDate,
      required DateTime createdAt,
    });
typedef $$GoalRevisionsTableUpdateCompanionBuilder =
    GoalRevisionsCompanion Function({
      Value<int> id,
      Value<String?> goalType,
      Value<int?> targetWeightGrams,
      Value<int?> baselineWeightGrams,
      Value<String?> targetDate,
      Value<int?> dailyCalorieTarget,
      Value<String> effectiveDate,
      Value<DateTime> createdAt,
    });

class $$GoalRevisionsTableFilterComposer
    extends Composer<_$KokDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableFilterComposer({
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

  ColumnFilters<String> get goalType => $composableBuilder(
    column: $table.goalType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetWeightGrams => $composableBuilder(
    column: $table.targetWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baselineWeightGrams => $composableBuilder(
    column: $table.baselineWeightGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$GoalRevisionsTableOrderingComposer
    extends Composer<_$KokDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableOrderingComposer({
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

  ColumnOrderings<String> get goalType => $composableBuilder(
    column: $table.goalType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetWeightGrams => $composableBuilder(
    column: $table.targetWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baselineWeightGrams => $composableBuilder(
    column: $table.baselineWeightGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalRevisionsTableAnnotationComposer
    extends Composer<_$KokDatabase, $GoalRevisionsTable> {
  $$GoalRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumn<int> get targetWeightGrams => $composableBuilder(
    column: $table.targetWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get baselineWeightGrams => $composableBuilder(
    column: $table.baselineWeightGrams,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveDate => $composableBuilder(
    column: $table.effectiveDate,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GoalRevisionsTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $GoalRevisionsTable,
          GoalRevisionRow,
          $$GoalRevisionsTableFilterComposer,
          $$GoalRevisionsTableOrderingComposer,
          $$GoalRevisionsTableAnnotationComposer,
          $$GoalRevisionsTableCreateCompanionBuilder,
          $$GoalRevisionsTableUpdateCompanionBuilder,
          (
            GoalRevisionRow,
            BaseReferences<_$KokDatabase, $GoalRevisionsTable, GoalRevisionRow>,
          ),
          GoalRevisionRow,
          PrefetchHooks Function()
        > {
  $$GoalRevisionsTableTableManager(_$KokDatabase db, $GoalRevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> goalType = const Value.absent(),
                Value<int?> targetWeightGrams = const Value.absent(),
                Value<int?> baselineWeightGrams = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> dailyCalorieTarget = const Value.absent(),
                Value<String> effectiveDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GoalRevisionsCompanion(
                id: id,
                goalType: goalType,
                targetWeightGrams: targetWeightGrams,
                baselineWeightGrams: baselineWeightGrams,
                targetDate: targetDate,
                dailyCalorieTarget: dailyCalorieTarget,
                effectiveDate: effectiveDate,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> goalType = const Value.absent(),
                Value<int?> targetWeightGrams = const Value.absent(),
                Value<int?> baselineWeightGrams = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> dailyCalorieTarget = const Value.absent(),
                required String effectiveDate,
                required DateTime createdAt,
              }) => GoalRevisionsCompanion.insert(
                id: id,
                goalType: goalType,
                targetWeightGrams: targetWeightGrams,
                baselineWeightGrams: baselineWeightGrams,
                targetDate: targetDate,
                dailyCalorieTarget: dailyCalorieTarget,
                effectiveDate: effectiveDate,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalRevisionsTable, GoalRevisionRow>(table),
                  BaseReferences<
                    _$KokDatabase,
                    $GoalRevisionsTable,
                    GoalRevisionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $GoalRevisionsTable,
      GoalRevisionRow,
      $$GoalRevisionsTableFilterComposer,
      $$GoalRevisionsTableOrderingComposer,
      $$GoalRevisionsTableAnnotationComposer,
      $$GoalRevisionsTableCreateCompanionBuilder,
      $$GoalRevisionsTableUpdateCompanionBuilder,
      (
        GoalRevisionRow,
        BaseReferences<_$KokDatabase, $GoalRevisionsTable, GoalRevisionRow>,
      ),
      GoalRevisionRow,
      PrefetchHooks Function()
    >;
typedef $$MealTemplatesTableCreateCompanionBuilder =
    MealTemplatesCompanion Function({
      Value<int> id,
      required String name,
      required String categoryId,
      required String categoryLabel,
      Value<int?> calories,
      Value<int?> proteinMilligrams,
      Value<int?> carbohydrateMilligrams,
      Value<int?> fatMilligrams,
      Value<int?> quantityMillis,
      Value<String?> quantityUnit,
      Value<int?> priceMillis,
      Value<String?> currency,
      Value<String?> note,
      Value<bool> favorite,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$MealTemplatesTableUpdateCompanionBuilder =
    MealTemplatesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> categoryId,
      Value<String> categoryLabel,
      Value<int?> calories,
      Value<int?> proteinMilligrams,
      Value<int?> carbohydrateMilligrams,
      Value<int?> fatMilligrams,
      Value<int?> quantityMillis,
      Value<String?> quantityUnit,
      Value<int?> priceMillis,
      Value<String?> currency,
      Value<String?> note,
      Value<bool> favorite,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$MealTemplatesTableFilterComposer
    extends Composer<_$KokDatabase, $MealTemplatesTable> {
  $$MealTemplatesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$MealTemplatesTableOrderingComposer
    extends Composer<_$KokDatabase, $MealTemplatesTable> {
  $$MealTemplatesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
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
}

class $$MealTemplatesTableAnnotationComposer
    extends Composer<_$KokDatabase, $MealTemplatesTable> {
  $$MealTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryLabel => $composableBuilder(
    column: $table.categoryLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<int> get proteinMilligrams => $composableBuilder(
    column: $table.proteinMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carbohydrateMilligrams => $composableBuilder(
    column: $table.carbohydrateMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fatMilligrams => $composableBuilder(
    column: $table.fatMilligrams,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityMillis => $composableBuilder(
    column: $table.quantityMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceMillis => $composableBuilder(
    column: $table.priceMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MealTemplatesTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $MealTemplatesTable,
          MealTemplateRow,
          $$MealTemplatesTableFilterComposer,
          $$MealTemplatesTableOrderingComposer,
          $$MealTemplatesTableAnnotationComposer,
          $$MealTemplatesTableCreateCompanionBuilder,
          $$MealTemplatesTableUpdateCompanionBuilder,
          (
            MealTemplateRow,
            BaseReferences<_$KokDatabase, $MealTemplatesTable, MealTemplateRow>,
          ),
          MealTemplateRow,
          PrefetchHooks Function()
        > {
  $$MealTemplatesTableTableManager(_$KokDatabase db, $MealTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> categoryLabel = const Value.absent(),
                Value<int?> calories = const Value.absent(),
                Value<int?> proteinMilligrams = const Value.absent(),
                Value<int?> carbohydrateMilligrams = const Value.absent(),
                Value<int?> fatMilligrams = const Value.absent(),
                Value<int?> quantityMillis = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> priceMillis = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => MealTemplatesCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                calories: calories,
                proteinMilligrams: proteinMilligrams,
                carbohydrateMilligrams: carbohydrateMilligrams,
                fatMilligrams: fatMilligrams,
                quantityMillis: quantityMillis,
                quantityUnit: quantityUnit,
                priceMillis: priceMillis,
                currency: currency,
                note: note,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String categoryId,
                required String categoryLabel,
                Value<int?> calories = const Value.absent(),
                Value<int?> proteinMilligrams = const Value.absent(),
                Value<int?> carbohydrateMilligrams = const Value.absent(),
                Value<int?> fatMilligrams = const Value.absent(),
                Value<int?> quantityMillis = const Value.absent(),
                Value<String?> quantityUnit = const Value.absent(),
                Value<int?> priceMillis = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => MealTemplatesCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                categoryLabel: categoryLabel,
                calories: calories,
                proteinMilligrams: proteinMilligrams,
                carbohydrateMilligrams: carbohydrateMilligrams,
                fatMilligrams: fatMilligrams,
                quantityMillis: quantityMillis,
                quantityUnit: quantityUnit,
                priceMillis: priceMillis,
                currency: currency,
                note: note,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealTemplatesTable, MealTemplateRow>(table),
                  BaseReferences<
                    _$KokDatabase,
                    $MealTemplatesTable,
                    MealTemplateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $MealTemplatesTable,
      MealTemplateRow,
      $$MealTemplatesTableFilterComposer,
      $$MealTemplatesTableOrderingComposer,
      $$MealTemplatesTableAnnotationComposer,
      $$MealTemplatesTableCreateCompanionBuilder,
      $$MealTemplatesTableUpdateCompanionBuilder,
      (
        MealTemplateRow,
        BaseReferences<_$KokDatabase, $MealTemplatesTable, MealTemplateRow>,
      ),
      MealTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$LocalRemindersTableCreateCompanionBuilder =
    LocalRemindersCompanion Function({
      Value<int> id,
      required String category,
      Value<String?> title,
      required int minuteOfDay,
      required int weekdayMask,
      Value<bool> enabled,
    });
typedef $$LocalRemindersTableUpdateCompanionBuilder =
    LocalRemindersCompanion Function({
      Value<int> id,
      Value<String> category,
      Value<String?> title,
      Value<int> minuteOfDay,
      Value<int> weekdayMask,
      Value<bool> enabled,
    });

class $$LocalRemindersTableFilterComposer
    extends Composer<_$KokDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalRemindersTableOrderingComposer
    extends Composer<_$KokDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalRemindersTableAnnotationComposer
    extends Composer<_$KokDatabase, $LocalRemindersTable> {
  $$LocalRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);
}

class $$LocalRemindersTableTableManager
    extends
        RootTableManager<
          _$KokDatabase,
          $LocalRemindersTable,
          LocalReminder,
          $$LocalRemindersTableFilterComposer,
          $$LocalRemindersTableOrderingComposer,
          $$LocalRemindersTableAnnotationComposer,
          $$LocalRemindersTableCreateCompanionBuilder,
          $$LocalRemindersTableUpdateCompanionBuilder,
          (
            LocalReminder,
            BaseReferences<_$KokDatabase, $LocalRemindersTable, LocalReminder>,
          ),
          LocalReminder,
          PrefetchHooks Function()
        > {
  $$LocalRemindersTableTableManager(
    _$KokDatabase db,
    $LocalRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> weekdayMask = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
              }) => LocalRemindersCompanion(
                id: id,
                category: category,
                title: title,
                minuteOfDay: minuteOfDay,
                weekdayMask: weekdayMask,
                enabled: enabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                Value<String?> title = const Value.absent(),
                required int minuteOfDay,
                required int weekdayMask,
                Value<bool> enabled = const Value.absent(),
              }) => LocalRemindersCompanion.insert(
                id: id,
                category: category,
                title: title,
                minuteOfDay: minuteOfDay,
                weekdayMask: weekdayMask,
                enabled: enabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalRemindersTable, LocalReminder>(table),
                  BaseReferences<
                    _$KokDatabase,
                    $LocalRemindersTable,
                    LocalReminder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$KokDatabase,
      $LocalRemindersTable,
      LocalReminder,
      $$LocalRemindersTableFilterComposer,
      $$LocalRemindersTableOrderingComposer,
      $$LocalRemindersTableAnnotationComposer,
      $$LocalRemindersTableCreateCompanionBuilder,
      $$LocalRemindersTableUpdateCompanionBuilder,
      (
        LocalReminder,
        BaseReferences<_$KokDatabase, $LocalRemindersTable, LocalReminder>,
      ),
      LocalReminder,
      PrefetchHooks Function()
    >;

class $KokDatabaseManager {
  final _$KokDatabase _db;
  $KokDatabaseManager(this._db);
  $$WeightMeasurementsTableTableManager get weightMeasurements =>
      $$WeightMeasurementsTableTableManager(_db, _db.weightMeasurements);
  $$HealthCategoriesTableTableManager get healthCategories =>
      $$HealthCategoriesTableTableManager(_db, _db.healthCategories);
  $$MealRecordsTableTableManager get mealRecords =>
      $$MealRecordsTableTableManager(_db, _db.mealRecords);
  $$ActivityRecordsTableTableManager get activityRecords =>
      $$ActivityRecordsTableTableManager(_db, _db.activityRecords);
  $$PersonalProfilesTableTableManager get personalProfiles =>
      $$PersonalProfilesTableTableManager(_db, _db.personalProfiles);
  $$GoalRevisionsTableTableManager get goalRevisions =>
      $$GoalRevisionsTableTableManager(_db, _db.goalRevisions);
  $$MealTemplatesTableTableManager get mealTemplates =>
      $$MealTemplatesTableTableManager(_db, _db.mealTemplates);
  $$LocalRemindersTableTableManager get localReminders =>
      $$LocalRemindersTableTableManager(_db, _db.localReminders);
}
