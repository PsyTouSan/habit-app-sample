// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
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
  @override
  List<GeneratedColumn> get $columns => [id, timezone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final int id;
  final String timezone;
  const UserRow({required this.id, required this.timezone});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timezone'] = Variable<String>(timezone);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(id: Value(id), timezone: Value(timezone));
  }

  factory UserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<int>(json['id']),
      timezone: serializer.fromJson<String>(json['timezone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timezone': serializer.toJson<String>(timezone),
    };
  }

  UserRow copyWith({int? id, String? timezone}) =>
      UserRow(id: id ?? this.id, timezone: timezone ?? this.timezone);
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('timezone: $timezone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timezone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.timezone == this.timezone);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<int> id;
  final Value<String> timezone;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.timezone = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String timezone,
  }) : timezone = Value(timezone);
  static Insertable<UserRow> custom({
    Expression<int>? id,
    Expression<String>? timezone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timezone != null) 'timezone': timezone,
    });
  }

  UsersCompanion copyWith({Value<int>? id, Value<String>? timezone}) {
    return UsersCompanion(
      id: id ?? this.id,
      timezone: timezone ?? this.timezone,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('timezone: $timezone')
          ..write(')'))
        .toString();
  }
}

class $MainTargetsTable extends MainTargets
    with TableInfo<$MainTargetsTable, MainTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MainTargetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _visionMeta = const VerificationMeta('vision');
  @override
  late final GeneratedColumn<String> vision = GeneratedColumn<String>(
    'vision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, vision, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'main_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MainTargetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vision')) {
      context.handle(
        _visionMeta,
        vision.isAcceptableOrUnknown(data['vision']!, _visionMeta),
      );
    } else if (isInserting) {
      context.missing(_visionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MainTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MainTargetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      vision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vision'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $MainTargetsTable createAlias(String alias) {
    return $MainTargetsTable(attachedDatabase, alias);
  }
}

class MainTargetRow extends DataClass implements Insertable<MainTargetRow> {
  final int id;
  final int userId;
  final String vision;
  final String status;
  const MainTargetRow({
    required this.id,
    required this.userId,
    required this.vision,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['vision'] = Variable<String>(vision);
    map['status'] = Variable<String>(status);
    return map;
  }

  MainTargetsCompanion toCompanion(bool nullToAbsent) {
    return MainTargetsCompanion(
      id: Value(id),
      userId: Value(userId),
      vision: Value(vision),
      status: Value(status),
    );
  }

  factory MainTargetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MainTargetRow(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      vision: serializer.fromJson<String>(json['vision']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'vision': serializer.toJson<String>(vision),
      'status': serializer.toJson<String>(status),
    };
  }

  MainTargetRow copyWith({
    int? id,
    int? userId,
    String? vision,
    String? status,
  }) => MainTargetRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    vision: vision ?? this.vision,
    status: status ?? this.status,
  );
  MainTargetRow copyWithCompanion(MainTargetsCompanion data) {
    return MainTargetRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      vision: data.vision.present ? data.vision.value : this.vision,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MainTargetRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vision: $vision, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, vision, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MainTargetRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.vision == this.vision &&
          other.status == this.status);
}

