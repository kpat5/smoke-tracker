// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LogEntryRowsTable extends LogEntryRows
    with TableInfo<$LogEntryRowsTable, LogEntryRow> {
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
  static const VerificationMeta _triggerTagMeta = const VerificationMeta(
    'triggerTag',
  );
  @override
  late final GeneratedColumn<String> triggerTag = GeneratedColumn<String>(
    'trigger_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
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
  static const VerificationMeta _createdViaMeta = const VerificationMeta(
    'createdVia',
  );
  @override
  late final GeneratedColumn<String> createdVia = GeneratedColumn<String>(
    'created_via',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('quick'),
  );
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
    Insertable<LogEntryRow> instance, {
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
    if (data.containsKey('trigger_tag')) {
      context.handle(
        _triggerTagMeta,
        triggerTag.isAcceptableOrUnknown(data['trigger_tag']!, _triggerTagMeta),
      );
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
    if (data.containsKey('created_via')) {
      context.handle(
        _createdViaMeta,
        createdVia.isAcceptableOrUnknown(data['created_via']!, _createdViaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {logId};
  @override
  LogEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogEntryRow(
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
      triggerTag:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}trigger_tag'],
          )!,
      customTagLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_tag_label'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdVia:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}created_via'],
          )!,
    );
  }

  @override
  $LogEntryRowsTable createAlias(String alias) {
    return $LogEntryRowsTable(attachedDatabase, alias);
  }
}

class LogEntryRow extends DataClass implements Insertable<LogEntryRow> {
  final String logId;
  final String userId;
  final DateTime occurredAt;
  final DateTime loggedAt;
  final double costSnapshot;
  final String currencySnapshot;
  final String triggerTag;
  final String? customTagLabel;
  final String? note;
  final String createdVia;
  const LogEntryRow({
    required this.logId,
    required this.userId,
    required this.occurredAt,
    required this.loggedAt,
    required this.costSnapshot,
    required this.currencySnapshot,
    required this.triggerTag,
    this.customTagLabel,
    this.note,
    required this.createdVia,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['log_id'] = Variable<String>(logId);
    map['user_id'] = Variable<String>(userId);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    map['cost_snapshot'] = Variable<double>(costSnapshot);
    map['currency_snapshot'] = Variable<String>(currencySnapshot);
    map['trigger_tag'] = Variable<String>(triggerTag);
    if (!nullToAbsent || customTagLabel != null) {
      map['custom_tag_label'] = Variable<String>(customTagLabel);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_via'] = Variable<String>(createdVia);
    return map;
  }

  LogEntryRowsCompanion toCompanion(bool nullToAbsent) {
    return LogEntryRowsCompanion(
      logId: Value(logId),
      userId: Value(userId),
      occurredAt: Value(occurredAt),
      loggedAt: Value(loggedAt),
      costSnapshot: Value(costSnapshot),
      currencySnapshot: Value(currencySnapshot),
      triggerTag: Value(triggerTag),
      customTagLabel:
          customTagLabel == null && nullToAbsent
              ? const Value.absent()
              : Value(customTagLabel),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdVia: Value(createdVia),
    );
  }

  factory LogEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogEntryRow(
      logId: serializer.fromJson<String>(json['logId']),
      userId: serializer.fromJson<String>(json['userId']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      costSnapshot: serializer.fromJson<double>(json['costSnapshot']),
      currencySnapshot: serializer.fromJson<String>(json['currencySnapshot']),
      triggerTag: serializer.fromJson<String>(json['triggerTag']),
      customTagLabel: serializer.fromJson<String?>(json['customTagLabel']),
      note: serializer.fromJson<String?>(json['note']),
      createdVia: serializer.fromJson<String>(json['createdVia']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'logId': serializer.toJson<String>(logId),
      'userId': serializer.toJson<String>(userId),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'costSnapshot': serializer.toJson<double>(costSnapshot),
      'currencySnapshot': serializer.toJson<String>(currencySnapshot),
      'triggerTag': serializer.toJson<String>(triggerTag),
      'customTagLabel': serializer.toJson<String?>(customTagLabel),
      'note': serializer.toJson<String?>(note),
      'createdVia': serializer.toJson<String>(createdVia),
    };
  }

  LogEntryRow copyWith({
    String? logId,
    String? userId,
    DateTime? occurredAt,
    DateTime? loggedAt,
    double? costSnapshot,
    String? currencySnapshot,
    String? triggerTag,
    Value<String?> customTagLabel = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? createdVia,
  }) => LogEntryRow(
    logId: logId ?? this.logId,
    userId: userId ?? this.userId,
    occurredAt: occurredAt ?? this.occurredAt,
    loggedAt: loggedAt ?? this.loggedAt,
    costSnapshot: costSnapshot ?? this.costSnapshot,
    currencySnapshot: currencySnapshot ?? this.currencySnapshot,
    triggerTag: triggerTag ?? this.triggerTag,
    customTagLabel:
        customTagLabel.present ? customTagLabel.value : this.customTagLabel,
    note: note.present ? note.value : this.note,
    createdVia: createdVia ?? this.createdVia,
  );
  LogEntryRow copyWithCompanion(LogEntryRowsCompanion data) {
    return LogEntryRow(
      logId: data.logId.present ? data.logId.value : this.logId,
      userId: data.userId.present ? data.userId.value : this.userId,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      costSnapshot:
          data.costSnapshot.present
              ? data.costSnapshot.value
              : this.costSnapshot,
      currencySnapshot:
          data.currencySnapshot.present
              ? data.currencySnapshot.value
              : this.currencySnapshot,
      triggerTag:
          data.triggerTag.present ? data.triggerTag.value : this.triggerTag,
      customTagLabel:
          data.customTagLabel.present
              ? data.customTagLabel.value
              : this.customTagLabel,
      note: data.note.present ? data.note.value : this.note,
      createdVia:
          data.createdVia.present ? data.createdVia.value : this.createdVia,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogEntryRow(')
          ..write('logId: $logId, ')
          ..write('userId: $userId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('costSnapshot: $costSnapshot, ')
          ..write('currencySnapshot: $currencySnapshot, ')
          ..write('triggerTag: $triggerTag, ')
          ..write('customTagLabel: $customTagLabel, ')
          ..write('note: $note, ')
          ..write('createdVia: $createdVia')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogEntryRow &&
          other.logId == this.logId &&
          other.userId == this.userId &&
          other.occurredAt == this.occurredAt &&
          other.loggedAt == this.loggedAt &&
          other.costSnapshot == this.costSnapshot &&
          other.currencySnapshot == this.currencySnapshot &&
          other.triggerTag == this.triggerTag &&
          other.customTagLabel == this.customTagLabel &&
          other.note == this.note &&
          other.createdVia == this.createdVia);
}

class LogEntryRowsCompanion extends UpdateCompanion<LogEntryRow> {
  final Value<String> logId;
  final Value<String> userId;
  final Value<DateTime> occurredAt;
  final Value<DateTime> loggedAt;
  final Value<double> costSnapshot;
  final Value<String> currencySnapshot;
  final Value<String> triggerTag;
  final Value<String?> customTagLabel;
  final Value<String?> note;
  final Value<String> createdVia;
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
  static Insertable<LogEntryRow> custom({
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
    Value<String>? triggerTag,
    Value<String?>? customTagLabel,
    Value<String?>? note,
    Value<String>? createdVia,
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
      map['trigger_tag'] = Variable<String>(triggerTag.value);
    }
    if (customTagLabel.present) {
      map['custom_tag_label'] = Variable<String>(customTagLabel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdVia.present) {
      map['created_via'] = Variable<String>(createdVia.value);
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

class $ProfileRowsTable extends ProfileRows
    with TableInfo<$ProfileRowsTable, ProfileRow> {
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
  static const VerificationMeta _personalityMeta = const VerificationMeta(
    'personality',
  );
  @override
  late final GeneratedColumn<String> personality = GeneratedColumn<String>(
    'personality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roastIntensityMeta = const VerificationMeta(
    'roastIntensity',
  );
  @override
  late final GeneratedColumn<String> roastIntensity = GeneratedColumn<String>(
    'roast_intensity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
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
    if (data.containsKey('personality')) {
      context.handle(
        _personalityMeta,
        personality.isAcceptableOrUnknown(
          data['personality']!,
          _personalityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personalityMeta);
    }
    if (data.containsKey('roast_intensity')) {
      context.handle(
        _roastIntensityMeta,
        roastIntensity.isAcceptableOrUnknown(
          data['roast_intensity']!,
          _roastIntensityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_roastIntensityMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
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
      personality:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}personality'],
          )!,
      roastIntensity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}roast_intensity'],
          )!,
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
    );
  }

  @override
  $ProfileRowsTable createAlias(String alias) {
    return $ProfileRowsTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final int id;
  final String currencyCode;
  final String currencySymbol;
  final double packPrice;
  final int cigarettesPerPack;
  final String personality;
  final String roastIntensity;
  final String timezone;
  final DateTime createdAt;
  const ProfileRow({
    required this.id,
    required this.currencyCode,
    required this.currencySymbol,
    required this.packPrice,
    required this.cigarettesPerPack,
    required this.personality,
    required this.roastIntensity,
    required this.timezone,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['currency_code'] = Variable<String>(currencyCode);
    map['currency_symbol'] = Variable<String>(currencySymbol);
    map['pack_price'] = Variable<double>(packPrice);
    map['cigarettes_per_pack'] = Variable<int>(cigarettesPerPack);
    map['personality'] = Variable<String>(personality);
    map['roast_intensity'] = Variable<String>(roastIntensity);
    map['timezone'] = Variable<String>(timezone);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfileRowsCompanion toCompanion(bool nullToAbsent) {
    return ProfileRowsCompanion(
      id: Value(id),
      currencyCode: Value(currencyCode),
      currencySymbol: Value(currencySymbol),
      packPrice: Value(packPrice),
      cigarettesPerPack: Value(cigarettesPerPack),
      personality: Value(personality),
      roastIntensity: Value(roastIntensity),
      timezone: Value(timezone),
      createdAt: Value(createdAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<int>(json['id']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      currencySymbol: serializer.fromJson<String>(json['currencySymbol']),
      packPrice: serializer.fromJson<double>(json['packPrice']),
      cigarettesPerPack: serializer.fromJson<int>(json['cigarettesPerPack']),
      personality: serializer.fromJson<String>(json['personality']),
      roastIntensity: serializer.fromJson<String>(json['roastIntensity']),
      timezone: serializer.fromJson<String>(json['timezone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'currencySymbol': serializer.toJson<String>(currencySymbol),
      'packPrice': serializer.toJson<double>(packPrice),
      'cigarettesPerPack': serializer.toJson<int>(cigarettesPerPack),
      'personality': serializer.toJson<String>(personality),
      'roastIntensity': serializer.toJson<String>(roastIntensity),
      'timezone': serializer.toJson<String>(timezone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProfileRow copyWith({
    int? id,
    String? currencyCode,
    String? currencySymbol,
    double? packPrice,
    int? cigarettesPerPack,
    String? personality,
    String? roastIntensity,
    String? timezone,
    DateTime? createdAt,
  }) => ProfileRow(
    id: id ?? this.id,
    currencyCode: currencyCode ?? this.currencyCode,
    currencySymbol: currencySymbol ?? this.currencySymbol,
    packPrice: packPrice ?? this.packPrice,
    cigarettesPerPack: cigarettesPerPack ?? this.cigarettesPerPack,
    personality: personality ?? this.personality,
    roastIntensity: roastIntensity ?? this.roastIntensity,
    timezone: timezone ?? this.timezone,
    createdAt: createdAt ?? this.createdAt,
  );
  ProfileRow copyWithCompanion(ProfileRowsCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      currencyCode:
          data.currencyCode.present
              ? data.currencyCode.value
              : this.currencyCode,
      currencySymbol:
          data.currencySymbol.present
              ? data.currencySymbol.value
              : this.currencySymbol,
      packPrice: data.packPrice.present ? data.packPrice.value : this.packPrice,
      cigarettesPerPack:
          data.cigarettesPerPack.present
              ? data.cigarettesPerPack.value
              : this.cigarettesPerPack,
      personality:
          data.personality.present ? data.personality.value : this.personality,
      roastIntensity:
          data.roastIntensity.present
              ? data.roastIntensity.value
              : this.roastIntensity,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('packPrice: $packPrice, ')
          ..write('cigarettesPerPack: $cigarettesPerPack, ')
          ..write('personality: $personality, ')
          ..write('roastIntensity: $roastIntensity, ')
          ..write('timezone: $timezone, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currencyCode,
    currencySymbol,
    packPrice,
    cigarettesPerPack,
    personality,
    roastIntensity,
    timezone,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.currencyCode == this.currencyCode &&
          other.currencySymbol == this.currencySymbol &&
          other.packPrice == this.packPrice &&
          other.cigarettesPerPack == this.cigarettesPerPack &&
          other.personality == this.personality &&
          other.roastIntensity == this.roastIntensity &&
          other.timezone == this.timezone &&
          other.createdAt == this.createdAt);
}

class ProfileRowsCompanion extends UpdateCompanion<ProfileRow> {
  final Value<int> id;
  final Value<String> currencyCode;
  final Value<String> currencySymbol;
  final Value<double> packPrice;
  final Value<int> cigarettesPerPack;
  final Value<String> personality;
  final Value<String> roastIntensity;
  final Value<String> timezone;
  final Value<DateTime> createdAt;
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
  });
  ProfileRowsCompanion.insert({
    this.id = const Value.absent(),
    required String currencyCode,
    required String currencySymbol,
    required double packPrice,
    required int cigarettesPerPack,
    required String personality,
    required String roastIntensity,
    required String timezone,
    required DateTime createdAt,
  }) : currencyCode = Value(currencyCode),
       currencySymbol = Value(currencySymbol),
       packPrice = Value(packPrice),
       cigarettesPerPack = Value(cigarettesPerPack),
       personality = Value(personality),
       roastIntensity = Value(roastIntensity),
       timezone = Value(timezone),
       createdAt = Value(createdAt);
  static Insertable<ProfileRow> custom({
    Expression<int>? id,
    Expression<String>? currencyCode,
    Expression<String>? currencySymbol,
    Expression<double>? packPrice,
    Expression<int>? cigarettesPerPack,
    Expression<String>? personality,
    Expression<String>? roastIntensity,
    Expression<String>? timezone,
    Expression<DateTime>? createdAt,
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
    });
  }

  ProfileRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? currencyCode,
    Value<String>? currencySymbol,
    Value<double>? packPrice,
    Value<int>? cigarettesPerPack,
    Value<String>? personality,
    Value<String>? roastIntensity,
    Value<String>? timezone,
    Value<DateTime>? createdAt,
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
      map['personality'] = Variable<String>(personality.value);
    }
    if (roastIntensity.present) {
      map['roast_intensity'] = Variable<String>(roastIntensity.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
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

typedef $$LogEntryRowsTableCreateCompanionBuilder =
    LogEntryRowsCompanion Function({
      required String logId,
      required String userId,
      required DateTime occurredAt,
      required DateTime loggedAt,
      required double costSnapshot,
      required String currencySnapshot,
      Value<String> triggerTag,
      Value<String?> customTagLabel,
      Value<String?> note,
      Value<String> createdVia,
      Value<int> rowid,
    });
typedef $$LogEntryRowsTableUpdateCompanionBuilder =
    LogEntryRowsCompanion Function({
      Value<String> logId,
      Value<String> userId,
      Value<DateTime> occurredAt,
      Value<DateTime> loggedAt,
      Value<double> costSnapshot,
      Value<String> currencySnapshot,
      Value<String> triggerTag,
      Value<String?> customTagLabel,
      Value<String?> note,
      Value<String> createdVia,
      Value<int> rowid,
    });

class $$LogEntryRowsTableFilterComposer
    extends Composer<_$AppDatabase, $LogEntryRowsTable> {
  $$LogEntryRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costSnapshot => $composableBuilder(
    column: $table.costSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencySnapshot => $composableBuilder(
    column: $table.currencySnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customTagLabel => $composableBuilder(
    column: $table.customTagLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdVia => $composableBuilder(
    column: $table.createdVia,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LogEntryRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $LogEntryRowsTable> {
  $$LogEntryRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get logId => $composableBuilder(
    column: $table.logId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costSnapshot => $composableBuilder(
    column: $table.costSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencySnapshot => $composableBuilder(
    column: $table.currencySnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTagLabel => $composableBuilder(
    column: $table.customTagLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdVia => $composableBuilder(
    column: $table.createdVia,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LogEntryRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogEntryRowsTable> {
  $$LogEntryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get logId =>
      $composableBuilder(column: $table.logId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<double> get costSnapshot => $composableBuilder(
    column: $table.costSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencySnapshot => $composableBuilder(
    column: $table.currencySnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerTag => $composableBuilder(
    column: $table.triggerTag,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customTagLabel => $composableBuilder(
    column: $table.customTagLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdVia => $composableBuilder(
    column: $table.createdVia,
    builder: (column) => column,
  );
}

class $$LogEntryRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogEntryRowsTable,
          LogEntryRow,
          $$LogEntryRowsTableFilterComposer,
          $$LogEntryRowsTableOrderingComposer,
          $$LogEntryRowsTableAnnotationComposer,
          $$LogEntryRowsTableCreateCompanionBuilder,
          $$LogEntryRowsTableUpdateCompanionBuilder,
          (
            LogEntryRow,
            BaseReferences<_$AppDatabase, $LogEntryRowsTable, LogEntryRow>,
          ),
          LogEntryRow,
          PrefetchHooks Function()
        > {
  $$LogEntryRowsTableTableManager(_$AppDatabase db, $LogEntryRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$LogEntryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$LogEntryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$LogEntryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> logId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<double> costSnapshot = const Value.absent(),
                Value<String> currencySnapshot = const Value.absent(),
                Value<String> triggerTag = const Value.absent(),
                Value<String?> customTagLabel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> createdVia = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogEntryRowsCompanion(
                logId: logId,
                userId: userId,
                occurredAt: occurredAt,
                loggedAt: loggedAt,
                costSnapshot: costSnapshot,
                currencySnapshot: currencySnapshot,
                triggerTag: triggerTag,
                customTagLabel: customTagLabel,
                note: note,
                createdVia: createdVia,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String logId,
                required String userId,
                required DateTime occurredAt,
                required DateTime loggedAt,
                required double costSnapshot,
                required String currencySnapshot,
                Value<String> triggerTag = const Value.absent(),
                Value<String?> customTagLabel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> createdVia = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogEntryRowsCompanion.insert(
                logId: logId,
                userId: userId,
                occurredAt: occurredAt,
                loggedAt: loggedAt,
                costSnapshot: costSnapshot,
                currencySnapshot: currencySnapshot,
                triggerTag: triggerTag,
                customTagLabel: customTagLabel,
                note: note,
                createdVia: createdVia,
                rowid: rowid,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LogEntryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogEntryRowsTable,
      LogEntryRow,
      $$LogEntryRowsTableFilterComposer,
      $$LogEntryRowsTableOrderingComposer,
      $$LogEntryRowsTableAnnotationComposer,
      $$LogEntryRowsTableCreateCompanionBuilder,
      $$LogEntryRowsTableUpdateCompanionBuilder,
      (
        LogEntryRow,
        BaseReferences<_$AppDatabase, $LogEntryRowsTable, LogEntryRow>,
      ),
      LogEntryRow,
      PrefetchHooks Function()
    >;
typedef $$ProfileRowsTableCreateCompanionBuilder =
    ProfileRowsCompanion Function({
      Value<int> id,
      required String currencyCode,
      required String currencySymbol,
      required double packPrice,
      required int cigarettesPerPack,
      required String personality,
      required String roastIntensity,
      required String timezone,
      required DateTime createdAt,
    });
typedef $$ProfileRowsTableUpdateCompanionBuilder =
    ProfileRowsCompanion Function({
      Value<int> id,
      Value<String> currencyCode,
      Value<String> currencySymbol,
      Value<double> packPrice,
      Value<int> cigarettesPerPack,
      Value<String> personality,
      Value<String> roastIntensity,
      Value<String> timezone,
      Value<DateTime> createdAt,
    });

class $$ProfileRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableFilterComposer({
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

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get packPrice => $composableBuilder(
    column: $table.packPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cigarettesPerPack => $composableBuilder(
    column: $table.cigarettesPerPack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roastIntensity => $composableBuilder(
    column: $table.roastIntensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfileRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableOrderingComposer({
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

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get packPrice => $composableBuilder(
    column: $table.packPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cigarettesPerPack => $composableBuilder(
    column: $table.cigarettesPerPack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roastIntensity => $composableBuilder(
    column: $table.roastIntensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfileRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => column,
  );

  GeneratedColumn<double> get packPrice =>
      $composableBuilder(column: $table.packPrice, builder: (column) => column);

  GeneratedColumn<int> get cigarettesPerPack => $composableBuilder(
    column: $table.cigarettesPerPack,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roastIntensity => $composableBuilder(
    column: $table.roastIntensity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProfileRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfileRowsTable,
          ProfileRow,
          $$ProfileRowsTableFilterComposer,
          $$ProfileRowsTableOrderingComposer,
          $$ProfileRowsTableAnnotationComposer,
          $$ProfileRowsTableCreateCompanionBuilder,
          $$ProfileRowsTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfileRowsTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfileRowsTableTableManager(_$AppDatabase db, $ProfileRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProfileRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ProfileRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$ProfileRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<String> currencySymbol = const Value.absent(),
                Value<double> packPrice = const Value.absent(),
                Value<int> cigarettesPerPack = const Value.absent(),
                Value<String> personality = const Value.absent(),
                Value<String> roastIntensity = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfileRowsCompanion(
                id: id,
                currencyCode: currencyCode,
                currencySymbol: currencySymbol,
                packPrice: packPrice,
                cigarettesPerPack: cigarettesPerPack,
                personality: personality,
                roastIntensity: roastIntensity,
                timezone: timezone,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String currencyCode,
                required String currencySymbol,
                required double packPrice,
                required int cigarettesPerPack,
                required String personality,
                required String roastIntensity,
                required String timezone,
                required DateTime createdAt,
              }) => ProfileRowsCompanion.insert(
                id: id,
                currencyCode: currencyCode,
                currencySymbol: currencySymbol,
                packPrice: packPrice,
                cigarettesPerPack: cigarettesPerPack,
                personality: personality,
                roastIntensity: roastIntensity,
                timezone: timezone,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfileRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfileRowsTable,
      ProfileRow,
      $$ProfileRowsTableFilterComposer,
      $$ProfileRowsTableOrderingComposer,
      $$ProfileRowsTableAnnotationComposer,
      $$ProfileRowsTableCreateCompanionBuilder,
      $$ProfileRowsTableUpdateCompanionBuilder,
      (
        ProfileRow,
        BaseReferences<_$AppDatabase, $ProfileRowsTable, ProfileRow>,
      ),
      ProfileRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LogEntryRowsTableTableManager get logEntryRows =>
      $$LogEntryRowsTableTableManager(_db, _db.logEntryRows);
  $$ProfileRowsTableTableManager get profileRows =>
      $$ProfileRowsTableTableManager(_db, _db.profileRows);
}
