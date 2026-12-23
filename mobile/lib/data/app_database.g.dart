// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LogEntryRowsTable extends LogEntryRows
    with TableInfo<$LogEntryRowsTable, LogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogEntryRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _logIdMeta = const VerificationMeta('logId');
  @override
  late final GeneratedColumn<String> logId = GeneratedColumn<String>(
    'log_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costSnapshotMeta = const VerificationMeta(
    'costSnapshot',
  );
  @override
  late final GeneratedColumn<double> costSnapshot = GeneratedColumn<double>(
    'cost_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencySnapshotMeta = const VerificationMeta(
    'currencySnapshot',
  );
  @override
  late final GeneratedColumn<String> currencySnapshot = GeneratedColumn<String>(
    'currency_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TriggerTag, String> triggerTag =
      GeneratedColumn<String>(
        'trigger_tag',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('none'),
      ).withConverter<TriggerTag>($LogEntryRowsTable.$convertertriggerTag);
  static const VerificationMeta _customTagLabelMeta = const VerificationMeta(
    'customTagLabel',
  );
  @override
  late final GeneratedColumn<String> customTagLabel = GeneratedColumn<String>(
    'custom_tag_label',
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
  late final GeneratedColumnWithTypeConverter<CreatedVia, String> createdVia =
      GeneratedColumn<String>(
        'created_via',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('quick'),
      ).withConverter<CreatedVia>($LogEntryRowsTable.$convertercreatedVia);
  @override
  List<GeneratedColumn> get $columns => [
    logId,
    userId,
    occurredAt,
    loggedAt,
    costSnapshot,
    currencySnapshot,
    triggerTag,
    customTagLabel,
    note,
    createdVia,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_entry_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('log_id')) {
      context.handle(
        _logIdMeta,
        logId.isAcceptableOrUnknown(data['log_id']!, _logIdMeta),
      );
    } else if (isInserting) {
      context.missing(_logIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('cost_snapshot')) {
      context.handle(
        _costSnapshotMeta,
        costSnapshot.isAcceptableOrUnknown(
          data['cost_snapshot']!,
          _costSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costSnapshotMeta);
    }
    if (data.containsKey('currency_snapshot')) {
      context.handle(
        _currencySnapshotMeta,
        currencySnapshot.isAcceptableOrUnknown(
          data['currency_snapshot']!,
          _currencySnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencySnapshotMeta);
    }
    if (data.containsKey('custom_tag_label')) {
      context.handle(
        _customTagLabelMeta,
        customTagLabel.isAcceptableOrUnknown(
          data['custom_tag_label']!,
          _customTagLabelMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {logId};
  @override
  LogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogEntry(
      logId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}log_id'],
          )!,
      userId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}user_id'],
          )!,
      occurredAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}occurred_at'],
          )!,
      loggedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}logged_at'],
          )!,
      costSnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}cost_snapshot'],
          )!,
      currencySnapshot:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}currency_snapshot'],
          )!,
      triggerTag: $LogEntryRowsTable.$convertertriggerTag.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}trigger_tag'],
        )!,
      ),
      customTagLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_tag_label'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdVia: $LogEntryRowsTable.$convertercreatedVia.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_via'],
        )!,
      ),
    );
  }

  @override
  $LogEntryRowsTable createAlias(String alias) {
    return $LogEntryRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<TriggerTag, String> $convertertriggerTag =
      const TriggerTagConverter();
  static JsonTypeConverter2<CreatedVia, String, String> $convertercreatedVia =
      const EnumNameConverter<CreatedVia>(CreatedVia.values);
}