class MainTargetsCompanion extends UpdateCompanion<MainTargetRow> {
  final Value<int> id;
  final Value<int> userId;
  final Value<String> vision;
  final Value<String> status;
  const MainTargetsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.vision = const Value.absent(),
    this.status = const Value.absent(),
  });
  MainTargetsCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required String vision,
    required String status,
  }) : userId = Value(userId),
       vision = Value(vision),
       status = Value(status);
  static Insertable<MainTargetRow> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? vision,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (vision != null) 'vision': vision,
      if (status != null) 'status': status,
    });
  }

  MainTargetsCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<String>? vision,
    Value<String>? status,
  }) {
    return MainTargetsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vision: vision ?? this.vision,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (vision.present) {
      map['vision'] = Variable<String>(vision.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MainTargetsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vision: $vision, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $SubTargetsTable extends SubTargets
    with TableInfo<$SubTargetsTable, SubTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubTargetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mainTargetIdMeta = const VerificationMeta(
    'mainTargetId',
  );
  @override
  late final GeneratedColumn<int> mainTargetId = GeneratedColumn<int>(
    'main_target_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES main_targets (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _visionMeta = const VerificationMeta('vision');
  @override
  late final GeneratedColumn<String> vision = GeneratedColumn<String>(
    'vision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalConsecutiveCountMeta =
      const VerificationMeta('goalConsecutiveCount');
  @override
  late final GeneratedColumn<int> goalConsecutiveCount = GeneratedColumn<int>(
    'goal_consecutive_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mainTargetId,
    vision,
    goalConsecutiveCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sub_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubTargetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('main_target_id')) {
      context.handle(
        _mainTargetIdMeta,
        mainTargetId.isAcceptableOrUnknown(
          data['main_target_id']!,
          _mainTargetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainTargetIdMeta);
    }
    if (data.containsKey('vision')) {
      context.handle(
        _visionMeta,
        vision.isAcceptableOrUnknown(data['vision']!, _visionMeta),
      );
    }
    if (data.containsKey('goal_consecutive_count')) {
      context.handle(
        _goalConsecutiveCountMeta,
        goalConsecutiveCount.isAcceptableOrUnknown(
          data['goal_consecutive_count']!,
          _goalConsecutiveCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_goalConsecutiveCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubTargetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mainTargetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_target_id'],
      )!,
      vision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vision'],
      ),
      goalConsecutiveCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_consecutive_count'],
      )!,
    );
  }

  @override
  $SubTargetsTable createAlias(String alias) {
    return $SubTargetsTable(attachedDatabase, alias);
  }
}

class SubTargetRow extends DataClass implements Insertable<SubTargetRow> {
  final int id;
  final int mainTargetId;
  final String? vision;
  final int goalConsecutiveCount;
  const SubTargetRow({
    required this.id,
    required this.mainTargetId,
    this.vision,
    required this.goalConsecutiveCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['main_target_id'] = Variable<int>(mainTargetId);
    if (!nullToAbsent || vision != null) {
      map['vision'] = Variable<String>(vision);
    }
    map['goal_consecutive_count'] = Variable<int>(goalConsecutiveCount);
    return map;
  }

  SubTargetsCompanion toCompanion(bool nullToAbsent) {
    return SubTargetsCompanion(
      id: Value(id),
      mainTargetId: Value(mainTargetId),
      vision: vision == null && nullToAbsent
          ? const Value.absent()
          : Value(vision),
      goalConsecutiveCount: Value(goalConsecutiveCount),
    );
  }

  factory SubTargetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubTargetRow(
      id: serializer.fromJson<int>(json['id']),
      mainTargetId: serializer.fromJson<int>(json['mainTargetId']),
      vision: serializer.fromJson<String?>(json['vision']),
      goalConsecutiveCount: serializer.fromJson<int>(
        json['goalConsecutiveCount'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mainTargetId': serializer.toJson<int>(mainTargetId),
      'vision': serializer.toJson<String?>(vision),
      'goalConsecutiveCount': serializer.toJson<int>(goalConsecutiveCount),
    };
  }

  SubTargetRow copyWith({
    int? id,
    int? mainTargetId,
    Value<String?> vision = const Value.absent(),
    int? goalConsecutiveCount,
  }) => SubTargetRow(
    id: id ?? this.id,
    mainTargetId: mainTargetId ?? this.mainTargetId,
    vision: vision.present ? vision.value : this.vision,
    goalConsecutiveCount: goalConsecutiveCount ?? this.goalConsecutiveCount,
  );
  SubTargetRow copyWithCompanion(SubTargetsCompanion data) {
    return SubTargetRow(
      id: data.id.present ? data.id.value : this.id,
      mainTargetId: data.mainTargetId.present
          ? data.mainTargetId.value
          : this.mainTargetId,
      vision: data.vision.present ? data.vision.value : this.vision,
      goalConsecutiveCount: data.goalConsecutiveCount.present
          ? data.goalConsecutiveCount.value
          : this.goalConsecutiveCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubTargetRow(')
          ..write('id: $id, ')
          ..write('mainTargetId: $mainTargetId, ')
          ..write('vision: $vision, ')
          ..write('goalConsecutiveCount: $goalConsecutiveCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, mainTargetId, vision, goalConsecutiveCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubTargetRow &&
          other.id == this.id &&
          other.mainTargetId == this.mainTargetId &&
          other.vision == this.vision &&
          other.goalConsecutiveCount == this.goalConsecutiveCount);
}

class SubTargetsCompanion extends UpdateCompanion<SubTargetRow> {
  final Value<int> id;
  final Value<int> mainTargetId;
  final Value<String?> vision;
  final Value<int> goalConsecutiveCount;
  const SubTargetsCompanion({
    this.id = const Value.absent(),
    this.mainTargetId = const Value.absent(),
    this.vision = const Value.absent(),
    this.goalConsecutiveCount = const Value.absent(),
  });
  SubTargetsCompanion.insert({
    this.id = const Value.absent(),
    required int mainTargetId,
    this.vision = const Value.absent(),
    required int goalConsecutiveCount,
  }) : mainTargetId = Value(mainTargetId),
       goalConsecutiveCount = Value(goalConsecutiveCount);
  static Insertable<SubTargetRow> custom({
    Expression<int>? id,
    Expression<int>? mainTargetId,
    Expression<String>? vision,
    Expression<int>? goalConsecutiveCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mainTargetId != null) 'main_target_id': mainTargetId,
      if (vision != null) 'vision': vision,
      if (goalConsecutiveCount != null)
        'goal_consecutive_count': goalConsecutiveCount,
    });
  }

  SubTargetsCompanion copyWith({
    Value<int>? id,
    Value<int>? mainTargetId,
    Value<String?>? vision,
    Value<int>? goalConsecutiveCount,
  }) {
    return SubTargetsCompanion(
      id: id ?? this.id,
      mainTargetId: mainTargetId ?? this.mainTargetId,
      vision: vision ?? this.vision,
      goalConsecutiveCount: goalConsecutiveCount ?? this.goalConsecutiveCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mainTargetId.present) {
      map['main_target_id'] = Variable<int>(mainTargetId.value);
    }
    if (vision.present) {
      map['vision'] = Variable<String>(vision.value);
    }
    if (goalConsecutiveCount.present) {
      map['goal_consecutive_count'] = Variable<int>(goalConsecutiveCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubTargetsCompanion(')
          ..write('id: $id, ')
          ..write('mainTargetId: $mainTargetId, ')
          ..write('vision: $vision, ')
          ..write('goalConsecutiveCount: $goalConsecutiveCount')
          ..write(')'))
        .toString();
  }
}

class $SectionsTable extends Sections
    with TableInfo<$SectionsTable, SectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mainTargetIdMeta = const VerificationMeta(
    'mainTargetId',
  );
  @override
  late final GeneratedColumn<int> mainTargetId = GeneratedColumn<int>(
    'main_target_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES main_targets (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationSubTargetIdMeta =
      const VerificationMeta('destinationSubTargetId');
  @override
  late final GeneratedColumn<int> destinationSubTargetId = GeneratedColumn<int>(
    'destination_sub_target_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES sub_targets (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _goalConsecutiveCountMeta =
      const VerificationMeta('goalConsecutiveCount');
  @override
  late final GeneratedColumn<int> goalConsecutiveCount = GeneratedColumn<int>(
    'goal_consecutive_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consecutiveCountMeta = const VerificationMeta(
    'consecutiveCount',
  );
  @override
  late final GeneratedColumn<int> consecutiveCount = GeneratedColumn<int>(
    'consecutive_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accumulatedMissCountMeta =
      const VerificationMeta('accumulatedMissCount');
  @override
  late final GeneratedColumn<int> accumulatedMissCount = GeneratedColumn<int>(
    'accumulated_miss_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allowedMissCountMeta = const VerificationMeta(
    'allowedMissCount',
  );
  @override
  late final GeneratedColumn<int> allowedMissCount = GeneratedColumn<int>(
    'allowed_miss_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lowestStageReliefCountMeta =
      const VerificationMeta('lowestStageReliefCount');
  @override
  late final GeneratedColumn<int> lowestStageReliefCount = GeneratedColumn<int>(
    'lowest_stage_relief_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationAchievedMeta =
      const VerificationMeta('destinationAchieved');
  @override
  late final GeneratedColumn<bool> destinationAchieved = GeneratedColumn<bool>(
    'destination_achieved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("destination_achieved" IN (0, 1))',
    ),
  );
  static const VerificationMeta _overdueFoldedThroughMeta =
      const VerificationMeta('overdueFoldedThrough');
  @override
  late final GeneratedColumn<String> overdueFoldedThrough =
      GeneratedColumn<String>(
        'overdue_folded_through',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mainTargetId,
    stage,
    destinationSubTargetId,
    goalConsecutiveCount,
    consecutiveCount,
    accumulatedMissCount,
    allowedMissCount,
    lowestStageReliefCount,
    status,
    destinationAchieved,
    overdueFoldedThrough,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<SectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('main_target_id')) {
      context.handle(
        _mainTargetIdMeta,
        mainTargetId.isAcceptableOrUnknown(
          data['main_target_id']!,
          _mainTargetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainTargetIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('destination_sub_target_id')) {
      context.handle(
        _destinationSubTargetIdMeta,
        destinationSubTargetId.isAcceptableOrUnknown(
          data['destination_sub_target_id']!,
          _destinationSubTargetIdMeta,
        ),
      );
    }
    if (data.containsKey('goal_consecutive_count')) {
      context.handle(
        _goalConsecutiveCountMeta,
        goalConsecutiveCount.isAcceptableOrUnknown(
          data['goal_consecutive_count']!,
          _goalConsecutiveCountMeta,
        ),
      );
    }
    if (data.containsKey('consecutive_count')) {
      context.handle(
        _consecutiveCountMeta,
        consecutiveCount.isAcceptableOrUnknown(
          data['consecutive_count']!,
          _consecutiveCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consecutiveCountMeta);
    }
    if (data.containsKey('accumulated_miss_count')) {
      context.handle(
        _accumulatedMissCountMeta,
        accumulatedMissCount.isAcceptableOrUnknown(
          data['accumulated_miss_count']!,
          _accumulatedMissCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accumulatedMissCountMeta);
    }
    if (data.containsKey('allowed_miss_count')) {
      context.handle(
        _allowedMissCountMeta,
        allowedMissCount.isAcceptableOrUnknown(
          data['allowed_miss_count']!,
          _allowedMissCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowedMissCountMeta);
    }
    if (data.containsKey('lowest_stage_relief_count')) {
      context.handle(
        _lowestStageReliefCountMeta,
        lowestStageReliefCount.isAcceptableOrUnknown(
          data['lowest_stage_relief_count']!,
          _lowestStageReliefCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lowestStageReliefCountMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('destination_achieved')) {
      context.handle(
        _destinationAchievedMeta,
        destinationAchieved.isAcceptableOrUnknown(
          data['destination_achieved']!,
          _destinationAchievedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationAchievedMeta);
    }
    if (data.containsKey('overdue_folded_through')) {
      context.handle(
        _overdueFoldedThroughMeta,
        overdueFoldedThrough.isAcceptableOrUnknown(
          data['overdue_folded_through']!,
          _overdueFoldedThroughMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {mainTargetId, stage},
  ];
  @override
  SectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mainTargetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}main_target_id'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      )!,
      destinationSubTargetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}destination_sub_target_id'],
      ),
      goalConsecutiveCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_consecutive_count'],
      ),
      consecutiveCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_count'],
      )!,
      accumulatedMissCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accumulated_miss_count'],
      )!,
      allowedMissCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allowed_miss_count'],
      )!,
      lowestStageReliefCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lowest_stage_relief_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      destinationAchieved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}destination_achieved'],
      )!,
      overdueFoldedThrough: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overdue_folded_through'],
      ),
    );
  }

  @override
  $SectionsTable createAlias(String alias) {
    return $SectionsTable(attachedDatabase, alias);
  }
}

class SectionRow extends DataClass implements Insertable<SectionRow> {
  final int id;
  final int mainTargetId;
  final int stage;
  final int? destinationSubTargetId;
  final int? goalConsecutiveCount;
  final int consecutiveCount;
  final int accumulatedMissCount;
  final int allowedMissCount;
  final int lowestStageReliefCount;
  final String status;
  final bool destinationAchieved;
  final String? overdueFoldedThrough;
  const SectionRow({
    required this.id,
    required this.mainTargetId,
    required this.stage,
    this.destinationSubTargetId,
    this.goalConsecutiveCount,
    required this.consecutiveCount,
    required this.accumulatedMissCount,
    required this.allowedMissCount,
    required this.lowestStageReliefCount,
    required this.status,
    required this.destinationAchieved,
    this.overdueFoldedThrough,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['main_target_id'] = Variable<int>(mainTargetId);
    map['stage'] = Variable<int>(stage);
    if (!nullToAbsent || destinationSubTargetId != null) {
      map['destination_sub_target_id'] = Variable<int>(destinationSubTargetId);
    }
    if (!nullToAbsent || goalConsecutiveCount != null) {
      map['goal_consecutive_count'] = Variable<int>(goalConsecutiveCount);
    }
    map['consecutive_count'] = Variable<int>(consecutiveCount);
    map['accumulated_miss_count'] = Variable<int>(accumulatedMissCount);
    map['allowed_miss_count'] = Variable<int>(allowedMissCount);
    map['lowest_stage_relief_count'] = Variable<int>(lowestStageReliefCount);
    map['status'] = Variable<String>(status);
    map['destination_achieved'] = Variable<bool>(destinationAchieved);
    if (!nullToAbsent || overdueFoldedThrough != null) {
      map['overdue_folded_through'] = Variable<String>(overdueFoldedThrough);
    }
    return map;
  }

  SectionsCompanion toCompanion(bool nullToAbsent) {
    return SectionsCompanion(
      id: Value(id),
      mainTargetId: Value(mainTargetId),
      stage: Value(stage),
      destinationSubTargetId: destinationSubTargetId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationSubTargetId),
      goalConsecutiveCount: goalConsecutiveCount == null && nullToAbsent
          ? const Value.absent()
          : Value(goalConsecutiveCount),
      consecutiveCount: Value(consecutiveCount),
      accumulatedMissCount: Value(accumulatedMissCount),
      allowedMissCount: Value(allowedMissCount),
      lowestStageReliefCount: Value(lowestStageReliefCount),
      status: Value(status),
      destinationAchieved: Value(destinationAchieved),
      overdueFoldedThrough: overdueFoldedThrough == null && nullToAbsent
          ? const Value.absent()
          : Value(overdueFoldedThrough),
    );
  }

  factory SectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SectionRow(
      id: serializer.fromJson<int>(json['id']),
      mainTargetId: serializer.fromJson<int>(json['mainTargetId']),
      stage: serializer.fromJson<int>(json['stage']),
      destinationSubTargetId: serializer.fromJson<int?>(
        json['destinationSubTargetId'],
      ),
      goalConsecutiveCount: serializer.fromJson<int?>(
        json['goalConsecutiveCount'],
      ),
      consecutiveCount: serializer.fromJson<int>(json['consecutiveCount']),
      accumulatedMissCount: serializer.fromJson<int>(
        json['accumulatedMissCount'],
      ),
      allowedMissCount: serializer.fromJson<int>(json['allowedMissCount']),
      lowestStageReliefCount: serializer.fromJson<int>(
        json['lowestStageReliefCount'],
      ),
      status: serializer.fromJson<String>(json['status']),
      destinationAchieved: serializer.fromJson<bool>(
        json['destinationAchieved'],
      ),
      overdueFoldedThrough: serializer.fromJson<String?>(
        json['overdueFoldedThrough'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mainTargetId': serializer.toJson<int>(mainTargetId),
      'stage': serializer.toJson<int>(stage),
      'destinationSubTargetId': serializer.toJson<int?>(destinationSubTargetId),
      'goalConsecutiveCount': serializer.toJson<int?>(goalConsecutiveCount),
      'consecutiveCount': serializer.toJson<int>(consecutiveCount),
      'accumulatedMissCount': serializer.toJson<int>(accumulatedMissCount),
      'allowedMissCount': serializer.toJson<int>(allowedMissCount),
      'lowestStageReliefCount': serializer.toJson<int>(lowestStageReliefCount),
      'status': serializer.toJson<String>(status),
      'destinationAchieved': serializer.toJson<bool>(destinationAchieved),
      'overdueFoldedThrough': serializer.toJson<String?>(overdueFoldedThrough),
    };
  }

  SectionRow copyWith({
    int? id,
    int? mainTargetId,
    int? stage,
    Value<int?> destinationSubTargetId = const Value.absent(),
    Value<int?> goalConsecutiveCount = const Value.absent(),
    int? consecutiveCount,
    int? accumulatedMissCount,
    int? allowedMissCount,
    int? lowestStageReliefCount,
    String? status,
    bool? destinationAchieved,
    Value<String?> overdueFoldedThrough = const Value.absent(),
  }) => SectionRow(
    id: id ?? this.id,
    mainTargetId: mainTargetId ?? this.mainTargetId,
    stage: stage ?? this.stage,
    destinationSubTargetId: destinationSubTargetId.present
        ? destinationSubTargetId.value
        : this.destinationSubTargetId,
    goalConsecutiveCount: goalConsecutiveCount.present
        ? goalConsecutiveCount.value
        : this.goalConsecutiveCount,
    consecutiveCount: consecutiveCount ?? this.consecutiveCount,
    accumulatedMissCount: accumulatedMissCount ?? this.accumulatedMissCount,
    allowedMissCount: allowedMissCount ?? this.allowedMissCount,
    lowestStageReliefCount:
        lowestStageReliefCount ?? this.lowestStageReliefCount,
    status: status ?? this.status,
    destinationAchieved: destinationAchieved ?? this.destinationAchieved,
    overdueFoldedThrough: overdueFoldedThrough.present
        ? overdueFoldedThrough.value
        : this.overdueFoldedThrough,
  );
  SectionRow copyWithCompanion(SectionsCompanion data) {
    return SectionRow(
      id: data.id.present ? data.id.value : this.id,
      mainTargetId: data.mainTargetId.present
          ? data.mainTargetId.value
          : this.mainTargetId,
      stage: data.stage.present ? data.stage.value : this.stage,
      destinationSubTargetId: data.destinationSubTargetId.present
          ? data.destinationSubTargetId.value
          : this.destinationSubTargetId,
      goalConsecutiveCount: data.goalConsecutiveCount.present
          ? data.goalConsecutiveCount.value
          : this.goalConsecutiveCount,
      consecutiveCount: data.consecutiveCount.present
          ? data.consecutiveCount.value
          : this.consecutiveCount,
      accumulatedMissCount: data.accumulatedMissCount.present
          ? data.accumulatedMissCount.value
          : this.accumulatedMissCount,
      allowedMissCount: data.allowedMissCount.present
          ? data.allowedMissCount.value
          : this.allowedMissCount,
      lowestStageReliefCount: data.lowestStageReliefCount.present
          ? data.lowestStageReliefCount.value
          : this.lowestStageReliefCount,
      status: data.status.present ? data.status.value : this.status,
      destinationAchieved: data.destinationAchieved.present
          ? data.destinationAchieved.value
          : this.destinationAchieved,
      overdueFoldedThrough: data.overdueFoldedThrough.present
          ? data.overdueFoldedThrough.value
          : this.overdueFoldedThrough,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SectionRow(')
          ..write('id: $id, ')
          ..write('mainTargetId: $mainTargetId, ')
          ..write('stage: $stage, ')
          ..write('destinationSubTargetId: $destinationSubTargetId, ')
          ..write('goalConsecutiveCount: $goalConsecutiveCount, ')
          ..write('consecutiveCount: $consecutiveCount, ')
          ..write('accumulatedMissCount: $accumulatedMissCount, ')
          ..write('allowedMissCount: $allowedMissCount, ')
          ..write('lowestStageReliefCount: $lowestStageReliefCount, ')
          ..write('status: $status, ')
          ..write('destinationAchieved: $destinationAchieved, ')
          ..write('overdueFoldedThrough: $overdueFoldedThrough')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mainTargetId,
    stage,
    destinationSubTargetId,
    goalConsecutiveCount,
    consecutiveCount,
    accumulatedMissCount,
    allowedMissCount,
    lowestStageReliefCount,
    status,
    destinationAchieved,
    overdueFoldedThrough,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SectionRow &&
          other.id == this.id &&
          other.mainTargetId == this.mainTargetId &&
          other.stage == this.stage &&
          other.destinationSubTargetId == this.destinationSubTargetId &&
          other.goalConsecutiveCount == this.goalConsecutiveCount &&
          other.consecutiveCount == this.consecutiveCount &&
          other.accumulatedMissCount == this.accumulatedMissCount &&
          other.allowedMissCount == this.allowedMissCount &&
          other.lowestStageReliefCount == this.lowestStageReliefCount &&
          other.status == this.status &&
          other.destinationAchieved == this.destinationAchieved &&
          other.overdueFoldedThrough == this.overdueFoldedThrough);
}

class SectionsCompanion extends UpdateCompanion<SectionRow> {
  final Value<int> id;
  final Value<int> mainTargetId;
  final Value<int> stage;
  final Value<int?> destinationSubTargetId;
  final Value<int?> goalConsecutiveCount;
  final Value<int> consecutiveCount;
  final Value<int> accumulatedMissCount;
  final Value<int> allowedMissCount;
  final Value<int> lowestStageReliefCount;
  final Value<String> status;
  final Value<bool> destinationAchieved;
  final Value<String?> overdueFoldedThrough;
  const SectionsCompanion({
    this.id = const Value.absent(),
    this.mainTargetId = const Value.absent(),
    this.stage = const Value.absent(),
    this.destinationSubTargetId = const Value.absent(),
    this.goalConsecutiveCount = const Value.absent(),
    this.consecutiveCount = const Value.absent(),
    this.accumulatedMissCount = const Value.absent(),
    this.allowedMissCount = const Value.absent(),
    this.lowestStageReliefCount = const Value.absent(),
    this.status = const Value.absent(),
    this.destinationAchieved = const Value.absent(),
    this.overdueFoldedThrough = const Value.absent(),
  });
  SectionsCompanion.insert({
    this.id = const Value.absent(),
    required int mainTargetId,
    required int stage,
    this.destinationSubTargetId = const Value.absent(),
    this.goalConsecutiveCount = const Value.absent(),
    required int consecutiveCount,
    required int accumulatedMissCount,
    required int allowedMissCount,
    required int lowestStageReliefCount,
    required String status,
    required bool destinationAchieved,
    this.overdueFoldedThrough = const Value.absent(),
  }) : mainTargetId = Value(mainTargetId),
       stage = Value(stage),
       consecutiveCount = Value(consecutiveCount),
       accumulatedMissCount = Value(accumulatedMissCount),
       allowedMissCount = Value(allowedMissCount),
       lowestStageReliefCount = Value(lowestStageReliefCount),
       status = Value(status),
       destinationAchieved = Value(destinationAchieved);
  static Insertable<SectionRow> custom({
    Expression<int>? id,
    Expression<int>? mainTargetId,
    Expression<int>? stage,
    Expression<int>? destinationSubTargetId,
    Expression<int>? goalConsecutiveCount,
    Expression<int>? consecutiveCount,
    Expression<int>? accumulatedMissCount,
    Expression<int>? allowedMissCount,
    Expression<int>? lowestStageReliefCount,
    Expression<String>? status,
    Expression<bool>? destinationAchieved,
    Expression<String>? overdueFoldedThrough,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mainTargetId != null) 'main_target_id': mainTargetId,
      if (stage != null) 'stage': stage,
      if (destinationSubTargetId != null)
        'destination_sub_target_id': destinationSubTargetId,
      if (goalConsecutiveCount != null)
        'goal_consecutive_count': goalConsecutiveCount,
      if (consecutiveCount != null) 'consecutive_count': consecutiveCount,
      if (accumulatedMissCount != null)
        'accumulated_miss_count': accumulatedMissCount,
      if (allowedMissCount != null) 'allowed_miss_count': allowedMissCount,
      if (lowestStageReliefCount != null)
        'lowest_stage_relief_count': lowestStageReliefCount,
      if (status != null) 'status': status,
      if (destinationAchieved != null)
        'destination_achieved': destinationAchieved,
      if (overdueFoldedThrough != null)
        'overdue_folded_through': overdueFoldedThrough,
    });
  }

  SectionsCompanion copyWith({
    Value<int>? id,
    Value<int>? mainTargetId,
    Value<int>? stage,
    Value<int?>? destinationSubTargetId,
    Value<int?>? goalConsecutiveCount,
    Value<int>? consecutiveCount,
    Value<int>? accumulatedMissCount,
    Value<int>? allowedMissCount,
    Value<int>? lowestStageReliefCount,
    Value<String>? status,
    Value<bool>? destinationAchieved,
    Value<String?>? overdueFoldedThrough,
  }) {
    return SectionsCompanion(
      id: id ?? this.id,
      mainTargetId: mainTargetId ?? this.mainTargetId,
      stage: stage ?? this.stage,
      destinationSubTargetId:
          destinationSubTargetId ?? this.destinationSubTargetId,
      goalConsecutiveCount: goalConsecutiveCount ?? this.goalConsecutiveCount,
      consecutiveCount: consecutiveCount ?? this.consecutiveCount,
      accumulatedMissCount: accumulatedMissCount ?? this.accumulatedMissCount,
      allowedMissCount: allowedMissCount ?? this.allowedMissCount,
      lowestStageReliefCount:
          lowestStageReliefCount ?? this.lowestStageReliefCount,
      status: status ?? this.status,
      destinationAchieved: destinationAchieved ?? this.destinationAchieved,
      overdueFoldedThrough: overdueFoldedThrough ?? this.overdueFoldedThrough,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mainTargetId.present) {
      map['main_target_id'] = Variable<int>(mainTargetId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (destinationSubTargetId.present) {
      map['destination_sub_target_id'] = Variable<int>(
        destinationSubTargetId.value,
      );
    }
    if (goalConsecutiveCount.present) {
      map['goal_consecutive_count'] = Variable<int>(goalConsecutiveCount.value);
    }
    if (consecutiveCount.present) {
      map['consecutive_count'] = Variable<int>(consecutiveCount.value);
    }
    if (accumulatedMissCount.present) {
      map['accumulated_miss_count'] = Variable<int>(accumulatedMissCount.value);
    }
    if (allowedMissCount.present) {
      map['allowed_miss_count'] = Variable<int>(allowedMissCount.value);
    }
    if (lowestStageReliefCount.present) {
      map['lowest_stage_relief_count'] = Variable<int>(
        lowestStageReliefCount.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (destinationAchieved.present) {
      map['destination_achieved'] = Variable<bool>(destinationAchieved.value);
    }
    if (overdueFoldedThrough.present) {
      map['overdue_folded_through'] = Variable<String>(
        overdueFoldedThrough.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectionsCompanion(')
          ..write('id: $id, ')
          ..write('mainTargetId: $mainTargetId, ')
          ..write('stage: $stage, ')
          ..write('destinationSubTargetId: $destinationSubTargetId, ')
          ..write('goalConsecutiveCount: $goalConsecutiveCount, ')
          ..write('consecutiveCount: $consecutiveCount, ')
          ..write('accumulatedMissCount: $accumulatedMissCount, ')
          ..write('allowedMissCount: $allowedMissCount, ')
          ..write('lowestStageReliefCount: $lowestStageReliefCount, ')
          ..write('status: $status, ')
          ..write('destinationAchieved: $destinationAchieved, ')
          ..write('overdueFoldedThrough: $overdueFoldedThrough')
          ..write(')'))
        .toString();
  }
}

class $ActionsTable extends Actions with TableInfo<$ActionsTable, ActionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _definitionStartTimeMeta =
      const VerificationMeta('definitionStartTime');
  @override
  late final GeneratedColumn<String> definitionStartTime =
      GeneratedColumn<String>(
        'definition_start_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionStartTextMeta =
      const VerificationMeta('definitionStartText');
  @override
  late final GeneratedColumn<String> definitionStartText =
      GeneratedColumn<String>(
        'definition_start_text',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionCompletionTimeMeta =
      const VerificationMeta('definitionCompletionTime');
  @override
  late final GeneratedColumn<String> definitionCompletionTime =
      GeneratedColumn<String>(
        'definition_completion_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionCompletionTextMeta =
      const VerificationMeta('definitionCompletionText');
  @override
  late final GeneratedColumn<String> definitionCompletionText =
      GeneratedColumn<String>(
        'definition_completion_text',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionPlaceMeta = const VerificationMeta(
    'definitionPlace',
  );
  @override
  late final GeneratedColumn<String> definitionPlace = GeneratedColumn<String>(
    'definition_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _definitionIntervalDaysMeta =
      const VerificationMeta('definitionIntervalDays');
  @override
  late final GeneratedColumn<int> definitionIntervalDays = GeneratedColumn<int>(
    'definition_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionContentMeta = const VerificationMeta(
    'definitionContent',
  );
  @override
  late final GeneratedColumn<String> definitionContent =
      GeneratedColumn<String>(
        'definition_content',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _definitionNotificationEnabledMeta =
      const VerificationMeta('definitionNotificationEnabled');
  @override
  late final GeneratedColumn<bool> definitionNotificationEnabled =
      GeneratedColumn<bool>(
        'definition_notification_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("definition_notification_enabled" IN (0, 1))',
        ),
      );
  static const VerificationMeta _definitionRemindLeadMinutesMeta =
      const VerificationMeta('definitionRemindLeadMinutes');
  @override
  late final GeneratedColumn<int> definitionRemindLeadMinutes =
      GeneratedColumn<int>(
        'definition_remind_lead_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionNotificationTimeMeta =
      const VerificationMeta('definitionNotificationTime');
  @override
  late final GeneratedColumn<String> definitionNotificationTime =
      GeneratedColumn<String>(
        'definition_notification_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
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
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<int> sectionId = GeneratedColumn<int>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES sections (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _startOnMeta = const VerificationMeta(
    'startOn',
  );
  @override
  late final GeneratedColumn<String> startOn = GeneratedColumn<String>(
    'start_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleAnchorOnMeta = const VerificationMeta(
    'scheduleAnchorOn',
  );
  @override
  late final GeneratedColumn<String> scheduleAnchorOn = GeneratedColumn<String>(
    'schedule_anchor_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    definitionStartTime,
    definitionStartText,
    definitionCompletionTime,
    definitionCompletionText,
    definitionPlace,
    definitionIntervalDays,
    definitionContent,
    definitionNotificationEnabled,
    definitionRemindLeadMinutes,
    definitionNotificationTime,
    id,
    sectionId,
    startOn,
    scheduleAnchorOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('definition_start_time')) {
      context.handle(
        _definitionStartTimeMeta,
        definitionStartTime.isAcceptableOrUnknown(
          data['definition_start_time']!,
          _definitionStartTimeMeta,
        ),
      );
    }
    if (data.containsKey('definition_start_text')) {
      context.handle(
        _definitionStartTextMeta,
        definitionStartText.isAcceptableOrUnknown(
          data['definition_start_text']!,
          _definitionStartTextMeta,
        ),
      );
    }
    if (data.containsKey('definition_completion_time')) {
      context.handle(
        _definitionCompletionTimeMeta,
        definitionCompletionTime.isAcceptableOrUnknown(
          data['definition_completion_time']!,
          _definitionCompletionTimeMeta,
        ),
      );
    }
    if (data.containsKey('definition_completion_text')) {
      context.handle(
        _definitionCompletionTextMeta,
        definitionCompletionText.isAcceptableOrUnknown(
          data['definition_completion_text']!,
          _definitionCompletionTextMeta,
        ),
      );
    }
    if (data.containsKey('definition_place')) {
      context.handle(
        _definitionPlaceMeta,
        definitionPlace.isAcceptableOrUnknown(
          data['definition_place']!,
          _definitionPlaceMeta,
        ),
      );
    }
    if (data.containsKey('definition_interval_days')) {
      context.handle(
        _definitionIntervalDaysMeta,
        definitionIntervalDays.isAcceptableOrUnknown(
          data['definition_interval_days']!,
          _definitionIntervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionIntervalDaysMeta);
    }
    if (data.containsKey('definition_content')) {
      context.handle(
        _definitionContentMeta,
        definitionContent.isAcceptableOrUnknown(
          data['definition_content']!,
          _definitionContentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionContentMeta);
    }
    if (data.containsKey('definition_notification_enabled')) {
      context.handle(
        _definitionNotificationEnabledMeta,
        definitionNotificationEnabled.isAcceptableOrUnknown(
          data['definition_notification_enabled']!,
          _definitionNotificationEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionNotificationEnabledMeta);
    }
    if (data.containsKey('definition_remind_lead_minutes')) {
      context.handle(
        _definitionRemindLeadMinutesMeta,
        definitionRemindLeadMinutes.isAcceptableOrUnknown(
          data['definition_remind_lead_minutes']!,
          _definitionRemindLeadMinutesMeta,
        ),
      );
    }
    if (data.containsKey('definition_notification_time')) {
      context.handle(
        _definitionNotificationTimeMeta,
        definitionNotificationTime.isAcceptableOrUnknown(
          data['definition_notification_time']!,
          _definitionNotificationTimeMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    if (data.containsKey('start_on')) {
      context.handle(
        _startOnMeta,
        startOn.isAcceptableOrUnknown(data['start_on']!, _startOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startOnMeta);
    }
    if (data.containsKey('schedule_anchor_on')) {
      context.handle(
        _scheduleAnchorOnMeta,
        scheduleAnchorOn.isAcceptableOrUnknown(
          data['schedule_anchor_on']!,
          _scheduleAnchorOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleAnchorOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActionRow(
      definitionStartTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_start_time'],
      ),
      definitionStartText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_start_text'],
      ),
      definitionCompletionTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_completion_time'],
      ),
      definitionCompletionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_completion_text'],
      ),
      definitionPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_place'],
      ),
      definitionIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_interval_days'],
      )!,
      definitionContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_content'],
      )!,
      definitionNotificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}definition_notification_enabled'],
      )!,
      definitionRemindLeadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_remind_lead_minutes'],
      ),
      definitionNotificationTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_notification_time'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}section_id'],
      )!,
      startOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_on'],
      )!,
      scheduleAnchorOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_anchor_on'],
      )!,
    );
  }

  @override
  $ActionsTable createAlias(String alias) {
    return $ActionsTable(attachedDatabase, alias);
  }
}

class ActionRow extends DataClass implements Insertable<ActionRow> {
  final String? definitionStartTime;
  final String? definitionStartText;
  final String? definitionCompletionTime;
  final String? definitionCompletionText;
  final String? definitionPlace;
  final int definitionIntervalDays;
  final String definitionContent;
  final bool definitionNotificationEnabled;
  final int? definitionRemindLeadMinutes;
  final String? definitionNotificationTime;
  final int id;
  final int sectionId;
  final String startOn;

  /// 予定計算の起点日。ER 図の列には無い。途中変更や段を開いた日で、開始日から離れる。
  final String scheduleAnchorOn;
  const ActionRow({
    this.definitionStartTime,
    this.definitionStartText,
    this.definitionCompletionTime,
    this.definitionCompletionText,
    this.definitionPlace,
    required this.definitionIntervalDays,
    required this.definitionContent,
    required this.definitionNotificationEnabled,
    this.definitionRemindLeadMinutes,
    this.definitionNotificationTime,
    required this.id,
    required this.sectionId,
    required this.startOn,
    required this.scheduleAnchorOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || definitionStartTime != null) {
      map['definition_start_time'] = Variable<String>(definitionStartTime);
    }
    if (!nullToAbsent || definitionStartText != null) {
      map['definition_start_text'] = Variable<String>(definitionStartText);
    }
    if (!nullToAbsent || definitionCompletionTime != null) {
      map['definition_completion_time'] = Variable<String>(
        definitionCompletionTime,
      );
    }
    if (!nullToAbsent || definitionCompletionText != null) {
      map['definition_completion_text'] = Variable<String>(
        definitionCompletionText,
      );
    }
    if (!nullToAbsent || definitionPlace != null) {
      map['definition_place'] = Variable<String>(definitionPlace);
    }
    map['definition_interval_days'] = Variable<int>(definitionIntervalDays);
    map['definition_content'] = Variable<String>(definitionContent);
    map['definition_notification_enabled'] = Variable<bool>(
      definitionNotificationEnabled,
    );
    if (!nullToAbsent || definitionRemindLeadMinutes != null) {
      map['definition_remind_lead_minutes'] = Variable<int>(
        definitionRemindLeadMinutes,
      );
    }
    if (!nullToAbsent || definitionNotificationTime != null) {
      map['definition_notification_time'] = Variable<String>(
        definitionNotificationTime,
      );
    }
    map['id'] = Variable<int>(id);
    map['section_id'] = Variable<int>(sectionId);
    map['start_on'] = Variable<String>(startOn);
    map['schedule_anchor_on'] = Variable<String>(scheduleAnchorOn);
    return map;
  }

  ActionsCompanion toCompanion(bool nullToAbsent) {
    return ActionsCompanion(
      definitionStartTime: definitionStartTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionStartTime),
      definitionStartText: definitionStartText == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionStartText),
      definitionCompletionTime: definitionCompletionTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionCompletionTime),
      definitionCompletionText: definitionCompletionText == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionCompletionText),
      definitionPlace: definitionPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionPlace),
      definitionIntervalDays: Value(definitionIntervalDays),
      definitionContent: Value(definitionContent),
      definitionNotificationEnabled: Value(definitionNotificationEnabled),
      definitionRemindLeadMinutes:
          definitionRemindLeadMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionRemindLeadMinutes),
      definitionNotificationTime:
          definitionNotificationTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionNotificationTime),
      id: Value(id),
      sectionId: Value(sectionId),
      startOn: Value(startOn),
      scheduleAnchorOn: Value(scheduleAnchorOn),
    );
  }

  factory ActionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActionRow(
      definitionStartTime: serializer.fromJson<String?>(
        json['definitionStartTime'],
      ),
      definitionStartText: serializer.fromJson<String?>(
        json['definitionStartText'],
      ),
      definitionCompletionTime: serializer.fromJson<String?>(
        json['definitionCompletionTime'],
      ),
      definitionCompletionText: serializer.fromJson<String?>(
        json['definitionCompletionText'],
      ),
      definitionPlace: serializer.fromJson<String?>(json['definitionPlace']),
      definitionIntervalDays: serializer.fromJson<int>(
        json['definitionIntervalDays'],
      ),
      definitionContent: serializer.fromJson<String>(json['definitionContent']),
      definitionNotificationEnabled: serializer.fromJson<bool>(
        json['definitionNotificationEnabled'],
      ),
      definitionRemindLeadMinutes: serializer.fromJson<int?>(
        json['definitionRemindLeadMinutes'],
      ),
      definitionNotificationTime: serializer.fromJson<String?>(
        json['definitionNotificationTime'],
      ),
      id: serializer.fromJson<int>(json['id']),
      sectionId: serializer.fromJson<int>(json['sectionId']),
      startOn: serializer.fromJson<String>(json['startOn']),
      scheduleAnchorOn: serializer.fromJson<String>(json['scheduleAnchorOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'definitionStartTime': serializer.toJson<String?>(definitionStartTime),
      'definitionStartText': serializer.toJson<String?>(definitionStartText),
      'definitionCompletionTime': serializer.toJson<String?>(
        definitionCompletionTime,
      ),
      'definitionCompletionText': serializer.toJson<String?>(
        definitionCompletionText,
      ),
      'definitionPlace': serializer.toJson<String?>(definitionPlace),
      'definitionIntervalDays': serializer.toJson<int>(definitionIntervalDays),
      'definitionContent': serializer.toJson<String>(definitionContent),
      'definitionNotificationEnabled': serializer.toJson<bool>(
        definitionNotificationEnabled,
      ),
      'definitionRemindLeadMinutes': serializer.toJson<int?>(
        definitionRemindLeadMinutes,
      ),
      'definitionNotificationTime': serializer.toJson<String?>(
        definitionNotificationTime,
      ),
      'id': serializer.toJson<int>(id),
      'sectionId': serializer.toJson<int>(sectionId),
      'startOn': serializer.toJson<String>(startOn),
      'scheduleAnchorOn': serializer.toJson<String>(scheduleAnchorOn),
    };
  }

  ActionRow copyWith({
    Value<String?> definitionStartTime = const Value.absent(),
    Value<String?> definitionStartText = const Value.absent(),
    Value<String?> definitionCompletionTime = const Value.absent(),
    Value<String?> definitionCompletionText = const Value.absent(),
    Value<String?> definitionPlace = const Value.absent(),
    int? definitionIntervalDays,
    String? definitionContent,
    bool? definitionNotificationEnabled,
    Value<int?> definitionRemindLeadMinutes = const Value.absent(),
    Value<String?> definitionNotificationTime = const Value.absent(),
    int? id,
    int? sectionId,
    String? startOn,
    String? scheduleAnchorOn,
  }) => ActionRow(
    definitionStartTime: definitionStartTime.present
        ? definitionStartTime.value
        : this.definitionStartTime,
    definitionStartText: definitionStartText.present
        ? definitionStartText.value
        : this.definitionStartText,
    definitionCompletionTime: definitionCompletionTime.present
        ? definitionCompletionTime.value
        : this.definitionCompletionTime,
    definitionCompletionText: definitionCompletionText.present
        ? definitionCompletionText.value
        : this.definitionCompletionText,
    definitionPlace: definitionPlace.present
        ? definitionPlace.value
        : this.definitionPlace,
    definitionIntervalDays:
        definitionIntervalDays ?? this.definitionIntervalDays,
    definitionContent: definitionContent ?? this.definitionContent,
    definitionNotificationEnabled:
        definitionNotificationEnabled ?? this.definitionNotificationEnabled,
    definitionRemindLeadMinutes: definitionRemindLeadMinutes.present
        ? definitionRemindLeadMinutes.value
        : this.definitionRemindLeadMinutes,
    definitionNotificationTime: definitionNotificationTime.present
        ? definitionNotificationTime.value
        : this.definitionNotificationTime,
    id: id ?? this.id,
    sectionId: sectionId ?? this.sectionId,
    startOn: startOn ?? this.startOn,
    scheduleAnchorOn: scheduleAnchorOn ?? this.scheduleAnchorOn,
  );
  ActionRow copyWithCompanion(ActionsCompanion data) {
    return ActionRow(
      definitionStartTime: data.definitionStartTime.present
          ? data.definitionStartTime.value
          : this.definitionStartTime,
      definitionStartText: data.definitionStartText.present
          ? data.definitionStartText.value
          : this.definitionStartText,
      definitionCompletionTime: data.definitionCompletionTime.present
          ? data.definitionCompletionTime.value
          : this.definitionCompletionTime,
      definitionCompletionText: data.definitionCompletionText.present
          ? data.definitionCompletionText.value
          : this.definitionCompletionText,
      definitionPlace: data.definitionPlace.present
          ? data.definitionPlace.value
          : this.definitionPlace,
      definitionIntervalDays: data.definitionIntervalDays.present
          ? data.definitionIntervalDays.value
          : this.definitionIntervalDays,
      definitionContent: data.definitionContent.present
          ? data.definitionContent.value
          : this.definitionContent,
      definitionNotificationEnabled: data.definitionNotificationEnabled.present
          ? data.definitionNotificationEnabled.value
          : this.definitionNotificationEnabled,
      definitionRemindLeadMinutes: data.definitionRemindLeadMinutes.present
          ? data.definitionRemindLeadMinutes.value
          : this.definitionRemindLeadMinutes,
      definitionNotificationTime: data.definitionNotificationTime.present
          ? data.definitionNotificationTime.value
          : this.definitionNotificationTime,
      id: data.id.present ? data.id.value : this.id,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      startOn: data.startOn.present ? data.startOn.value : this.startOn,
      scheduleAnchorOn: data.scheduleAnchorOn.present
          ? data.scheduleAnchorOn.value
          : this.scheduleAnchorOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActionRow(')
          ..write('definitionStartTime: $definitionStartTime, ')
          ..write('definitionStartText: $definitionStartText, ')
          ..write('definitionCompletionTime: $definitionCompletionTime, ')
          ..write('definitionCompletionText: $definitionCompletionText, ')
          ..write('definitionPlace: $definitionPlace, ')
          ..write('definitionIntervalDays: $definitionIntervalDays, ')
          ..write('definitionContent: $definitionContent, ')
          ..write(
            'definitionNotificationEnabled: $definitionNotificationEnabled, ',
          )
          ..write('definitionRemindLeadMinutes: $definitionRemindLeadMinutes, ')
          ..write('definitionNotificationTime: $definitionNotificationTime, ')
          ..write('id: $id, ')
          ..write('sectionId: $sectionId, ')
          ..write('startOn: $startOn, ')
          ..write('scheduleAnchorOn: $scheduleAnchorOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    definitionStartTime,
    definitionStartText,
    definitionCompletionTime,
    definitionCompletionText,
    definitionPlace,
    definitionIntervalDays,
    definitionContent,
    definitionNotificationEnabled,
    definitionRemindLeadMinutes,
    definitionNotificationTime,
    id,
    sectionId,
    startOn,
    scheduleAnchorOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActionRow &&
          other.definitionStartTime == this.definitionStartTime &&
          other.definitionStartText == this.definitionStartText &&
          other.definitionCompletionTime == this.definitionCompletionTime &&
          other.definitionCompletionText == this.definitionCompletionText &&
          other.definitionPlace == this.definitionPlace &&
          other.definitionIntervalDays == this.definitionIntervalDays &&
          other.definitionContent == this.definitionContent &&
          other.definitionNotificationEnabled ==
              this.definitionNotificationEnabled &&
          other.definitionRemindLeadMinutes ==
              this.definitionRemindLeadMinutes &&
          other.definitionNotificationTime == this.definitionNotificationTime &&
          other.id == this.id &&
          other.sectionId == this.sectionId &&
          other.startOn == this.startOn &&
          other.scheduleAnchorOn == this.scheduleAnchorOn);
}

class ActionsCompanion extends UpdateCompanion<ActionRow> {
  final Value<String?> definitionStartTime;
  final Value<String?> definitionStartText;
  final Value<String?> definitionCompletionTime;
  final Value<String?> definitionCompletionText;
  final Value<String?> definitionPlace;
  final Value<int> definitionIntervalDays;
  final Value<String> definitionContent;
  final Value<bool> definitionNotificationEnabled;
  final Value<int?> definitionRemindLeadMinutes;
  final Value<String?> definitionNotificationTime;
  final Value<int> id;
  final Value<int> sectionId;
  final Value<String> startOn;
  final Value<String> scheduleAnchorOn;
  const ActionsCompanion({
    this.definitionStartTime = const Value.absent(),
    this.definitionStartText = const Value.absent(),
    this.definitionCompletionTime = const Value.absent(),
    this.definitionCompletionText = const Value.absent(),
    this.definitionPlace = const Value.absent(),
    this.definitionIntervalDays = const Value.absent(),
    this.definitionContent = const Value.absent(),
    this.definitionNotificationEnabled = const Value.absent(),
    this.definitionRemindLeadMinutes = const Value.absent(),
    this.definitionNotificationTime = const Value.absent(),
    this.id = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.startOn = const Value.absent(),
    this.scheduleAnchorOn = const Value.absent(),
  });
  ActionsCompanion.insert({
    this.definitionStartTime = const Value.absent(),
    this.definitionStartText = const Value.absent(),
    this.definitionCompletionTime = const Value.absent(),
    this.definitionCompletionText = const Value.absent(),
    this.definitionPlace = const Value.absent(),
    required int definitionIntervalDays,
    required String definitionContent,
    required bool definitionNotificationEnabled,
    this.definitionRemindLeadMinutes = const Value.absent(),
    this.definitionNotificationTime = const Value.absent(),
    this.id = const Value.absent(),
    required int sectionId,
    required String startOn,
    required String scheduleAnchorOn,
  }) : definitionIntervalDays = Value(definitionIntervalDays),
       definitionContent = Value(definitionContent),
       definitionNotificationEnabled = Value(definitionNotificationEnabled),
       sectionId = Value(sectionId),
       startOn = Value(startOn),
       scheduleAnchorOn = Value(scheduleAnchorOn);
  static Insertable<ActionRow> custom({
    Expression<String>? definitionStartTime,
    Expression<String>? definitionStartText,
    Expression<String>? definitionCompletionTime,
    Expression<String>? definitionCompletionText,
    Expression<String>? definitionPlace,
    Expression<int>? definitionIntervalDays,
    Expression<String>? definitionContent,
    Expression<bool>? definitionNotificationEnabled,
    Expression<int>? definitionRemindLeadMinutes,
    Expression<String>? definitionNotificationTime,
    Expression<int>? id,
    Expression<int>? sectionId,
    Expression<String>? startOn,
    Expression<String>? scheduleAnchorOn,
  }) {
    return RawValuesInsertable({
      if (definitionStartTime != null)
        'definition_start_time': definitionStartTime,
      if (definitionStartText != null)
        'definition_start_text': definitionStartText,
      if (definitionCompletionTime != null)
        'definition_completion_time': definitionCompletionTime,
      if (definitionCompletionText != null)
        'definition_completion_text': definitionCompletionText,
      if (definitionPlace != null) 'definition_place': definitionPlace,
      if (definitionIntervalDays != null)
        'definition_interval_days': definitionIntervalDays,
      if (definitionContent != null) 'definition_content': definitionContent,
      if (definitionNotificationEnabled != null)
        'definition_notification_enabled': definitionNotificationEnabled,
      if (definitionRemindLeadMinutes != null)
        'definition_remind_lead_minutes': definitionRemindLeadMinutes,
      if (definitionNotificationTime != null)
        'definition_notification_time': definitionNotificationTime,
      if (id != null) 'id': id,
      if (sectionId != null) 'section_id': sectionId,
      if (startOn != null) 'start_on': startOn,
      if (scheduleAnchorOn != null) 'schedule_anchor_on': scheduleAnchorOn,
    });
  }

  ActionsCompanion copyWith({
    Value<String?>? definitionStartTime,
    Value<String?>? definitionStartText,
    Value<String?>? definitionCompletionTime,
    Value<String?>? definitionCompletionText,
    Value<String?>? definitionPlace,
    Value<int>? definitionIntervalDays,
    Value<String>? definitionContent,
    Value<bool>? definitionNotificationEnabled,
    Value<int?>? definitionRemindLeadMinutes,
    Value<String?>? definitionNotificationTime,
    Value<int>? id,
    Value<int>? sectionId,
    Value<String>? startOn,
    Value<String>? scheduleAnchorOn,
  }) {
    return ActionsCompanion(
      definitionStartTime: definitionStartTime ?? this.definitionStartTime,
      definitionStartText: definitionStartText ?? this.definitionStartText,
      definitionCompletionTime:
          definitionCompletionTime ?? this.definitionCompletionTime,
      definitionCompletionText:
          definitionCompletionText ?? this.definitionCompletionText,
      definitionPlace: definitionPlace ?? this.definitionPlace,
      definitionIntervalDays:
          definitionIntervalDays ?? this.definitionIntervalDays,
      definitionContent: definitionContent ?? this.definitionContent,
      definitionNotificationEnabled:
          definitionNotificationEnabled ?? this.definitionNotificationEnabled,
      definitionRemindLeadMinutes:
          definitionRemindLeadMinutes ?? this.definitionRemindLeadMinutes,
      definitionNotificationTime:
          definitionNotificationTime ?? this.definitionNotificationTime,
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      startOn: startOn ?? this.startOn,
      scheduleAnchorOn: scheduleAnchorOn ?? this.scheduleAnchorOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (definitionStartTime.present) {
      map['definition_start_time'] = Variable<String>(
        definitionStartTime.value,
      );
    }
    if (definitionStartText.present) {
      map['definition_start_text'] = Variable<String>(
        definitionStartText.value,
      );
    }
    if (definitionCompletionTime.present) {
      map['definition_completion_time'] = Variable<String>(
        definitionCompletionTime.value,
      );
    }
    if (definitionCompletionText.present) {
      map['definition_completion_text'] = Variable<String>(
        definitionCompletionText.value,
      );
    }
    if (definitionPlace.present) {
      map['definition_place'] = Variable<String>(definitionPlace.value);
    }
    if (definitionIntervalDays.present) {
      map['definition_interval_days'] = Variable<int>(
        definitionIntervalDays.value,
      );
    }
    if (definitionContent.present) {
      map['definition_content'] = Variable<String>(definitionContent.value);
    }
    if (definitionNotificationEnabled.present) {
      map['definition_notification_enabled'] = Variable<bool>(
        definitionNotificationEnabled.value,
      );
    }
    if (definitionRemindLeadMinutes.present) {
      map['definition_remind_lead_minutes'] = Variable<int>(
        definitionRemindLeadMinutes.value,
      );
    }
    if (definitionNotificationTime.present) {
      map['definition_notification_time'] = Variable<String>(
        definitionNotificationTime.value,
      );
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<int>(sectionId.value);
    }
    if (startOn.present) {
      map['start_on'] = Variable<String>(startOn.value);
    }
    if (scheduleAnchorOn.present) {
      map['schedule_anchor_on'] = Variable<String>(scheduleAnchorOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActionsCompanion(')
          ..write('definitionStartTime: $definitionStartTime, ')
          ..write('definitionStartText: $definitionStartText, ')
          ..write('definitionCompletionTime: $definitionCompletionTime, ')
          ..write('definitionCompletionText: $definitionCompletionText, ')
          ..write('definitionPlace: $definitionPlace, ')
          ..write('definitionIntervalDays: $definitionIntervalDays, ')
          ..write('definitionContent: $definitionContent, ')
          ..write(
            'definitionNotificationEnabled: $definitionNotificationEnabled, ',
          )
          ..write('definitionRemindLeadMinutes: $definitionRemindLeadMinutes, ')
          ..write('definitionNotificationTime: $definitionNotificationTime, ')
          ..write('id: $id, ')
          ..write('sectionId: $sectionId, ')
          ..write('startOn: $startOn, ')
          ..write('scheduleAnchorOn: $scheduleAnchorOn')
          ..write(')'))
        .toString();
  }
}

class $ReminderNotificationsTable extends ReminderNotifications
    with TableInfo<$ReminderNotificationsTable, ReminderNotificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderNotificationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _actionIdMeta = const VerificationMeta(
    'actionId',
  );
  @override
  late final GeneratedColumn<int> actionId = GeneratedColumn<int>(
    'action_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES actions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifyAtMeta = const VerificationMeta(
    'notifyAt',
  );
  @override
  late final GeneratedColumn<String> notifyAt = GeneratedColumn<String>(
    'notify_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, actionId, title, body, notifyAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderNotificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('action_id')) {
      context.handle(
        _actionIdMeta,
        actionId.isAcceptableOrUnknown(data['action_id']!, _actionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_actionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('notify_at')) {
      context.handle(
        _notifyAtMeta,
        notifyAt.isAcceptableOrUnknown(data['notify_at']!, _notifyAtMeta),
      );
    } else if (isInserting) {
      context.missing(_notifyAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderNotificationRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderNotificationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      actionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}action_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      notifyAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_at'],
      )!,
    );
  }

  @override
  $ReminderNotificationsTable createAlias(String alias) {
    return $ReminderNotificationsTable(attachedDatabase, alias);
  }
}

class ReminderNotificationRow extends DataClass
    implements Insertable<ReminderNotificationRow> {
  final int id;
  final int actionId;
  final String title;
  final String body;
  final String notifyAt;
  const ReminderNotificationRow({
    required this.id,
    required this.actionId,
    required this.title,
    required this.body,
    required this.notifyAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['action_id'] = Variable<int>(actionId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['notify_at'] = Variable<String>(notifyAt);
    return map;
  }

  ReminderNotificationsCompanion toCompanion(bool nullToAbsent) {
    return ReminderNotificationsCompanion(
      id: Value(id),
      actionId: Value(actionId),
      title: Value(title),
      body: Value(body),
      notifyAt: Value(notifyAt),
    );
  }

  factory ReminderNotificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderNotificationRow(
      id: serializer.fromJson<int>(json['id']),
      actionId: serializer.fromJson<int>(json['actionId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      notifyAt: serializer.fromJson<String>(json['notifyAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'actionId': serializer.toJson<int>(actionId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'notifyAt': serializer.toJson<String>(notifyAt),
    };
  }

  ReminderNotificationRow copyWith({
    int? id,
    int? actionId,
    String? title,
    String? body,
    String? notifyAt,
  }) => ReminderNotificationRow(
    id: id ?? this.id,
    actionId: actionId ?? this.actionId,
    title: title ?? this.title,
    body: body ?? this.body,
    notifyAt: notifyAt ?? this.notifyAt,
  );
  ReminderNotificationRow copyWithCompanion(
    ReminderNotificationsCompanion data,
  ) {
    return ReminderNotificationRow(
      id: data.id.present ? data.id.value : this.id,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      notifyAt: data.notifyAt.present ? data.notifyAt.value : this.notifyAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderNotificationRow(')
          ..write('id: $id, ')
          ..write('actionId: $actionId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('notifyAt: $notifyAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, actionId, title, body, notifyAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderNotificationRow &&
          other.id == this.id &&
          other.actionId == this.actionId &&
          other.title == this.title &&
          other.body == this.body &&
          other.notifyAt == this.notifyAt);
}

class ReminderNotificationsCompanion
    extends UpdateCompanion<ReminderNotificationRow> {
  final Value<int> id;
  final Value<int> actionId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> notifyAt;
  const ReminderNotificationsCompanion({
    this.id = const Value.absent(),
    this.actionId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.notifyAt = const Value.absent(),
  });
  ReminderNotificationsCompanion.insert({
    this.id = const Value.absent(),
    required int actionId,
    required String title,
    required String body,
    required String notifyAt,
  }) : actionId = Value(actionId),
       title = Value(title),
       body = Value(body),
       notifyAt = Value(notifyAt);
  static Insertable<ReminderNotificationRow> custom({
    Expression<int>? id,
    Expression<int>? actionId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? notifyAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (actionId != null) 'action_id': actionId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (notifyAt != null) 'notify_at': notifyAt,
    });
  }

  ReminderNotificationsCompanion copyWith({
    Value<int>? id,
    Value<int>? actionId,
    Value<String>? title,
    Value<String>? body,
    Value<String>? notifyAt,
  }) {
    return ReminderNotificationsCompanion(
      id: id ?? this.id,
      actionId: actionId ?? this.actionId,
      title: title ?? this.title,
      body: body ?? this.body,
      notifyAt: notifyAt ?? this.notifyAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<int>(actionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (notifyAt.present) {
      map['notify_at'] = Variable<String>(notifyAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('actionId: $actionId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('notifyAt: $notifyAt')
          ..write(')'))
        .toString();
  }
}

class $ScheduledSessionsTable extends ScheduledSessions
    with TableInfo<$ScheduledSessionsTable, ScheduledSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduledSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _definitionStartTimeMeta =
      const VerificationMeta('definitionStartTime');
  @override
  late final GeneratedColumn<String> definitionStartTime =
      GeneratedColumn<String>(
        'definition_start_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionStartTextMeta =
      const VerificationMeta('definitionStartText');
  @override
  late final GeneratedColumn<String> definitionStartText =
      GeneratedColumn<String>(
        'definition_start_text',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionCompletionTimeMeta =
      const VerificationMeta('definitionCompletionTime');
  @override
  late final GeneratedColumn<String> definitionCompletionTime =
      GeneratedColumn<String>(
        'definition_completion_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionCompletionTextMeta =
      const VerificationMeta('definitionCompletionText');
  @override
  late final GeneratedColumn<String> definitionCompletionText =
      GeneratedColumn<String>(
        'definition_completion_text',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionPlaceMeta = const VerificationMeta(
    'definitionPlace',
  );
  @override
  late final GeneratedColumn<String> definitionPlace = GeneratedColumn<String>(
    'definition_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _definitionIntervalDaysMeta =
      const VerificationMeta('definitionIntervalDays');
  @override
  late final GeneratedColumn<int> definitionIntervalDays = GeneratedColumn<int>(
    'definition_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionContentMeta = const VerificationMeta(
    'definitionContent',
  );
  @override
  late final GeneratedColumn<String> definitionContent =
      GeneratedColumn<String>(
        'definition_content',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _definitionNotificationEnabledMeta =
      const VerificationMeta('definitionNotificationEnabled');
  @override
  late final GeneratedColumn<bool> definitionNotificationEnabled =
      GeneratedColumn<bool>(
        'definition_notification_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("definition_notification_enabled" IN (0, 1))',
        ),
      );
  static const VerificationMeta _definitionRemindLeadMinutesMeta =
      const VerificationMeta('definitionRemindLeadMinutes');
  @override
  late final GeneratedColumn<int> definitionRemindLeadMinutes =
      GeneratedColumn<int>(
        'definition_remind_lead_minutes',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _definitionNotificationTimeMeta =
      const VerificationMeta('definitionNotificationTime');
  @override
  late final GeneratedColumn<String> definitionNotificationTime =
      GeneratedColumn<String>(
        'definition_notification_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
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
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<int> sectionId = GeneratedColumn<int>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sections (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _actionIdMeta = const VerificationMeta(
    'actionId',
  );
  @override
  late final GeneratedColumn<int> actionId = GeneratedColumn<int>(
    'action_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES actions (id) ON DELETE RESTRICT DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _executedOnMeta = const VerificationMeta(
    'executedOn',
  );
  @override
  late final GeneratedColumn<String> executedOn = GeneratedColumn<String>(
    'executed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionTimeMeta = const VerificationMeta(
    'completionTime',
  );
  @override
  late final GeneratedColumn<String> completionTime = GeneratedColumn<String>(
    'completion_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completionPathMeta = const VerificationMeta(
    'completionPath',
  );
  @override
  late final GeneratedColumn<String> completionPath = GeneratedColumn<String>(
    'completion_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    definitionStartTime,
    definitionStartText,
    definitionCompletionTime,
    definitionCompletionText,
    definitionPlace,
    definitionIntervalDays,
    definitionContent,
    definitionNotificationEnabled,
    definitionRemindLeadMinutes,
    definitionNotificationTime,
    id,
    userId,
    sectionId,
    actionId,
    executedOn,
    startTime,
    completionTime,
    status,
    completionPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduled_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduledSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('definition_start_time')) {
      context.handle(
        _definitionStartTimeMeta,
        definitionStartTime.isAcceptableOrUnknown(
          data['definition_start_time']!,
          _definitionStartTimeMeta,
        ),
      );
    }
    if (data.containsKey('definition_start_text')) {
      context.handle(
        _definitionStartTextMeta,
        definitionStartText.isAcceptableOrUnknown(
          data['definition_start_text']!,
          _definitionStartTextMeta,
        ),
      );
    }
    if (data.containsKey('definition_completion_time')) {
      context.handle(
        _definitionCompletionTimeMeta,
        definitionCompletionTime.isAcceptableOrUnknown(
          data['definition_completion_time']!,
          _definitionCompletionTimeMeta,
        ),
      );
    }
    if (data.containsKey('definition_completion_text')) {
      context.handle(
        _definitionCompletionTextMeta,
        definitionCompletionText.isAcceptableOrUnknown(
          data['definition_completion_text']!,
          _definitionCompletionTextMeta,
        ),
      );
    }
    if (data.containsKey('definition_place')) {
      context.handle(
        _definitionPlaceMeta,
        definitionPlace.isAcceptableOrUnknown(
          data['definition_place']!,
          _definitionPlaceMeta,
        ),
      );
    }
    if (data.containsKey('definition_interval_days')) {
      context.handle(
        _definitionIntervalDaysMeta,
        definitionIntervalDays.isAcceptableOrUnknown(
          data['definition_interval_days']!,
          _definitionIntervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionIntervalDaysMeta);
    }
    if (data.containsKey('definition_content')) {
      context.handle(
        _definitionContentMeta,
        definitionContent.isAcceptableOrUnknown(
          data['definition_content']!,
          _definitionContentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionContentMeta);
    }
    if (data.containsKey('definition_notification_enabled')) {
      context.handle(
        _definitionNotificationEnabledMeta,
        definitionNotificationEnabled.isAcceptableOrUnknown(
          data['definition_notification_enabled']!,
          _definitionNotificationEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionNotificationEnabledMeta);
    }
    if (data.containsKey('definition_remind_lead_minutes')) {
      context.handle(
        _definitionRemindLeadMinutesMeta,
        definitionRemindLeadMinutes.isAcceptableOrUnknown(
          data['definition_remind_lead_minutes']!,
          _definitionRemindLeadMinutesMeta,
        ),
      );
    }
    if (data.containsKey('definition_notification_time')) {
      context.handle(
        _definitionNotificationTimeMeta,
        definitionNotificationTime.isAcceptableOrUnknown(
          data['definition_notification_time']!,
          _definitionNotificationTimeMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('action_id')) {
      context.handle(
        _actionIdMeta,
        actionId.isAcceptableOrUnknown(data['action_id']!, _actionIdMeta),
      );
    }
    if (data.containsKey('executed_on')) {
      context.handle(
        _executedOnMeta,
        executedOn.isAcceptableOrUnknown(data['executed_on']!, _executedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_executedOnMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    }
    if (data.containsKey('completion_time')) {
      context.handle(
        _completionTimeMeta,
        completionTime.isAcceptableOrUnknown(
          data['completion_time']!,
          _completionTimeMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('completion_path')) {
      context.handle(
        _completionPathMeta,
        completionPath.isAcceptableOrUnknown(
          data['completion_path']!,
          _completionPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduledSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduledSessionRow(
      definitionStartTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_start_time'],
      ),
      definitionStartText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_start_text'],
      ),
      definitionCompletionTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_completion_time'],
      ),
      definitionCompletionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_completion_text'],
      ),
      definitionPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_place'],
      ),
      definitionIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_interval_days'],
      )!,
      definitionContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_content'],
      )!,
      definitionNotificationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}definition_notification_enabled'],
      )!,
      definitionRemindLeadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_remind_lead_minutes'],
      ),
      definitionNotificationTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_notification_time'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}section_id'],
      ),
      actionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}action_id'],
      ),
      executedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}executed_on'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      ),
      completionTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_time'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completionPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_path'],
      ),
    );
  }

  @override
  $ScheduledSessionsTable createAlias(String alias) {
    return $ScheduledSessionsTable(attachedDatabase, alias);
  }
}

class ScheduledSessionRow extends DataClass
    implements Insertable<ScheduledSessionRow> {
  final String? definitionStartTime;
  final String? definitionStartText;
  final String? definitionCompletionTime;
  final String? definitionCompletionText;
  final String? definitionPlace;
  final int definitionIntervalDays;
  final String definitionContent;
  final bool definitionNotificationEnabled;
  final int? definitionRemindLeadMinutes;
  final String? definitionNotificationTime;
  final int id;
  final int userId;
  final int? sectionId;
  final int? actionId;
  final String executedOn;
  final String? startTime;
  final String? completionTime;
  final String status;
  final String? completionPath;
  const ScheduledSessionRow({
    this.definitionStartTime,
    this.definitionStartText,
    this.definitionCompletionTime,
    this.definitionCompletionText,
    this.definitionPlace,
    required this.definitionIntervalDays,
    required this.definitionContent,
    required this.definitionNotificationEnabled,
    this.definitionRemindLeadMinutes,
    this.definitionNotificationTime,
    required this.id,
    required this.userId,
    this.sectionId,
    this.actionId,
    required this.executedOn,
    this.startTime,
    this.completionTime,
    required this.status,
    this.completionPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || definitionStartTime != null) {
      map['definition_start_time'] = Variable<String>(definitionStartTime);
    }
    if (!nullToAbsent || definitionStartText != null) {
      map['definition_start_text'] = Variable<String>(definitionStartText);
    }
    if (!nullToAbsent || definitionCompletionTime != null) {
      map['definition_completion_time'] = Variable<String>(
        definitionCompletionTime,
      );
    }
    if (!nullToAbsent || definitionCompletionText != null) {
      map['definition_completion_text'] = Variable<String>(
        definitionCompletionText,
      );
    }
    if (!nullToAbsent || definitionPlace != null) {
      map['definition_place'] = Variable<String>(definitionPlace);
    }
    map['definition_interval_days'] = Variable<int>(definitionIntervalDays);
    map['definition_content'] = Variable<String>(definitionContent);
    map['definition_notification_enabled'] = Variable<bool>(
      definitionNotificationEnabled,
    );
    if (!nullToAbsent || definitionRemindLeadMinutes != null) {
      map['definition_remind_lead_minutes'] = Variable<int>(
        definitionRemindLeadMinutes,
      );
    }
    if (!nullToAbsent || definitionNotificationTime != null) {
      map['definition_notification_time'] = Variable<String>(
        definitionNotificationTime,
      );
    }
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<int>(sectionId);
    }
    if (!nullToAbsent || actionId != null) {
      map['action_id'] = Variable<int>(actionId);
    }
    map['executed_on'] = Variable<String>(executedOn);
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(startTime);
    }
    if (!nullToAbsent || completionTime != null) {
      map['completion_time'] = Variable<String>(completionTime);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completionPath != null) {
      map['completion_path'] = Variable<String>(completionPath);
    }
    return map;
  }

  ScheduledSessionsCompanion toCompanion(bool nullToAbsent) {
    return ScheduledSessionsCompanion(
      definitionStartTime: definitionStartTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionStartTime),
      definitionStartText: definitionStartText == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionStartText),
      definitionCompletionTime: definitionCompletionTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionCompletionTime),
      definitionCompletionText: definitionCompletionText == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionCompletionText),
      definitionPlace: definitionPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionPlace),
      definitionIntervalDays: Value(definitionIntervalDays),
      definitionContent: Value(definitionContent),
      definitionNotificationEnabled: Value(definitionNotificationEnabled),
      definitionRemindLeadMinutes:
          definitionRemindLeadMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionRemindLeadMinutes),
      definitionNotificationTime:
          definitionNotificationTime == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionNotificationTime),
      id: Value(id),
      userId: Value(userId),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      actionId: actionId == null && nullToAbsent
          ? const Value.absent()
          : Value(actionId),
      executedOn: Value(executedOn),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      completionTime: completionTime == null && nullToAbsent
          ? const Value.absent()
          : Value(completionTime),
      status: Value(status),
      completionPath: completionPath == null && nullToAbsent
          ? const Value.absent()
          : Value(completionPath),
    );
  }

  factory ScheduledSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduledSessionRow(
      definitionStartTime: serializer.fromJson<String?>(
        json['definitionStartTime'],
      ),
      definitionStartText: serializer.fromJson<String?>(
        json['definitionStartText'],
      ),
      definitionCompletionTime: serializer.fromJson<String?>(
        json['definitionCompletionTime'],
      ),
      definitionCompletionText: serializer.fromJson<String?>(
        json['definitionCompletionText'],
      ),
      definitionPlace: serializer.fromJson<String?>(json['definitionPlace']),
      definitionIntervalDays: serializer.fromJson<int>(
        json['definitionIntervalDays'],
      ),
      definitionContent: serializer.fromJson<String>(json['definitionContent']),
      definitionNotificationEnabled: serializer.fromJson<bool>(
        json['definitionNotificationEnabled'],
      ),
      definitionRemindLeadMinutes: serializer.fromJson<int?>(
        json['definitionRemindLeadMinutes'],
      ),
      definitionNotificationTime: serializer.fromJson<String?>(
        json['definitionNotificationTime'],
      ),
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      sectionId: serializer.fromJson<int?>(json['sectionId']),
      actionId: serializer.fromJson<int?>(json['actionId']),
      executedOn: serializer.fromJson<String>(json['executedOn']),
      startTime: serializer.fromJson<String?>(json['startTime']),
      completionTime: serializer.fromJson<String?>(json['completionTime']),
      status: serializer.fromJson<String>(json['status']),
      completionPath: serializer.fromJson<String?>(json['completionPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'definitionStartTime': serializer.toJson<String?>(definitionStartTime),
      'definitionStartText': serializer.toJson<String?>(definitionStartText),
      'definitionCompletionTime': serializer.toJson<String?>(
        definitionCompletionTime,
      ),
      'definitionCompletionText': serializer.toJson<String?>(
        definitionCompletionText,
      ),
      'definitionPlace': serializer.toJson<String?>(definitionPlace),
      'definitionIntervalDays': serializer.toJson<int>(definitionIntervalDays),
      'definitionContent': serializer.toJson<String>(definitionContent),
      'definitionNotificationEnabled': serializer.toJson<bool>(
        definitionNotificationEnabled,
      ),
      'definitionRemindLeadMinutes': serializer.toJson<int?>(
        definitionRemindLeadMinutes,
      ),
      'definitionNotificationTime': serializer.toJson<String?>(
        definitionNotificationTime,
      ),
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'sectionId': serializer.toJson<int?>(sectionId),
      'actionId': serializer.toJson<int?>(actionId),
      'executedOn': serializer.toJson<String>(executedOn),
      'startTime': serializer.toJson<String?>(startTime),
      'completionTime': serializer.toJson<String?>(completionTime),
      'status': serializer.toJson<String>(status),
      'completionPath': serializer.toJson<String?>(completionPath),
    };
  }

  ScheduledSessionRow copyWith({
    Value<String?> definitionStartTime = const Value.absent(),
    Value<String?> definitionStartText = const Value.absent(),
    Value<String?> definitionCompletionTime = const Value.absent(),
    Value<String?> definitionCompletionText = const Value.absent(),
    Value<String?> definitionPlace = const Value.absent(),
    int? definitionIntervalDays,
    String? definitionContent,
    bool? definitionNotificationEnabled,
    Value<int?> definitionRemindLeadMinutes = const Value.absent(),
    Value<String?> definitionNotificationTime = const Value.absent(),
    int? id,
    int? userId,
    Value<int?> sectionId = const Value.absent(),
    Value<int?> actionId = const Value.absent(),
    String? executedOn,
    Value<String?> startTime = const Value.absent(),
    Value<String?> completionTime = const Value.absent(),
    String? status,
    Value<String?> completionPath = const Value.absent(),
  }) => ScheduledSessionRow(
    definitionStartTime: definitionStartTime.present
        ? definitionStartTime.value
        : this.definitionStartTime,
    definitionStartText: definitionStartText.present
        ? definitionStartText.value
        : this.definitionStartText,
    definitionCompletionTime: definitionCompletionTime.present
        ? definitionCompletionTime.value
        : this.definitionCompletionTime,
    definitionCompletionText: definitionCompletionText.present
        ? definitionCompletionText.value
        : this.definitionCompletionText,
    definitionPlace: definitionPlace.present
        ? definitionPlace.value
        : this.definitionPlace,
    definitionIntervalDays:
        definitionIntervalDays ?? this.definitionIntervalDays,
    definitionContent: definitionContent ?? this.definitionContent,
    definitionNotificationEnabled:
        definitionNotificationEnabled ?? this.definitionNotificationEnabled,
    definitionRemindLeadMinutes: definitionRemindLeadMinutes.present
        ? definitionRemindLeadMinutes.value
        : this.definitionRemindLeadMinutes,
    definitionNotificationTime: definitionNotificationTime.present
        ? definitionNotificationTime.value
        : this.definitionNotificationTime,
    id: id ?? this.id,
    userId: userId ?? this.userId,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    actionId: actionId.present ? actionId.value : this.actionId,
    executedOn: executedOn ?? this.executedOn,
    startTime: startTime.present ? startTime.value : this.startTime,
    completionTime: completionTime.present
        ? completionTime.value
        : this.completionTime,
    status: status ?? this.status,
    completionPath: completionPath.present
        ? completionPath.value
        : this.completionPath,
  );
  ScheduledSessionRow copyWithCompanion(ScheduledSessionsCompanion data) {
    return ScheduledSessionRow(
      definitionStartTime: data.definitionStartTime.present
          ? data.definitionStartTime.value
          : this.definitionStartTime,
      definitionStartText: data.definitionStartText.present
          ? data.definitionStartText.value
          : this.definitionStartText,
      definitionCompletionTime: data.definitionCompletionTime.present
          ? data.definitionCompletionTime.value
          : this.definitionCompletionTime,
      definitionCompletionText: data.definitionCompletionText.present
          ? data.definitionCompletionText.value
          : this.definitionCompletionText,
      definitionPlace: data.definitionPlace.present
          ? data.definitionPlace.value
          : this.definitionPlace,
      definitionIntervalDays: data.definitionIntervalDays.present
          ? data.definitionIntervalDays.value
          : this.definitionIntervalDays,
      definitionContent: data.definitionContent.present
          ? data.definitionContent.value
          : this.definitionContent,
      definitionNotificationEnabled: data.definitionNotificationEnabled.present
          ? data.definitionNotificationEnabled.value
          : this.definitionNotificationEnabled,
      definitionRemindLeadMinutes: data.definitionRemindLeadMinutes.present
          ? data.definitionRemindLeadMinutes.value
          : this.definitionRemindLeadMinutes,
      definitionNotificationTime: data.definitionNotificationTime.present
          ? data.definitionNotificationTime.value
          : this.definitionNotificationTime,
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      actionId: data.actionId.present ? data.actionId.value : this.actionId,
      executedOn: data.executedOn.present
          ? data.executedOn.value
          : this.executedOn,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      completionTime: data.completionTime.present
          ? data.completionTime.value
          : this.completionTime,
      status: data.status.present ? data.status.value : this.status,
      completionPath: data.completionPath.present
          ? data.completionPath.value
          : this.completionPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledSessionRow(')
          ..write('definitionStartTime: $definitionStartTime, ')
          ..write('definitionStartText: $definitionStartText, ')
          ..write('definitionCompletionTime: $definitionCompletionTime, ')
          ..write('definitionCompletionText: $definitionCompletionText, ')
          ..write('definitionPlace: $definitionPlace, ')
          ..write('definitionIntervalDays: $definitionIntervalDays, ')
          ..write('definitionContent: $definitionContent, ')
          ..write(
            'definitionNotificationEnabled: $definitionNotificationEnabled, ',
          )
          ..write('definitionRemindLeadMinutes: $definitionRemindLeadMinutes, ')
          ..write('definitionNotificationTime: $definitionNotificationTime, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sectionId: $sectionId, ')
          ..write('actionId: $actionId, ')
          ..write('executedOn: $executedOn, ')
          ..write('startTime: $startTime, ')
          ..write('completionTime: $completionTime, ')
          ..write('status: $status, ')
          ..write('completionPath: $completionPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    definitionStartTime,
    definitionStartText,
    definitionCompletionTime,
    definitionCompletionText,
    definitionPlace,
    definitionIntervalDays,
    definitionContent,
    definitionNotificationEnabled,
    definitionRemindLeadMinutes,
    definitionNotificationTime,
    id,
    userId,
    sectionId,
    actionId,
    executedOn,
    startTime,
    completionTime,
    status,
    completionPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduledSessionRow &&
          other.definitionStartTime == this.definitionStartTime &&
          other.definitionStartText == this.definitionStartText &&
          other.definitionCompletionTime == this.definitionCompletionTime &&
          other.definitionCompletionText == this.definitionCompletionText &&
          other.definitionPlace == this.definitionPlace &&
          other.definitionIntervalDays == this.definitionIntervalDays &&
          other.definitionContent == this.definitionContent &&
          other.definitionNotificationEnabled ==
              this.definitionNotificationEnabled &&
          other.definitionRemindLeadMinutes ==
              this.definitionRemindLeadMinutes &&
          other.definitionNotificationTime == this.definitionNotificationTime &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.sectionId == this.sectionId &&
          other.actionId == this.actionId &&
          other.executedOn == this.executedOn &&
          other.startTime == this.startTime &&
          other.completionTime == this.completionTime &&
          other.status == this.status &&
          other.completionPath == this.completionPath);
}

class ScheduledSessionsCompanion extends UpdateCompanion<ScheduledSessionRow> {
  final Value<String?> definitionStartTime;
  final Value<String?> definitionStartText;
  final Value<String?> definitionCompletionTime;
  final Value<String?> definitionCompletionText;
  final Value<String?> definitionPlace;
  final Value<int> definitionIntervalDays;
  final Value<String> definitionContent;
  final Value<bool> definitionNotificationEnabled;
  final Value<int?> definitionRemindLeadMinutes;
  final Value<String?> definitionNotificationTime;
  final Value<int> id;
  final Value<int> userId;
  final Value<int?> sectionId;
  final Value<int?> actionId;
  final Value<String> executedOn;
  final Value<String?> startTime;
  final Value<String?> completionTime;
  final Value<String> status;
  final Value<String?> completionPath;
  const ScheduledSessionsCompanion({
    this.definitionStartTime = const Value.absent(),
    this.definitionStartText = const Value.absent(),
    this.definitionCompletionTime = const Value.absent(),
    this.definitionCompletionText = const Value.absent(),
    this.definitionPlace = const Value.absent(),
    this.definitionIntervalDays = const Value.absent(),
    this.definitionContent = const Value.absent(),
    this.definitionNotificationEnabled = const Value.absent(),
    this.definitionRemindLeadMinutes = const Value.absent(),
    this.definitionNotificationTime = const Value.absent(),
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.actionId = const Value.absent(),
    this.executedOn = const Value.absent(),
    this.startTime = const Value.absent(),
    this.completionTime = const Value.absent(),
    this.status = const Value.absent(),
    this.completionPath = const Value.absent(),
  });
  ScheduledSessionsCompanion.insert({
    this.definitionStartTime = const Value.absent(),
    this.definitionStartText = const Value.absent(),
    this.definitionCompletionTime = const Value.absent(),
    this.definitionCompletionText = const Value.absent(),
    this.definitionPlace = const Value.absent(),
    required int definitionIntervalDays,
    required String definitionContent,
    required bool definitionNotificationEnabled,
    this.definitionRemindLeadMinutes = const Value.absent(),
    this.definitionNotificationTime = const Value.absent(),
    this.id = const Value.absent(),
    required int userId,
    this.sectionId = const Value.absent(),
    this.actionId = const Value.absent(),
    required String executedOn,
    this.startTime = const Value.absent(),
    this.completionTime = const Value.absent(),
    required String status,
    this.completionPath = const Value.absent(),
  }) : definitionIntervalDays = Value(definitionIntervalDays),
       definitionContent = Value(definitionContent),
       definitionNotificationEnabled = Value(definitionNotificationEnabled),
       userId = Value(userId),
       executedOn = Value(executedOn),
       status = Value(status);
  static Insertable<ScheduledSessionRow> custom({
    Expression<String>? definitionStartTime,
    Expression<String>? definitionStartText,
    Expression<String>? definitionCompletionTime,
    Expression<String>? definitionCompletionText,
    Expression<String>? definitionPlace,
    Expression<int>? definitionIntervalDays,
    Expression<String>? definitionContent,
    Expression<bool>? definitionNotificationEnabled,
    Expression<int>? definitionRemindLeadMinutes,
    Expression<String>? definitionNotificationTime,
    Expression<int>? id,
    Expression<int>? userId,
    Expression<int>? sectionId,
    Expression<int>? actionId,
    Expression<String>? executedOn,
    Expression<String>? startTime,
    Expression<String>? completionTime,
    Expression<String>? status,
    Expression<String>? completionPath,
  }) {
    return RawValuesInsertable({
      if (definitionStartTime != null)
        'definition_start_time': definitionStartTime,
      if (definitionStartText != null)
        'definition_start_text': definitionStartText,
      if (definitionCompletionTime != null)
        'definition_completion_time': definitionCompletionTime,
      if (definitionCompletionText != null)
        'definition_completion_text': definitionCompletionText,
      if (definitionPlace != null) 'definition_place': definitionPlace,
      if (definitionIntervalDays != null)
        'definition_interval_days': definitionIntervalDays,
      if (definitionContent != null) 'definition_content': definitionContent,
      if (definitionNotificationEnabled != null)
        'definition_notification_enabled': definitionNotificationEnabled,
      if (definitionRemindLeadMinutes != null)
        'definition_remind_lead_minutes': definitionRemindLeadMinutes,
      if (definitionNotificationTime != null)
        'definition_notification_time': definitionNotificationTime,
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (sectionId != null) 'section_id': sectionId,
      if (actionId != null) 'action_id': actionId,
      if (executedOn != null) 'executed_on': executedOn,
      if (startTime != null) 'start_time': startTime,
      if (completionTime != null) 'completion_time': completionTime,
      if (status != null) 'status': status,
      if (completionPath != null) 'completion_path': completionPath,
    });
  }

  ScheduledSessionsCompanion copyWith({
    Value<String?>? definitionStartTime,
    Value<String?>? definitionStartText,
    Value<String?>? definitionCompletionTime,
    Value<String?>? definitionCompletionText,
    Value<String?>? definitionPlace,
    Value<int>? definitionIntervalDays,
    Value<String>? definitionContent,
    Value<bool>? definitionNotificationEnabled,
    Value<int?>? definitionRemindLeadMinutes,
    Value<String?>? definitionNotificationTime,
    Value<int>? id,
    Value<int>? userId,
    Value<int?>? sectionId,
    Value<int?>? actionId,
    Value<String>? executedOn,
    Value<String?>? startTime,
    Value<String?>? completionTime,
    Value<String>? status,
    Value<String?>? completionPath,
  }) {
    return ScheduledSessionsCompanion(
      definitionStartTime: definitionStartTime ?? this.definitionStartTime,
      definitionStartText: definitionStartText ?? this.definitionStartText,
      definitionCompletionTime:
          definitionCompletionTime ?? this.definitionCompletionTime,
      definitionCompletionText:
          definitionCompletionText ?? this.definitionCompletionText,
      definitionPlace: definitionPlace ?? this.definitionPlace,
      definitionIntervalDays:
          definitionIntervalDays ?? this.definitionIntervalDays,
      definitionContent: definitionContent ?? this.definitionContent,
      definitionNotificationEnabled:
          definitionNotificationEnabled ?? this.definitionNotificationEnabled,
      definitionRemindLeadMinutes:
          definitionRemindLeadMinutes ?? this.definitionRemindLeadMinutes,
      definitionNotificationTime:
          definitionNotificationTime ?? this.definitionNotificationTime,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sectionId: sectionId ?? this.sectionId,
      actionId: actionId ?? this.actionId,
      executedOn: executedOn ?? this.executedOn,
      startTime: startTime ?? this.startTime,
      completionTime: completionTime ?? this.completionTime,
      status: status ?? this.status,
      completionPath: completionPath ?? this.completionPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (definitionStartTime.present) {
      map['definition_start_time'] = Variable<String>(
        definitionStartTime.value,
      );
    }
    if (definitionStartText.present) {
      map['definition_start_text'] = Variable<String>(
        definitionStartText.value,
      );
    }
    if (definitionCompletionTime.present) {
      map['definition_completion_time'] = Variable<String>(
        definitionCompletionTime.value,
      );
    }
    if (definitionCompletionText.present) {
      map['definition_completion_text'] = Variable<String>(
        definitionCompletionText.value,
      );
    }
    if (definitionPlace.present) {
      map['definition_place'] = Variable<String>(definitionPlace.value);
    }
    if (definitionIntervalDays.present) {
      map['definition_interval_days'] = Variable<int>(
        definitionIntervalDays.value,
      );
    }
    if (definitionContent.present) {
      map['definition_content'] = Variable<String>(definitionContent.value);
    }
    if (definitionNotificationEnabled.present) {
      map['definition_notification_enabled'] = Variable<bool>(
        definitionNotificationEnabled.value,
      );
    }
    if (definitionRemindLeadMinutes.present) {
      map['definition_remind_lead_minutes'] = Variable<int>(
        definitionRemindLeadMinutes.value,
      );
    }
    if (definitionNotificationTime.present) {
      map['definition_notification_time'] = Variable<String>(
        definitionNotificationTime.value,
      );
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<int>(sectionId.value);
    }
    if (actionId.present) {
      map['action_id'] = Variable<int>(actionId.value);
    }
    if (executedOn.present) {
      map['executed_on'] = Variable<String>(executedOn.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (completionTime.present) {
      map['completion_time'] = Variable<String>(completionTime.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completionPath.present) {
      map['completion_path'] = Variable<String>(completionPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledSessionsCompanion(')
          ..write('definitionStartTime: $definitionStartTime, ')
          ..write('definitionStartText: $definitionStartText, ')
          ..write('definitionCompletionTime: $definitionCompletionTime, ')
          ..write('definitionCompletionText: $definitionCompletionText, ')
          ..write('definitionPlace: $definitionPlace, ')
          ..write('definitionIntervalDays: $definitionIntervalDays, ')
          ..write('definitionContent: $definitionContent, ')
          ..write(
            'definitionNotificationEnabled: $definitionNotificationEnabled, ',
          )
          ..write('definitionRemindLeadMinutes: $definitionRemindLeadMinutes, ')
          ..write('definitionNotificationTime: $definitionNotificationTime, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sectionId: $sectionId, ')
          ..write('actionId: $actionId, ')
          ..write('executedOn: $executedOn, ')
          ..write('startTime: $startTime, ')
          ..write('completionTime: $completionTime, ')
          ..write('status: $status, ')
          ..write('completionPath: $completionPath')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $MainTargetsTable mainTargets = $MainTargetsTable(this);
  late final $SubTargetsTable subTargets = $SubTargetsTable(this);
  late final $SectionsTable sections = $SectionsTable(this);
  late final $ActionsTable actions = $ActionsTable(this);
  late final $ReminderNotificationsTable reminderNotifications =
      $ReminderNotificationsTable(this);
  late final $ScheduledSessionsTable scheduledSessions =
      $ScheduledSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    mainTargets,
    subTargets,
    sections,
    actions,
    reminderNotifications,
    scheduledSessions,
  ];
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({Value<int> id, required String timezone});
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({Value<int> id, Value<String> timezone});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, UserRow> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MainTargetsTable, List<MainTargetRow>>
  _mainTargetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mainTargets,
    aliasName: $_aliasNameGenerator(db.users.id, db.mainTargets.userId),
  );

  $$MainTargetsTableProcessedTableManager get mainTargetsRefs {
    final manager = $$MainTargetsTableTableManager(
      $_db,
      $_db.mainTargets,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mainTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduledSessionsTable, List<ScheduledSessionRow>>
  _scheduledSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledSessions,
        aliasName: $_aliasNameGenerator(
          db.users.id,
          db.scheduledSessions.userId,
        ),
      );

  $$ScheduledSessionsTableProcessedTableManager get scheduledSessionsRefs {
    final manager = $$ScheduledSessionsTableTableManager(
      $_db,
      $_db.scheduledSessions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduledSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mainTargetsRefs(
    Expression<bool> Function($$MainTargetsTableFilterComposer f) f,
  ) {
    final $$MainTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableFilterComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduledSessionsRefs(
    Expression<bool> Function($$ScheduledSessionsTableFilterComposer f) f,
  ) {
    final $$ScheduledSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduledSessions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduledSessionsTableFilterComposer(
            $db: $db,
            $table: $db.scheduledSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  Expression<T> mainTargetsRefs<T extends Object>(
    Expression<T> Function($$MainTargetsTableAnnotationComposer a) f,
  ) {
    final $$MainTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scheduledSessionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledSessionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduledSessions,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          UserRow,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (UserRow, $$UsersTableReferences),
          UserRow,
          PrefetchHooks Function({
            bool mainTargetsRefs,
            bool scheduledSessionsRefs,
          })
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> timezone = const Value.absent(),
              }) => UsersCompanion(id: id, timezone: timezone),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String timezone,
              }) => UsersCompanion.insert(id: id, timezone: timezone),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$UsersTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({mainTargetsRefs = false, scheduledSessionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mainTargetsRefs) db.mainTargets,
                    if (scheduledSessionsRefs) db.scheduledSessions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mainTargetsRefs)
                        await $_getPrefetchedData<
                          UserRow,
                          $UsersTable,
                          MainTargetRow
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._mainTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).mainTargetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (scheduledSessionsRefs)
                        await $_getPrefetchedData<
                          UserRow,
                          $UsersTable,
                          ScheduledSessionRow
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._scheduledSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledSessionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.userId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      UserRow,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (UserRow, $$UsersTableReferences),
      UserRow,
      PrefetchHooks Function({bool mainTargetsRefs, bool scheduledSessionsRefs})
    >;
typedef $$MainTargetsTableCreateCompanionBuilder =
    MainTargetsCompanion Function({
      Value<int> id,
      required int userId,
      required String vision,
      required String status,
    });
typedef $$MainTargetsTableUpdateCompanionBuilder =
    MainTargetsCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<String> vision,
      Value<String> status,
    });

final class $$MainTargetsTableReferences
    extends BaseReferences<_$AppDatabase, $MainTargetsTable, MainTargetRow> {
  $$MainTargetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.mainTargets.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubTargetsTable, List<SubTargetRow>>
  _subTargetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subTargets,
    aliasName: $_aliasNameGenerator(
      db.mainTargets.id,
      db.subTargets.mainTargetId,
    ),
  );

  $$SubTargetsTableProcessedTableManager get subTargetsRefs {
    final manager = $$SubTargetsTableTableManager(
      $_db,
      $_db.subTargets,
    ).filter((f) => f.mainTargetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_subTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SectionsTable, List<SectionRow>>
  _sectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sections,
    aliasName: $_aliasNameGenerator(
      db.mainTargets.id,
      db.sections.mainTargetId,
    ),
  );

  $$SectionsTableProcessedTableManager get sectionsRefs {
    final manager = $$SectionsTableTableManager(
      $_db,
      $_db.sections,
    ).filter((f) => f.mainTargetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MainTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $MainTargetsTable> {
  $$MainTargetsTableFilterComposer({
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

  ColumnFilters<String> get vision => $composableBuilder(
    column: $table.vision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subTargetsRefs(
    Expression<bool> Function($$SubTargetsTableFilterComposer f) f,
  ) {
    final $$SubTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subTargets,
      getReferencedColumn: (t) => t.mainTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubTargetsTableFilterComposer(
            $db: $db,
            $table: $db.subTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sectionsRefs(
    Expression<bool> Function($$SectionsTableFilterComposer f) f,
  ) {
    final $$SectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.mainTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableFilterComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MainTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $MainTargetsTable> {
  $$MainTargetsTableOrderingComposer({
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

  ColumnOrderings<String> get vision => $composableBuilder(
    column: $table.vision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MainTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MainTargetsTable> {
  $$MainTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vision =>
      $composableBuilder(column: $table.vision, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subTargetsRefs<T extends Object>(
    Expression<T> Function($$SubTargetsTableAnnotationComposer a) f,
  ) {
    final $$SubTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subTargets,
      getReferencedColumn: (t) => t.mainTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.subTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sectionsRefs<T extends Object>(
    Expression<T> Function($$SectionsTableAnnotationComposer a) f,
  ) {
    final $$SectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.mainTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MainTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MainTargetsTable,
          MainTargetRow,
          $$MainTargetsTableFilterComposer,
          $$MainTargetsTableOrderingComposer,
          $$MainTargetsTableAnnotationComposer,
          $$MainTargetsTableCreateCompanionBuilder,
          $$MainTargetsTableUpdateCompanionBuilder,
          (MainTargetRow, $$MainTargetsTableReferences),
          MainTargetRow,
          PrefetchHooks Function({
            bool userId,
            bool subTargetsRefs,
            bool sectionsRefs,
          })
        > {
  $$MainTargetsTableTableManager(_$AppDatabase db, $MainTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MainTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MainTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MainTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> vision = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => MainTargetsCompanion(
                id: id,
                userId: userId,
                vision: vision,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required String vision,
                required String status,
              }) => MainTargetsCompanion.insert(
                id: id,
                userId: userId,
                vision: vision,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MainTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userId = false, subTargetsRefs = false, sectionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subTargetsRefs) db.subTargets,
                    if (sectionsRefs) db.sections,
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
                        if (userId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userId,
                                    referencedTable:
                                        $$MainTargetsTableReferences
                                            ._userIdTable(db),
                                    referencedColumn:
                                        $$MainTargetsTableReferences
                                            ._userIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subTargetsRefs)
                        await $_getPrefetchedData<
                          MainTargetRow,
                          $MainTargetsTable,
                          SubTargetRow
                        >(
                          currentTable: table,
                          referencedTable: $$MainTargetsTableReferences
                              ._subTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MainTargetsTableReferences(
                                db,
                                table,
                                p0,
                              ).subTargetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.mainTargetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (sectionsRefs)
                        await $_getPrefetchedData<
                          MainTargetRow,
                          $MainTargetsTable,
                          SectionRow
                        >(
                          currentTable: table,
                          referencedTable: $$MainTargetsTableReferences
                              ._sectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MainTargetsTableReferences(
                                db,
                                table,
                                p0,
                              ).sectionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.mainTargetId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MainTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MainTargetsTable,
      MainTargetRow,
      $$MainTargetsTableFilterComposer,
      $$MainTargetsTableOrderingComposer,
      $$MainTargetsTableAnnotationComposer,
      $$MainTargetsTableCreateCompanionBuilder,
      $$MainTargetsTableUpdateCompanionBuilder,
      (MainTargetRow, $$MainTargetsTableReferences),
      MainTargetRow,
      PrefetchHooks Function({
        bool userId,
        bool subTargetsRefs,
        bool sectionsRefs,
      })
    >;
typedef $$SubTargetsTableCreateCompanionBuilder =
    SubTargetsCompanion Function({
      Value<int> id,
      required int mainTargetId,
      Value<String?> vision,
      required int goalConsecutiveCount,
    });
typedef $$SubTargetsTableUpdateCompanionBuilder =
    SubTargetsCompanion Function({
      Value<int> id,
      Value<int> mainTargetId,
      Value<String?> vision,
      Value<int> goalConsecutiveCount,
    });

final class $$SubTargetsTableReferences
    extends BaseReferences<_$AppDatabase, $SubTargetsTable, SubTargetRow> {
  $$SubTargetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MainTargetsTable _mainTargetIdTable(_$AppDatabase db) =>
      db.mainTargets.createAlias(
        $_aliasNameGenerator(db.subTargets.mainTargetId, db.mainTargets.id),
      );

  $$MainTargetsTableProcessedTableManager get mainTargetId {
    final $_column = $_itemColumn<int>('main_target_id')!;

    final manager = $$MainTargetsTableTableManager(
      $_db,
      $_db.mainTargets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mainTargetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SectionsTable, List<SectionRow>>
  _sectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sections,
    aliasName: $_aliasNameGenerator(
      db.subTargets.id,
      db.sections.destinationSubTargetId,
    ),
  );

  $$SectionsTableProcessedTableManager get sectionsRefs {
    final manager = $$SectionsTableTableManager($_db, $_db.sections).filter(
      (f) => f.destinationSubTargetId.id.sqlEquals($_itemColumn<int>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_sectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $SubTargetsTable> {
  $$SubTargetsTableFilterComposer({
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

  ColumnFilters<String> get vision => $composableBuilder(
    column: $table.vision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => ColumnFilters(column),
  );

  $$MainTargetsTableFilterComposer get mainTargetId {
    final $$MainTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableFilterComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sectionsRefs(
    Expression<bool> Function($$SectionsTableFilterComposer f) f,
  ) {
    final $$SectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.destinationSubTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableFilterComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubTargetsTable> {
  $$SubTargetsTableOrderingComposer({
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

  ColumnOrderings<String> get vision => $composableBuilder(
    column: $table.vision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$MainTargetsTableOrderingComposer get mainTargetId {
    final $$MainTargetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableOrderingComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubTargetsTable> {
  $$SubTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vision =>
      $composableBuilder(column: $table.vision, builder: (column) => column);

  GeneratedColumn<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => column,
  );

  $$MainTargetsTableAnnotationComposer get mainTargetId {
    final $$MainTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sectionsRefs<T extends Object>(
    Expression<T> Function($$SectionsTableAnnotationComposer a) f,
  ) {
    final $$SectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.destinationSubTargetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubTargetsTable,
          SubTargetRow,
          $$SubTargetsTableFilterComposer,
          $$SubTargetsTableOrderingComposer,
          $$SubTargetsTableAnnotationComposer,
          $$SubTargetsTableCreateCompanionBuilder,
          $$SubTargetsTableUpdateCompanionBuilder,
          (SubTargetRow, $$SubTargetsTableReferences),
          SubTargetRow,
          PrefetchHooks Function({bool mainTargetId, bool sectionsRefs})
        > {
  $$SubTargetsTableTableManager(_$AppDatabase db, $SubTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mainTargetId = const Value.absent(),
                Value<String?> vision = const Value.absent(),
                Value<int> goalConsecutiveCount = const Value.absent(),
              }) => SubTargetsCompanion(
                id: id,
                mainTargetId: mainTargetId,
                vision: vision,
                goalConsecutiveCount: goalConsecutiveCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mainTargetId,
                Value<String?> vision = const Value.absent(),
                required int goalConsecutiveCount,
              }) => SubTargetsCompanion.insert(
                id: id,
                mainTargetId: mainTargetId,
                vision: vision,
                goalConsecutiveCount: goalConsecutiveCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SubTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({mainTargetId = false, sectionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (sectionsRefs) db.sections],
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
                        if (mainTargetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.mainTargetId,
                                    referencedTable: $$SubTargetsTableReferences
                                        ._mainTargetIdTable(db),
                                    referencedColumn:
                                        $$SubTargetsTableReferences
                                            ._mainTargetIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sectionsRefs)
                        await $_getPrefetchedData<
                          SubTargetRow,
                          $SubTargetsTable,
                          SectionRow
                        >(
                          currentTable: table,
                          referencedTable: $$SubTargetsTableReferences
                              ._sectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubTargetsTableReferences(
                                db,
                                table,
                                p0,
                              ).sectionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.destinationSubTargetId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubTargetsTable,
      SubTargetRow,
      $$SubTargetsTableFilterComposer,
      $$SubTargetsTableOrderingComposer,
      $$SubTargetsTableAnnotationComposer,
      $$SubTargetsTableCreateCompanionBuilder,
      $$SubTargetsTableUpdateCompanionBuilder,
      (SubTargetRow, $$SubTargetsTableReferences),
      SubTargetRow,
      PrefetchHooks Function({bool mainTargetId, bool sectionsRefs})
    >;
typedef $$SectionsTableCreateCompanionBuilder =
    SectionsCompanion Function({
      Value<int> id,
      required int mainTargetId,
      required int stage,
      Value<int?> destinationSubTargetId,
      Value<int?> goalConsecutiveCount,
      required int consecutiveCount,
      required int accumulatedMissCount,
      required int allowedMissCount,
      required int lowestStageReliefCount,
      required String status,
      required bool destinationAchieved,
      Value<String?> overdueFoldedThrough,
    });
typedef $$SectionsTableUpdateCompanionBuilder =
    SectionsCompanion Function({
      Value<int> id,
      Value<int> mainTargetId,
      Value<int> stage,
      Value<int?> destinationSubTargetId,
      Value<int?> goalConsecutiveCount,
      Value<int> consecutiveCount,
      Value<int> accumulatedMissCount,
      Value<int> allowedMissCount,
      Value<int> lowestStageReliefCount,
      Value<String> status,
      Value<bool> destinationAchieved,
      Value<String?> overdueFoldedThrough,
    });

final class $$SectionsTableReferences
    extends BaseReferences<_$AppDatabase, $SectionsTable, SectionRow> {
  $$SectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MainTargetsTable _mainTargetIdTable(_$AppDatabase db) =>
      db.mainTargets.createAlias(
        $_aliasNameGenerator(db.sections.mainTargetId, db.mainTargets.id),
      );

  $$MainTargetsTableProcessedTableManager get mainTargetId {
    final $_column = $_itemColumn<int>('main_target_id')!;

    final manager = $$MainTargetsTableTableManager(
      $_db,
      $_db.mainTargets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mainTargetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubTargetsTable _destinationSubTargetIdTable(_$AppDatabase db) =>
      db.subTargets.createAlias(
        $_aliasNameGenerator(
          db.sections.destinationSubTargetId,
          db.subTargets.id,
        ),
      );

  $$SubTargetsTableProcessedTableManager? get destinationSubTargetId {
    final $_column = $_itemColumn<int>('destination_sub_target_id');
    if ($_column == null) return null;
    final manager = $$SubTargetsTableTableManager(
      $_db,
      $_db.subTargets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _destinationSubTargetIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ActionsTable, List<ActionRow>> _actionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.actions,
    aliasName: $_aliasNameGenerator(db.sections.id, db.actions.sectionId),
  );

  $$ActionsTableProcessedTableManager get actionsRefs {
    final manager = $$ActionsTableTableManager(
      $_db,
      $_db.actions,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_actionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduledSessionsTable, List<ScheduledSessionRow>>
  _scheduledSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledSessions,
        aliasName: $_aliasNameGenerator(
          db.sections.id,
          db.scheduledSessions.sectionId,
        ),
      );

  $$ScheduledSessionsTableProcessedTableManager get scheduledSessionsRefs {
    final manager = $$ScheduledSessionsTableTableManager(
      $_db,
      $_db.scheduledSessions,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduledSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SectionsTableFilterComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableFilterComposer({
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

  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveCount => $composableBuilder(
    column: $table.consecutiveCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accumulatedMissCount => $composableBuilder(
    column: $table.accumulatedMissCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allowedMissCount => $composableBuilder(
    column: $table.allowedMissCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowestStageReliefCount => $composableBuilder(
    column: $table.lowestStageReliefCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get destinationAchieved => $composableBuilder(
    column: $table.destinationAchieved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overdueFoldedThrough => $composableBuilder(
    column: $table.overdueFoldedThrough,
    builder: (column) => ColumnFilters(column),
  );

  $$MainTargetsTableFilterComposer get mainTargetId {
    final $$MainTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableFilterComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubTargetsTableFilterComposer get destinationSubTargetId {
    final $$SubTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationSubTargetId,
      referencedTable: $db.subTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubTargetsTableFilterComposer(
            $db: $db,
            $table: $db.subTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> actionsRefs(
    Expression<bool> Function($$ActionsTableFilterComposer f) f,
  ) {
    final $$ActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableFilterComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduledSessionsRefs(
    Expression<bool> Function($$ScheduledSessionsTableFilterComposer f) f,
  ) {
    final $$ScheduledSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduledSessions,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduledSessionsTableFilterComposer(
            $db: $db,
            $table: $db.scheduledSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableOrderingComposer({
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

  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveCount => $composableBuilder(
    column: $table.consecutiveCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accumulatedMissCount => $composableBuilder(
    column: $table.accumulatedMissCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allowedMissCount => $composableBuilder(
    column: $table.allowedMissCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowestStageReliefCount => $composableBuilder(
    column: $table.lowestStageReliefCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get destinationAchieved => $composableBuilder(
    column: $table.destinationAchieved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overdueFoldedThrough => $composableBuilder(
    column: $table.overdueFoldedThrough,
    builder: (column) => ColumnOrderings(column),
  );

  $$MainTargetsTableOrderingComposer get mainTargetId {
    final $$MainTargetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableOrderingComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubTargetsTableOrderingComposer get destinationSubTargetId {
    final $$SubTargetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationSubTargetId,
      referencedTable: $db.subTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubTargetsTableOrderingComposer(
            $db: $db,
            $table: $db.subTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SectionsTable> {
  $$SectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get goalConsecutiveCount => $composableBuilder(
    column: $table.goalConsecutiveCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get consecutiveCount => $composableBuilder(
    column: $table.consecutiveCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accumulatedMissCount => $composableBuilder(
    column: $table.accumulatedMissCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get allowedMissCount => $composableBuilder(
    column: $table.allowedMissCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lowestStageReliefCount => $composableBuilder(
    column: $table.lowestStageReliefCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get destinationAchieved => $composableBuilder(
    column: $table.destinationAchieved,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overdueFoldedThrough => $composableBuilder(
    column: $table.overdueFoldedThrough,
    builder: (column) => column,
  );

  $$MainTargetsTableAnnotationComposer get mainTargetId {
    final $$MainTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mainTargetId,
      referencedTable: $db.mainTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MainTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mainTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubTargetsTableAnnotationComposer get destinationSubTargetId {
    final $$SubTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationSubTargetId,
      referencedTable: $db.subTargets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.subTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> actionsRefs<T extends Object>(
    Expression<T> Function($$ActionsTableAnnotationComposer a) f,
  ) {
    final $$ActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scheduledSessionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledSessionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduledSessions,
          getReferencedColumn: (t) => t.sectionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SectionsTable,
          SectionRow,
          $$SectionsTableFilterComposer,
          $$SectionsTableOrderingComposer,
          $$SectionsTableAnnotationComposer,
          $$SectionsTableCreateCompanionBuilder,
          $$SectionsTableUpdateCompanionBuilder,
          (SectionRow, $$SectionsTableReferences),
          SectionRow,
          PrefetchHooks Function({
            bool mainTargetId,
            bool destinationSubTargetId,
            bool actionsRefs,
            bool scheduledSessionsRefs,
          })
        > {
  $$SectionsTableTableManager(_$AppDatabase db, $SectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> mainTargetId = const Value.absent(),
                Value<int> stage = const Value.absent(),
                Value<int?> destinationSubTargetId = const Value.absent(),
                Value<int?> goalConsecutiveCount = const Value.absent(),
                Value<int> consecutiveCount = const Value.absent(),
                Value<int> accumulatedMissCount = const Value.absent(),
                Value<int> allowedMissCount = const Value.absent(),
                Value<int> lowestStageReliefCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> destinationAchieved = const Value.absent(),
                Value<String?> overdueFoldedThrough = const Value.absent(),
              }) => SectionsCompanion(
                id: id,
                mainTargetId: mainTargetId,
                stage: stage,
                destinationSubTargetId: destinationSubTargetId,
                goalConsecutiveCount: goalConsecutiveCount,
                consecutiveCount: consecutiveCount,
                accumulatedMissCount: accumulatedMissCount,
                allowedMissCount: allowedMissCount,
                lowestStageReliefCount: lowestStageReliefCount,
                status: status,
                destinationAchieved: destinationAchieved,
                overdueFoldedThrough: overdueFoldedThrough,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int mainTargetId,
                required int stage,
                Value<int?> destinationSubTargetId = const Value.absent(),
                Value<int?> goalConsecutiveCount = const Value.absent(),
                required int consecutiveCount,
                required int accumulatedMissCount,
                required int allowedMissCount,
                required int lowestStageReliefCount,
                required String status,
                required bool destinationAchieved,
                Value<String?> overdueFoldedThrough = const Value.absent(),
              }) => SectionsCompanion.insert(
                id: id,
                mainTargetId: mainTargetId,
                stage: stage,
                destinationSubTargetId: destinationSubTargetId,
                goalConsecutiveCount: goalConsecutiveCount,
                consecutiveCount: consecutiveCount,
                accumulatedMissCount: accumulatedMissCount,
                allowedMissCount: allowedMissCount,
                lowestStageReliefCount: lowestStageReliefCount,
                status: status,
                destinationAchieved: destinationAchieved,
                overdueFoldedThrough: overdueFoldedThrough,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                mainTargetId = false,
                destinationSubTargetId = false,
                actionsRefs = false,
                scheduledSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (actionsRefs) db.actions,
                    if (scheduledSessionsRefs) db.scheduledSessions,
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
                        if (mainTargetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.mainTargetId,
                                    referencedTable: $$SectionsTableReferences
                                        ._mainTargetIdTable(db),
                                    referencedColumn: $$SectionsTableReferences
                                        ._mainTargetIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (destinationSubTargetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.destinationSubTargetId,
                                    referencedTable: $$SectionsTableReferences
                                        ._destinationSubTargetIdTable(db),
                                    referencedColumn: $$SectionsTableReferences
                                        ._destinationSubTargetIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (actionsRefs)
                        await $_getPrefetchedData<
                          SectionRow,
                          $SectionsTable,
                          ActionRow
                        >(
                          currentTable: table,
                          referencedTable: $$SectionsTableReferences
                              ._actionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).actionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sectionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (scheduledSessionsRefs)
                        await $_getPrefetchedData<
                          SectionRow,
                          $SectionsTable,
                          ScheduledSessionRow
                        >(
                          currentTable: table,
                          referencedTable: $$SectionsTableReferences
                              ._scheduledSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledSessionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sectionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SectionsTable,
      SectionRow,
      $$SectionsTableFilterComposer,
      $$SectionsTableOrderingComposer,
      $$SectionsTableAnnotationComposer,
      $$SectionsTableCreateCompanionBuilder,
      $$SectionsTableUpdateCompanionBuilder,
      (SectionRow, $$SectionsTableReferences),
      SectionRow,
      PrefetchHooks Function({
        bool mainTargetId,
        bool destinationSubTargetId,
        bool actionsRefs,
        bool scheduledSessionsRefs,
      })
    >;
typedef $$ActionsTableCreateCompanionBuilder =
    ActionsCompanion Function({
      Value<String?> definitionStartTime,
      Value<String?> definitionStartText,
      Value<String?> definitionCompletionTime,
      Value<String?> definitionCompletionText,
      Value<String?> definitionPlace,
      required int definitionIntervalDays,
      required String definitionContent,
      required bool definitionNotificationEnabled,
      Value<int?> definitionRemindLeadMinutes,
      Value<String?> definitionNotificationTime,
      Value<int> id,
      required int sectionId,
      required String startOn,
      required String scheduleAnchorOn,
    });
typedef $$ActionsTableUpdateCompanionBuilder =
    ActionsCompanion Function({
      Value<String?> definitionStartTime,
      Value<String?> definitionStartText,
      Value<String?> definitionCompletionTime,
      Value<String?> definitionCompletionText,
      Value<String?> definitionPlace,
      Value<int> definitionIntervalDays,
      Value<String> definitionContent,
      Value<bool> definitionNotificationEnabled,
      Value<int?> definitionRemindLeadMinutes,
      Value<String?> definitionNotificationTime,
      Value<int> id,
      Value<int> sectionId,
      Value<String> startOn,
      Value<String> scheduleAnchorOn,
    });

final class $$ActionsTableReferences
    extends BaseReferences<_$AppDatabase, $ActionsTable, ActionRow> {
  $$ActionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SectionsTable _sectionIdTable(_$AppDatabase db) => db.sections
      .createAlias($_aliasNameGenerator(db.actions.sectionId, db.sections.id));

  $$SectionsTableProcessedTableManager get sectionId {
    final $_column = $_itemColumn<int>('section_id')!;

    final manager = $$SectionsTableTableManager(
      $_db,
      $_db.sections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ReminderNotificationsTable,
    List<ReminderNotificationRow>
  >
  _reminderNotificationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reminderNotifications,
        aliasName: $_aliasNameGenerator(
          db.actions.id,
          db.reminderNotifications.actionId,
        ),
      );

  $$ReminderNotificationsTableProcessedTableManager
  get reminderNotificationsRefs {
    final manager = $$ReminderNotificationsTableTableManager(
      $_db,
      $_db.reminderNotifications,
    ).filter((f) => f.actionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reminderNotificationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduledSessionsTable, List<ScheduledSessionRow>>
  _scheduledSessionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledSessions,
        aliasName: $_aliasNameGenerator(
          db.actions.id,
          db.scheduledSessions.actionId,
        ),
      );

  $$ScheduledSessionsTableProcessedTableManager get scheduledSessionsRefs {
    final manager = $$ScheduledSessionsTableTableManager(
      $_db,
      $_db.scheduledSessions,
    ).filter((f) => f.actionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduledSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ActionsTableFilterComposer
    extends Composer<_$AppDatabase, $ActionsTable> {
  $$ActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleAnchorOn => $composableBuilder(
    column: $table.scheduleAnchorOn,
    builder: (column) => ColumnFilters(column),
  );

  $$SectionsTableFilterComposer get sectionId {
    final $$SectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableFilterComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reminderNotificationsRefs(
    Expression<bool> Function($$ReminderNotificationsTableFilterComposer f) f,
  ) {
    final $$ReminderNotificationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderNotifications,
          getReferencedColumn: (t) => t.actionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderNotificationsTableFilterComposer(
                $db: $db,
                $table: $db.reminderNotifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> scheduledSessionsRefs(
    Expression<bool> Function($$ScheduledSessionsTableFilterComposer f) f,
  ) {
    final $$ScheduledSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduledSessions,
      getReferencedColumn: (t) => t.actionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduledSessionsTableFilterComposer(
            $db: $db,
            $table: $db.scheduledSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ActionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActionsTable> {
  $$ActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleAnchorOn => $composableBuilder(
    column: $table.scheduleAnchorOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$SectionsTableOrderingComposer get sectionId {
    final $$SectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableOrderingComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ActionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActionsTable> {
  $$ActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => column,
  );

  GeneratedColumn<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startOn =>
      $composableBuilder(column: $table.startOn, builder: (column) => column);

  GeneratedColumn<String> get scheduleAnchorOn => $composableBuilder(
    column: $table.scheduleAnchorOn,
    builder: (column) => column,
  );

  $$SectionsTableAnnotationComposer get sectionId {
    final $$SectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reminderNotificationsRefs<T extends Object>(
    Expression<T> Function($$ReminderNotificationsTableAnnotationComposer a) f,
  ) {
    final $$ReminderNotificationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reminderNotifications,
          getReferencedColumn: (t) => t.actionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReminderNotificationsTableAnnotationComposer(
                $db: $db,
                $table: $db.reminderNotifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduledSessionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledSessionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduledSessions,
          getReferencedColumn: (t) => t.actionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ActionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActionsTable,
          ActionRow,
          $$ActionsTableFilterComposer,
          $$ActionsTableOrderingComposer,
          $$ActionsTableAnnotationComposer,
          $$ActionsTableCreateCompanionBuilder,
          $$ActionsTableUpdateCompanionBuilder,
          (ActionRow, $$ActionsTableReferences),
          ActionRow,
          PrefetchHooks Function({
            bool sectionId,
            bool reminderNotificationsRefs,
            bool scheduledSessionsRefs,
          })
        > {
  $$ActionsTableTableManager(_$AppDatabase db, $ActionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> definitionStartTime = const Value.absent(),
                Value<String?> definitionStartText = const Value.absent(),
                Value<String?> definitionCompletionTime = const Value.absent(),
                Value<String?> definitionCompletionText = const Value.absent(),
                Value<String?> definitionPlace = const Value.absent(),
                Value<int> definitionIntervalDays = const Value.absent(),
                Value<String> definitionContent = const Value.absent(),
                Value<bool> definitionNotificationEnabled =
                    const Value.absent(),
                Value<int?> definitionRemindLeadMinutes = const Value.absent(),
                Value<String?> definitionNotificationTime =
                    const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> sectionId = const Value.absent(),
                Value<String> startOn = const Value.absent(),
                Value<String> scheduleAnchorOn = const Value.absent(),
              }) => ActionsCompanion(
                definitionStartTime: definitionStartTime,
                definitionStartText: definitionStartText,
                definitionCompletionTime: definitionCompletionTime,
                definitionCompletionText: definitionCompletionText,
                definitionPlace: definitionPlace,
                definitionIntervalDays: definitionIntervalDays,
                definitionContent: definitionContent,
                definitionNotificationEnabled: definitionNotificationEnabled,
                definitionRemindLeadMinutes: definitionRemindLeadMinutes,
                definitionNotificationTime: definitionNotificationTime,
                id: id,
                sectionId: sectionId,
                startOn: startOn,
                scheduleAnchorOn: scheduleAnchorOn,
              ),
          createCompanionCallback:
              ({
                Value<String?> definitionStartTime = const Value.absent(),
                Value<String?> definitionStartText = const Value.absent(),
                Value<String?> definitionCompletionTime = const Value.absent(),
                Value<String?> definitionCompletionText = const Value.absent(),
                Value<String?> definitionPlace = const Value.absent(),
                required int definitionIntervalDays,
                required String definitionContent,
                required bool definitionNotificationEnabled,
                Value<int?> definitionRemindLeadMinutes = const Value.absent(),
                Value<String?> definitionNotificationTime =
                    const Value.absent(),
                Value<int> id = const Value.absent(),
                required int sectionId,
                required String startOn,
                required String scheduleAnchorOn,
              }) => ActionsCompanion.insert(
                definitionStartTime: definitionStartTime,
                definitionStartText: definitionStartText,
                definitionCompletionTime: definitionCompletionTime,
                definitionCompletionText: definitionCompletionText,
                definitionPlace: definitionPlace,
                definitionIntervalDays: definitionIntervalDays,
                definitionContent: definitionContent,
                definitionNotificationEnabled: definitionNotificationEnabled,
                definitionRemindLeadMinutes: definitionRemindLeadMinutes,
                definitionNotificationTime: definitionNotificationTime,
                id: id,
                sectionId: sectionId,
                startOn: startOn,
                scheduleAnchorOn: scheduleAnchorOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ActionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sectionId = false,
                reminderNotificationsRefs = false,
                scheduledSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reminderNotificationsRefs) db.reminderNotifications,
                    if (scheduledSessionsRefs) db.scheduledSessions,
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
                        if (sectionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sectionId,
                                    referencedTable: $$ActionsTableReferences
                                        ._sectionIdTable(db),
                                    referencedColumn: $$ActionsTableReferences
                                        ._sectionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reminderNotificationsRefs)
                        await $_getPrefetchedData<
                          ActionRow,
                          $ActionsTable,
                          ReminderNotificationRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActionsTableReferences
                              ._reminderNotificationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActionsTableReferences(
                                db,
                                table,
                                p0,
                              ).reminderNotificationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.actionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (scheduledSessionsRefs)
                        await $_getPrefetchedData<
                          ActionRow,
                          $ActionsTable,
                          ScheduledSessionRow
                        >(
                          currentTable: table,
                          referencedTable: $$ActionsTableReferences
                              ._scheduledSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ActionsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledSessionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.actionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActionsTable,
      ActionRow,
      $$ActionsTableFilterComposer,
      $$ActionsTableOrderingComposer,
      $$ActionsTableAnnotationComposer,
      $$ActionsTableCreateCompanionBuilder,
      $$ActionsTableUpdateCompanionBuilder,
      (ActionRow, $$ActionsTableReferences),
      ActionRow,
      PrefetchHooks Function({
        bool sectionId,
        bool reminderNotificationsRefs,
        bool scheduledSessionsRefs,
      })
    >;
typedef $$ReminderNotificationsTableCreateCompanionBuilder =
    ReminderNotificationsCompanion Function({
      Value<int> id,
      required int actionId,
      required String title,
      required String body,
      required String notifyAt,
    });
typedef $$ReminderNotificationsTableUpdateCompanionBuilder =
    ReminderNotificationsCompanion Function({
      Value<int> id,
      Value<int> actionId,
      Value<String> title,
      Value<String> body,
      Value<String> notifyAt,
    });

final class $$ReminderNotificationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReminderNotificationsTable,
          ReminderNotificationRow
        > {
  $$ReminderNotificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ActionsTable _actionIdTable(_$AppDatabase db) =>
      db.actions.createAlias(
        $_aliasNameGenerator(db.reminderNotifications.actionId, db.actions.id),
      );

  $$ActionsTableProcessedTableManager get actionId {
    final $_column = $_itemColumn<int>('action_id')!;

    final manager = $$ActionsTableTableManager(
      $_db,
      $_db.actions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReminderNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyAt => $composableBuilder(
    column: $table.notifyAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ActionsTableFilterComposer get actionId {
    final $$ActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableFilterComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyAt => $composableBuilder(
    column: $table.notifyAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ActionsTableOrderingComposer get actionId {
    final $$ActionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableOrderingComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderNotificationsTable> {
  $$ReminderNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get notifyAt =>
      $composableBuilder(column: $table.notifyAt, builder: (column) => column);

  $$ActionsTableAnnotationComposer get actionId {
    final $$ActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderNotificationsTable,
          ReminderNotificationRow,
          $$ReminderNotificationsTableFilterComposer,
          $$ReminderNotificationsTableOrderingComposer,
          $$ReminderNotificationsTableAnnotationComposer,
          $$ReminderNotificationsTableCreateCompanionBuilder,
          $$ReminderNotificationsTableUpdateCompanionBuilder,
          (ReminderNotificationRow, $$ReminderNotificationsTableReferences),
          ReminderNotificationRow,
          PrefetchHooks Function({bool actionId})
        > {
  $$ReminderNotificationsTableTableManager(
    _$AppDatabase db,
    $ReminderNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderNotificationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReminderNotificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReminderNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> actionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> notifyAt = const Value.absent(),
              }) => ReminderNotificationsCompanion(
                id: id,
                actionId: actionId,
                title: title,
                body: body,
                notifyAt: notifyAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int actionId,
                required String title,
                required String body,
                required String notifyAt,
              }) => ReminderNotificationsCompanion.insert(
                id: id,
                actionId: actionId,
                title: title,
                body: body,
                notifyAt: notifyAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReminderNotificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({actionId = false}) {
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
                    if (actionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.actionId,
                                referencedTable:
                                    $$ReminderNotificationsTableReferences
                                        ._actionIdTable(db),
                                referencedColumn:
                                    $$ReminderNotificationsTableReferences
                                        ._actionIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ReminderNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderNotificationsTable,
      ReminderNotificationRow,
      $$ReminderNotificationsTableFilterComposer,
      $$ReminderNotificationsTableOrderingComposer,
      $$ReminderNotificationsTableAnnotationComposer,
      $$ReminderNotificationsTableCreateCompanionBuilder,
      $$ReminderNotificationsTableUpdateCompanionBuilder,
      (ReminderNotificationRow, $$ReminderNotificationsTableReferences),
      ReminderNotificationRow,
      PrefetchHooks Function({bool actionId})
    >;
typedef $$ScheduledSessionsTableCreateCompanionBuilder =
    ScheduledSessionsCompanion Function({
      Value<String?> definitionStartTime,
      Value<String?> definitionStartText,
      Value<String?> definitionCompletionTime,
      Value<String?> definitionCompletionText,
      Value<String?> definitionPlace,
      required int definitionIntervalDays,
      required String definitionContent,
      required bool definitionNotificationEnabled,
      Value<int?> definitionRemindLeadMinutes,
      Value<String?> definitionNotificationTime,
      Value<int> id,
      required int userId,
      Value<int?> sectionId,
      Value<int?> actionId,
      required String executedOn,
      Value<String?> startTime,
      Value<String?> completionTime,
      required String status,
      Value<String?> completionPath,
    });
typedef $$ScheduledSessionsTableUpdateCompanionBuilder =
    ScheduledSessionsCompanion Function({
      Value<String?> definitionStartTime,
      Value<String?> definitionStartText,
      Value<String?> definitionCompletionTime,
      Value<String?> definitionCompletionText,
      Value<String?> definitionPlace,
      Value<int> definitionIntervalDays,
      Value<String> definitionContent,
      Value<bool> definitionNotificationEnabled,
      Value<int?> definitionRemindLeadMinutes,
      Value<String?> definitionNotificationTime,
      Value<int> id,
      Value<int> userId,
      Value<int?> sectionId,
      Value<int?> actionId,
      Value<String> executedOn,
      Value<String?> startTime,
      Value<String?> completionTime,
      Value<String> status,
      Value<String?> completionPath,
    });

final class $$ScheduledSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScheduledSessionsTable,
          ScheduledSessionRow
        > {
  $$ScheduledSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) => db.users.createAlias(
    $_aliasNameGenerator(db.scheduledSessions.userId, db.users.id),
  );

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SectionsTable _sectionIdTable(_$AppDatabase db) =>
      db.sections.createAlias(
        $_aliasNameGenerator(db.scheduledSessions.sectionId, db.sections.id),
      );

  $$SectionsTableProcessedTableManager? get sectionId {
    final $_column = $_itemColumn<int>('section_id');
    if ($_column == null) return null;
    final manager = $$SectionsTableTableManager(
      $_db,
      $_db.sections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ActionsTable _actionIdTable(_$AppDatabase db) =>
      db.actions.createAlias(
        $_aliasNameGenerator(db.scheduledSessions.actionId, db.actions.id),
      );

  $$ActionsTableProcessedTableManager? get actionId {
    final $_column = $_itemColumn<int>('action_id');
    if ($_column == null) return null;
    final manager = $$ActionsTableTableManager(
      $_db,
      $_db.actions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_actionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduledSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduledSessionsTable> {
  $$ScheduledSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executedOn => $composableBuilder(
    column: $table.executedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionTime => $composableBuilder(
    column: $table.completionTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionPath => $composableBuilder(
    column: $table.completionPath,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SectionsTableFilterComposer get sectionId {
    final $$SectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableFilterComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActionsTableFilterComposer get actionId {
    final $$ActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableFilterComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduledSessionsTable> {
  $$ScheduledSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executedOn => $composableBuilder(
    column: $table.executedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionTime => $composableBuilder(
    column: $table.completionTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionPath => $composableBuilder(
    column: $table.completionPath,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SectionsTableOrderingComposer get sectionId {
    final $$SectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableOrderingComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActionsTableOrderingComposer get actionId {
    final $$ActionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableOrderingComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduledSessionsTable> {
  $$ScheduledSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get definitionStartTime => $composableBuilder(
    column: $table.definitionStartTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionStartText => $composableBuilder(
    column: $table.definitionStartText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionCompletionTime => $composableBuilder(
    column: $table.definitionCompletionTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionCompletionText => $composableBuilder(
    column: $table.definitionCompletionText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionPlace => $composableBuilder(
    column: $table.definitionPlace,
    builder: (column) => column,
  );

  GeneratedColumn<int> get definitionIntervalDays => $composableBuilder(
    column: $table.definitionIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionContent => $composableBuilder(
    column: $table.definitionContent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get definitionNotificationEnabled => $composableBuilder(
    column: $table.definitionNotificationEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get definitionRemindLeadMinutes => $composableBuilder(
    column: $table.definitionRemindLeadMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionNotificationTime => $composableBuilder(
    column: $table.definitionNotificationTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get executedOn => $composableBuilder(
    column: $table.executedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get completionTime => $composableBuilder(
    column: $table.completionTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get completionPath => $composableBuilder(
    column: $table.completionPath,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SectionsTableAnnotationComposer get sectionId {
    final $$SectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.sections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ActionsTableAnnotationComposer get actionId {
    final $$ActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.actionId,
      referencedTable: $db.actions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.actions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduledSessionsTable,
          ScheduledSessionRow,
          $$ScheduledSessionsTableFilterComposer,
          $$ScheduledSessionsTableOrderingComposer,
          $$ScheduledSessionsTableAnnotationComposer,
          $$ScheduledSessionsTableCreateCompanionBuilder,
          $$ScheduledSessionsTableUpdateCompanionBuilder,
          (ScheduledSessionRow, $$ScheduledSessionsTableReferences),
          ScheduledSessionRow,
          PrefetchHooks Function({bool userId, bool sectionId, bool actionId})
        > {
  $$ScheduledSessionsTableTableManager(
    _$AppDatabase db,
    $ScheduledSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduledSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduledSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduledSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String?> definitionStartTime = const Value.absent(),
                Value<String?> definitionStartText = const Value.absent(),
                Value<String?> definitionCompletionTime = const Value.absent(),
                Value<String?> definitionCompletionText = const Value.absent(),
                Value<String?> definitionPlace = const Value.absent(),
                Value<int> definitionIntervalDays = const Value.absent(),
                Value<String> definitionContent = const Value.absent(),
                Value<bool> definitionNotificationEnabled =
                    const Value.absent(),
                Value<int?> definitionRemindLeadMinutes = const Value.absent(),
                Value<String?> definitionNotificationTime =
                    const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<int?> sectionId = const Value.absent(),
                Value<int?> actionId = const Value.absent(),
                Value<String> executedOn = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String?> completionTime = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> completionPath = const Value.absent(),
              }) => ScheduledSessionsCompanion(
                definitionStartTime: definitionStartTime,
                definitionStartText: definitionStartText,
                definitionCompletionTime: definitionCompletionTime,
                definitionCompletionText: definitionCompletionText,
                definitionPlace: definitionPlace,
                definitionIntervalDays: definitionIntervalDays,
                definitionContent: definitionContent,
                definitionNotificationEnabled: definitionNotificationEnabled,
                definitionRemindLeadMinutes: definitionRemindLeadMinutes,
                definitionNotificationTime: definitionNotificationTime,
                id: id,
                userId: userId,
                sectionId: sectionId,
                actionId: actionId,
                executedOn: executedOn,
                startTime: startTime,
                completionTime: completionTime,
                status: status,
                completionPath: completionPath,
              ),
          createCompanionCallback:
              ({
                Value<String?> definitionStartTime = const Value.absent(),
                Value<String?> definitionStartText = const Value.absent(),
                Value<String?> definitionCompletionTime = const Value.absent(),
                Value<String?> definitionCompletionText = const Value.absent(),
                Value<String?> definitionPlace = const Value.absent(),
                required int definitionIntervalDays,
                required String definitionContent,
                required bool definitionNotificationEnabled,
                Value<int?> definitionRemindLeadMinutes = const Value.absent(),
                Value<String?> definitionNotificationTime =
                    const Value.absent(),
                Value<int> id = const Value.absent(),
                required int userId,
                Value<int?> sectionId = const Value.absent(),
                Value<int?> actionId = const Value.absent(),
                required String executedOn,
                Value<String?> startTime = const Value.absent(),
                Value<String?> completionTime = const Value.absent(),
                required String status,
                Value<String?> completionPath = const Value.absent(),
              }) => ScheduledSessionsCompanion.insert(
                definitionStartTime: definitionStartTime,
                definitionStartText: definitionStartText,
                definitionCompletionTime: definitionCompletionTime,
                definitionCompletionText: definitionCompletionText,
                definitionPlace: definitionPlace,
                definitionIntervalDays: definitionIntervalDays,
                definitionContent: definitionContent,
                definitionNotificationEnabled: definitionNotificationEnabled,
                definitionRemindLeadMinutes: definitionRemindLeadMinutes,
                definitionNotificationTime: definitionNotificationTime,
                id: id,
                userId: userId,
                sectionId: sectionId,
                actionId: actionId,
                executedOn: executedOn,
                startTime: startTime,
                completionTime: completionTime,
                status: status,
                completionPath: completionPath,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ScheduledSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userId = false, sectionId = false, actionId = false}) {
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
                        if (userId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userId,
                                    referencedTable:
                                        $$ScheduledSessionsTableReferences
                                            ._userIdTable(db),
                                    referencedColumn:
                                        $$ScheduledSessionsTableReferences
                                            ._userIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (sectionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sectionId,
                                    referencedTable:
                                        $$ScheduledSessionsTableReferences
                                            ._sectionIdTable(db),
                                    referencedColumn:
                                        $$ScheduledSessionsTableReferences
                                            ._sectionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (actionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.actionId,
                                    referencedTable:
                                        $$ScheduledSessionsTableReferences
                                            ._actionIdTable(db),
                                    referencedColumn:
                                        $$ScheduledSessionsTableReferences
                                            ._actionIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$ScheduledSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduledSessionsTable,
      ScheduledSessionRow,
      $$ScheduledSessionsTableFilterComposer,
      $$ScheduledSessionsTableOrderingComposer,
      $$ScheduledSessionsTableAnnotationComposer,
      $$ScheduledSessionsTableCreateCompanionBuilder,
      $$ScheduledSessionsTableUpdateCompanionBuilder,
      (ScheduledSessionRow, $$ScheduledSessionsTableReferences),
      ScheduledSessionRow,
      PrefetchHooks Function({bool userId, bool sectionId, bool actionId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$MainTargetsTableTableManager get mainTargets =>
      $$MainTargetsTableTableManager(_db, _db.mainTargets);
  $$SubTargetsTableTableManager get subTargets =>
      $$SubTargetsTableTableManager(_db, _db.subTargets);
  $$SectionsTableTableManager get sections =>
      $$SectionsTableTableManager(_db, _db.sections);
  $$ActionsTableTableManager get actions =>
      $$ActionsTableTableManager(_db, _db.actions);
  $$ReminderNotificationsTableTableManager get reminderNotifications =>
      $$ReminderNotificationsTableTableManager(_db, _db.reminderNotifications);
  $$ScheduledSessionsTableTableManager get scheduledSessions =>
      $$ScheduledSessionsTableTableManager(_db, _db.scheduledSessions);
}