class LogEntryRowsCompanion extends UpdateCompanion<LogEntry> {
  final Value<String> logId;
  final Value<String> userId;
  final Value<DateTime> occurredAt;
  final Value<DateTime> loggedAt;
  final Value<double> costSnapshot;
  final Value<String> currencySnapshot;
  final Value<TriggerTag> triggerTag;
  final Value<String?> customTagLabel;
  final Value<String?> note;
  final Value<CreatedVia> createdVia;
  final Value<int> rowid;
  const LogEntryRowsCompanion({
    this.logId = const Value.absent(),
    this.userId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.costSnapshot = const Value.absent(),
    this.currencySnapshot = const Value.absent(),
    this.triggerTag = const Value.absent(),
    this.customTagLabel = const Value.absent(),
    this.note = const Value.absent(),
    this.createdVia = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LogEntryRowsCompanion.insert({
    required String logId,
    required String userId,
    required DateTime occurredAt,
    required DateTime loggedAt,
    required double costSnapshot,
    required String currencySnapshot,
    this.triggerTag = const Value.absent(),
    this.customTagLabel = const Value.absent(),
    this.note = const Value.absent(),
    this.createdVia = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : logId = Value(logId),
       userId = Value(userId),
       occurredAt = Value(occurredAt),
       loggedAt = Value(loggedAt),
       costSnapshot = Value(costSnapshot),
       currencySnapshot = Value(currencySnapshot);
  static Insertable<LogEntry> custom({
    Expression<String>? logId,
    Expression<String>? userId,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? loggedAt,
    Expression<double>? costSnapshot,
    Expression<String>? currencySnapshot,
    Expression<String>? triggerTag,
    Expression<String>? customTagLabel,
    Expression<String>? note,
    Expression<String>? createdVia,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (logId != null) 'log_id': logId,
      if (userId != null) 'user_id': userId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (costSnapshot != null) 'cost_snapshot': costSnapshot,
      if (currencySnapshot != null) 'currency_snapshot': currencySnapshot,
      if (triggerTag != null) 'trigger_tag': triggerTag,
      if (customTagLabel != null) 'custom_tag_label': customTagLabel,
      if (note != null) 'note': note,
      if (createdVia != null) 'created_via': createdVia,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LogEntryRowsCompanion copyWith({
    Value<String>? logId,
    Value<String>? userId,
    Value<DateTime>? occurredAt,
    Value<DateTime>? loggedAt,
    Value<double>? costSnapshot,
    Value<String>? currencySnapshot,
    Value<TriggerTag>? triggerTag,
    Value<String?>? customTagLabel,
    Value<String?>? note,
    Value<CreatedVia>? createdVia,
    Value<int>? rowid,
  }) {
    return LogEntryRowsCompanion(
      logId: logId ?? this.logId,
      userId: userId ?? this.userId,
      occurredAt: occurredAt ?? this.occurredAt,
      loggedAt: loggedAt ?? this.loggedAt,
      costSnapshot: costSnapshot ?? this.costSnapshot,
      currencySnapshot: currencySnapshot ?? this.currencySnapshot,
      triggerTag: triggerTag ?? this.triggerTag,
      customTagLabel: customTagLabel ?? this.customTagLabel,
      note: note ?? this.note,
      createdVia: createdVia ?? this.createdVia,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (logId.present) {
      map['log_id'] = Variable<String>(logId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (costSnapshot.present) {
      map['cost_snapshot'] = Variable<double>(costSnapshot.value);
    }
    if (currencySnapshot.present) {
      map['currency_snapshot'] = Variable<String>(currencySnapshot.value);
    }
    if (triggerTag.present) {
      map['trigger_tag'] = Variable<String>(
        $LogEntryRowsTable.$convertertriggerTag.toSql(triggerTag.value),
      );
    }
    if (customTagLabel.present) {
      map['custom_tag_label'] = Variable<String>(customTagLabel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdVia.present) {
      map['created_via'] = Variable<String>(
        $LogEntryRowsTable.$convertercreatedVia.toSql(createdVia.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogEntryRowsCompanion(')
          ..write('logId: $logId, ')
          ..write('userId: $userId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('costSnapshot: $costSnapshot, ')
          ..write('currencySnapshot: $currencySnapshot, ')
          ..write('triggerTag: $triggerTag, ')
          ..write('customTagLabel: $customTagLabel, ')
          ..write('note: $note, ')
          ..write('createdVia: $createdVia, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$LogEntryInsertable implements Insertable<LogEntry> {
  LogEntry _object;
  _$LogEntryInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return LogEntryRowsCompanion(
      logId: Value(_object.logId),
      userId: Value(_object.userId),
      occurredAt: Value(_object.occurredAt),
      loggedAt: Value(_object.loggedAt),
      costSnapshot: Value(_object.costSnapshot),
      currencySnapshot: Value(_object.currencySnapshot),
      triggerTag: Value(_object.triggerTag),
      customTagLabel: Value(_object.customTagLabel),
      note: Value(_object.note),
      createdVia: Value(_object.createdVia),
    ).toColumns(false);
  }
}

extension LogEntryToInsertable on LogEntry {
  _$LogEntryInsertable toInsertable() {
    return _$LogEntryInsertable(this);
  }
}

class $ProfileRowsTable extends ProfileRows
    with TableInfo<$ProfileRowsTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencySymbolMeta = const VerificationMeta(
    'currencySymbol',
  );
  @override
  late final GeneratedColumn<String> currencySymbol = GeneratedColumn<String>(
    'currency_symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packPriceMeta = const VerificationMeta(
    'packPrice',
  );
  @override
  late final GeneratedColumn<double> packPrice = GeneratedColumn<double>(
    'pack_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cigarettesPerPackMeta = const VerificationMeta(
    'cigarettesPerPack',
  );
  @override
  late final GeneratedColumn<int> cigarettesPerPack = GeneratedColumn<int>(
    'cigarettes_per_pack',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Personality, String> personality =
      GeneratedColumn<String>(
        'personality',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Personality>($ProfileRowsTable.$converterpersonality);
  @override
  late final GeneratedColumnWithTypeConverter<RoastIntensity, String>
  roastIntensity = GeneratedColumn<String>(
    'roast_intensity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RoastIntensity>($ProfileRowsTable.$converterroastIntensity);
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onboardedMeta = const VerificationMeta(
    'onboarded',
  );
  @override
  late final GeneratedColumn<bool> onboarded = GeneratedColumn<bool>(
    'onboarded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pricedPerPackMeta = const VerificationMeta(
    'pricedPerPack',
  );
  @override
  late final GeneratedColumn<bool> pricedPerPack = GeneratedColumn<bool>(
    'priced_per_pack',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("priced_per_pack" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currencyCode,
    currencySymbol,
    packPrice,
    cigarettesPerPack,
    personality,
    roastIntensity,
    timezone,
    createdAt,
    onboarded,
    pricedPerPack,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('currency_symbol')) {
      context.handle(
        _currencySymbolMeta,
        currencySymbol.isAcceptableOrUnknown(
          data['currency_symbol']!,
          _currencySymbolMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencySymbolMeta);
    }
    if (data.containsKey('pack_price')) {
      context.handle(
        _packPriceMeta,
        packPrice.isAcceptableOrUnknown(data['pack_price']!, _packPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_packPriceMeta);
    }
    if (data.containsKey('cigarettes_per_pack')) {
      context.handle(
        _cigarettesPerPackMeta,
        cigarettesPerPack.isAcceptableOrUnknown(
          data['cigarettes_per_pack']!,
          _cigarettesPerPackMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cigarettesPerPackMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('onboarded')) {
      context.handle(
        _onboardedMeta,
        onboarded.isAcceptableOrUnknown(data['onboarded']!, _onboardedMeta),
      );
    }
    if (data.containsKey('priced_per_pack')) {
      context.handle(
        _pricedPerPackMeta,
        pricedPerPack.isAcceptableOrUnknown(
          data['priced_per_pack']!,
          _pricedPerPackMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      currencyCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}currency_code'],
          )!,
      currencySymbol:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}currency_symbol'],
          )!,
      packPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}pack_price'],
          )!,
      cigarettesPerPack:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}cigarettes_per_pack'],
          )!,
      pricedPerPack:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}priced_per_pack'],
          )!,
      personality: $ProfileRowsTable.$converterpersonality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}personality'],
        )!,
      ),
      roastIntensity: $ProfileRowsTable.$converterroastIntensity.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}roast_intensity'],
        )!,
      ),
      timezone:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}timezone'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      onboarded:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}onboarded'],
          )!,
    );
  }

  @override
  $ProfileRowsTable createAlias(String alias) {
    return $ProfileRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Personality, String, String> $converterpersonality =
      const EnumNameConverter<Personality>(Personality.values);
  static JsonTypeConverter2<RoastIntensity, String, String>
  $converterroastIntensity = const EnumNameConverter<RoastIntensity>(
    RoastIntensity.values,
  );
}

class ProfileRowsCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<String> currencyCode;
  final Value<String> currencySymbol;
  final Value<double> packPrice;
  final Value<int> cigarettesPerPack;
  final Value<Personality> personality;
  final Value<RoastIntensity> roastIntensity;
  final Value<String> timezone;
  final Value<DateTime> createdAt;
  final Value<bool> onboarded;
  final Value<bool> pricedPerPack;
  const ProfileRowsCompanion({
    this.id = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.packPrice = const Value.absent(),
    this.cigarettesPerPack = const Value.absent(),
    this.personality = const Value.absent(),
    this.roastIntensity = const Value.absent(),
    this.timezone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.onboarded = const Value.absent(),
    this.pricedPerPack = const Value.absent(),
  });
  ProfileRowsCompanion.insert({
    this.id = const Value.absent(),
    required String currencyCode,
    required String currencySymbol,
    required double packPrice,
    required int cigarettesPerPack,
    required Personality personality,
    required RoastIntensity roastIntensity,
    required String timezone,
    required DateTime createdAt,
    this.onboarded = const Value.absent(),
    this.pricedPerPack = const Value.absent(),
  }) : currencyCode = Value(currencyCode),
       currencySymbol = Value(currencySymbol),
       packPrice = Value(packPrice),
       cigarettesPerPack = Value(cigarettesPerPack),
       personality = Value(personality),
       roastIntensity = Value(roastIntensity),
       timezone = Value(timezone),
       createdAt = Value(createdAt);
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<String>? currencyCode,
    Expression<String>? currencySymbol,
    Expression<double>? packPrice,
    Expression<int>? cigarettesPerPack,
    Expression<String>? personality,
    Expression<String>? roastIntensity,
    Expression<String>? timezone,
    Expression<DateTime>? createdAt,
    Expression<bool>? onboarded,
    Expression<bool>? pricedPerPack,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (currencySymbol != null) 'currency_symbol': currencySymbol,
      if (packPrice != null) 'pack_price': packPrice,
      if (cigarettesPerPack != null) 'cigarettes_per_pack': cigarettesPerPack,
      if (personality != null) 'personality': personality,
      if (roastIntensity != null) 'roast_intensity': roastIntensity,
      if (timezone != null) 'timezone': timezone,
      if (createdAt != null) 'created_at': createdAt,
      if (onboarded != null) 'onboarded': onboarded,
      if (pricedPerPack != null) 'priced_per_pack': pricedPerPack,
    });
  }

  ProfileRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? currencyCode,
    Value<String>? currencySymbol,
    Value<double>? packPrice,
    Value<int>? cigarettesPerPack,
    Value<Personality>? personality,
    Value<RoastIntensity>? roastIntensity,
    Value<String>? timezone,
    Value<DateTime>? createdAt,
    Value<bool>? onboarded,
    Value<bool>? pricedPerPack,
  }) {
    return ProfileRowsCompanion(
      id: id ?? this.id,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      packPrice: packPrice ?? this.packPrice,
      cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
      personality: personality ?? this.personality,
      roastIntensity: roastIntensity ?? this.roastIntensity,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      onboarded: onboarded ?? this.onboarded,
      pricedPerPack: pricedPerPack ?? this.pricedPerPack,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (currencySymbol.present) {
      map['currency_symbol'] = Variable<String>(currencySymbol.value);
    }
    if (packPrice.present) {
      map['pack_price'] = Variable<double>(packPrice.value);
    }
    if (cigarettesPerPack.present) {
      map['cigarettes_per_pack'] = Variable<int>(cigarettesPerPack.value);
    }
    if (personality.present) {
      map['personality'] = Variable<String>(
        $ProfileRowsTable.$converterpersonality.toSql(personality.value),
      );
    }
    if (roastIntensity.present) {
      map['roast_intensity'] = Variable<String>(
        $ProfileRowsTable.$converterroastIntensity.toSql(roastIntensity.value),
      );
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (onboarded.present) {
      map['onboarded'] = Variable<bool>(onboarded.value);
    }
    if (pricedPerPack.present) {
      map['priced_per_pack'] = Variable<bool>(pricedPerPack.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRowsCompanion(')
          ..write('id: $id, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('packPrice: $packPrice, ')
          ..write('cigarettesPerPack: $cigarettesPerPack, ')
          ..write('personality: $personality, ')
          ..write('roastIntensity: $roastIntensity, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt, ')
          ..write('onboarded: $onboarded, ')
          ..write('pricedPerPack: $pricedPerPack')
          ..write(')'))
        .toString();
  }
}

class _$UserProfileInsertable implements Insertable<UserProfile> {
  UserProfile _object;
  _$UserProfileInsertable(this._object);
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    return ProfileRowsCompanion(
      currencyCode: Value(_object.currencyCode),
      currencySymbol: Value(_object.currencySymbol),
      packPrice: Value(_object.packPrice),
      cigarettesPerPack: Value(_object.cigarettesPerPack),
      personality: Value(_object.personality),
      roastIntensity: Value(_object.roastIntensity),
      timezone: Value(_object.timezone),
      createdAt: Value(_object.createdAt),
      onboarded: Value(_object.onboarded),
      pricedPerPack: Value(_object.pricedPerPack),
    ).toColumns(false);
  }
}

extension UserProfileToInsertable on UserProfile {
  _$UserProfileInsertable toInsertable() {
    return _$UserProfileInsertable(this);
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $LogEntryRowsTable logEntryRows = $LogEntryRowsTable(this);
  late final $ProfileRowsTable profileRows = $ProfileRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    logEntryRows,
    profileRows,
  ];
}
