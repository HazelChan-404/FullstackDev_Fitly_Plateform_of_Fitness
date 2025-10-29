// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTableTable extends UsersTable
    with TableInfo<$UsersTableTable, UsersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
      'avatar', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastLoginMeta =
      const VerificationMeta('lastLogin');
  @override
  late final GeneratedColumn<DateTime> lastLogin = GeneratedColumn<DateTime>(
      'last_login', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, email, name, avatar, createdAt, lastLogin];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users_table';
  @override
  VerificationContext validateIntegrity(Insertable<UsersTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(_avatarMeta,
          avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_login')) {
      context.handle(_lastLoginMeta,
          lastLogin.isAcceptableOrUnknown(data['last_login']!, _lastLoginMeta));
    } else if (isInserting) {
      context.missing(_lastLoginMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsersTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      avatar: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avatar']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      lastLogin: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_login'])!,
    );
  }

  @override
  $UsersTableTable createAlias(String alias) {
    return $UsersTableTable(attachedDatabase, alias);
  }
}

class UsersTableData extends DataClass implements Insertable<UsersTableData> {
  /// Firebase Auth UID - primary key
  final String id;

  /// User's email address from Firebase Auth
  final String email;

  /// User's display name
  final String name;

  /// Local file path for user avatar (optional)
  final String? avatar;

  /// Account creation timestamp
  final DateTime createdAt;

  /// Last login timestamp
  final DateTime lastLogin;
  const UsersTableData(
      {required this.id,
      required this.email,
      required this.name,
      this.avatar,
      required this.createdAt,
      required this.lastLogin});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_login'] = Variable<DateTime>(lastLogin);
    return map;
  }

  UsersTableCompanion toCompanion(bool nullToAbsent) {
    return UsersTableCompanion(
      id: Value(id),
      email: Value(email),
      name: Value(name),
      avatar:
          avatar == null && nullToAbsent ? const Value.absent() : Value(avatar),
      createdAt: Value(createdAt),
      lastLogin: Value(lastLogin),
    );
  }

  factory UsersTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsersTableData(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastLogin: serializer.fromJson<DateTime>(json['lastLogin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String?>(avatar),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastLogin': serializer.toJson<DateTime>(lastLogin),
    };
  }

  UsersTableData copyWith(
          {String? id,
          String? email,
          String? name,
          Value<String?> avatar = const Value.absent(),
          DateTime? createdAt,
          DateTime? lastLogin}) =>
      UsersTableData(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        avatar: avatar.present ? avatar.value : this.avatar,
        createdAt: createdAt ?? this.createdAt,
        lastLogin: lastLogin ?? this.lastLogin,
      );
  UsersTableData copyWithCompanion(UsersTableCompanion data) {
    return UsersTableData(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastLogin: data.lastLogin.present ? data.lastLogin.value : this.lastLogin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsersTableData(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLogin: $lastLogin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, email, name, avatar, createdAt, lastLogin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsersTableData &&
          other.id == this.id &&
          other.email == this.email &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.createdAt == this.createdAt &&
          other.lastLogin == this.lastLogin);
}

class UsersTableCompanion extends UpdateCompanion<UsersTableData> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastLogin;
  final Value<int> rowid;
  const UsersTableCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastLogin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersTableCompanion.insert({
    required String id,
    required String email,
    required String name,
    this.avatar = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastLogin,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        email = Value(email),
        name = Value(name),
        createdAt = Value(createdAt),
        lastLogin = Value(lastLogin);
  static Insertable<UsersTableData> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastLogin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (createdAt != null) 'created_at': createdAt,
      if (lastLogin != null) 'last_login': lastLogin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? email,
      Value<String>? name,
      Value<String?>? avatar,
      Value<DateTime>? createdAt,
      Value<DateTime>? lastLogin,
      Value<int>? rowid}) {
    return UsersTableCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastLogin.present) {
      map['last_login'] = Variable<DateTime>(lastLogin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersTableCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLogin: $lastLogin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTableTable extends UserPreferencesTable
    with TableInfo<$UserPreferencesTableTable, UserPreferencesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
      'units', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _defaultRestTimeMeta =
      const VerificationMeta('defaultRestTime');
  @override
  late final GeneratedColumn<int> defaultRestTime = GeneratedColumn<int>(
      'default_rest_time', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _showInstructionsMeta =
      const VerificationMeta('showInstructions');
  @override
  late final GeneratedColumn<bool> showInstructions = GeneratedColumn<bool>(
      'show_instructions', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("show_instructions" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _playTimerSoundsMeta =
      const VerificationMeta('playTimerSounds');
  @override
  late final GeneratedColumn<bool> playTimerSounds = GeneratedColumn<bool>(
      'play_timer_sounds', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("play_timer_sounds" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _autoSaveIntervalMeta =
      const VerificationMeta('autoSaveInterval');
  @override
  late final GeneratedColumn<int> autoSaveInterval = GeneratedColumn<int>(
      'auto_save_interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(30));
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
      'theme', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('system'));
  static const VerificationMeta _notificationsMeta =
      const VerificationMeta('notifications');
  @override
  late final GeneratedColumn<String> notifications = GeneratedColumn<String>(
      'notifications', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        units,
        defaultRestTime,
        showInstructions,
        playTimerSounds,
        autoSaveInterval,
        theme,
        notifications
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<UserPreferencesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
          _unitsMeta, units.isAcceptableOrUnknown(data['units']!, _unitsMeta));
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('default_rest_time')) {
      context.handle(
          _defaultRestTimeMeta,
          defaultRestTime.isAcceptableOrUnknown(
              data['default_rest_time']!, _defaultRestTimeMeta));
    } else if (isInserting) {
      context.missing(_defaultRestTimeMeta);
    }
    if (data.containsKey('show_instructions')) {
      context.handle(
          _showInstructionsMeta,
          showInstructions.isAcceptableOrUnknown(
              data['show_instructions']!, _showInstructionsMeta));
    }
    if (data.containsKey('play_timer_sounds')) {
      context.handle(
          _playTimerSoundsMeta,
          playTimerSounds.isAcceptableOrUnknown(
              data['play_timer_sounds']!, _playTimerSoundsMeta));
    }
    if (data.containsKey('auto_save_interval')) {
      context.handle(
          _autoSaveIntervalMeta,
          autoSaveInterval.isAcceptableOrUnknown(
              data['auto_save_interval']!, _autoSaveIntervalMeta));
    }
    if (data.containsKey('theme')) {
      context.handle(
          _themeMeta, theme.isAcceptableOrUnknown(data['theme']!, _themeMeta));
    }
    if (data.containsKey('notifications')) {
      context.handle(
          _notificationsMeta,
          notifications.isAcceptableOrUnknown(
              data['notifications']!, _notificationsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserPreferencesTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferencesTableData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      units: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}units'])!,
      defaultRestTime: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}default_rest_time'])!,
      showInstructions: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}show_instructions'])!,
      playTimerSounds: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}play_timer_sounds'])!,
      autoSaveInterval: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}auto_save_interval'])!,
      theme: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme'])!,
      notifications: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notifications'])!,
    );
  }

  @override
  $UserPreferencesTableTable createAlias(String alias) {
    return $UserPreferencesTableTable(attachedDatabase, alias);
  }
}

class UserPreferencesTableData extends DataClass
    implements Insertable<UserPreferencesTableData> {
  /// Foreign key to UsersTable.id
  final String userId;

  /// Measurement units system
  final String units;

  /// Default rest time between sets (seconds)
  final int defaultRestTime;

  /// Whether to show exercise instructions
  final bool showInstructions;

  /// Whether to play rest timer sounds
  final bool playTimerSounds;

  /// Auto-save workout interval (seconds)
  final int autoSaveInterval;

  /// Theme preference
  final String theme;

  /// Notification preferences (JSON encoded)
  final String notifications;
  const UserPreferencesTableData(
      {required this.userId,
      required this.units,
      required this.defaultRestTime,
      required this.showInstructions,
      required this.playTimerSounds,
      required this.autoSaveInterval,
      required this.theme,
      required this.notifications});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['units'] = Variable<String>(units);
    map['default_rest_time'] = Variable<int>(defaultRestTime);
    map['show_instructions'] = Variable<bool>(showInstructions);
    map['play_timer_sounds'] = Variable<bool>(playTimerSounds);
    map['auto_save_interval'] = Variable<int>(autoSaveInterval);
    map['theme'] = Variable<String>(theme);
    map['notifications'] = Variable<String>(notifications);
    return map;
  }

  UserPreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesTableCompanion(
      userId: Value(userId),
      units: Value(units),
      defaultRestTime: Value(defaultRestTime),
      showInstructions: Value(showInstructions),
      playTimerSounds: Value(playTimerSounds),
      autoSaveInterval: Value(autoSaveInterval),
      theme: Value(theme),
      notifications: Value(notifications),
    );
  }

  factory UserPreferencesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferencesTableData(
      userId: serializer.fromJson<String>(json['userId']),
      units: serializer.fromJson<String>(json['units']),
      defaultRestTime: serializer.fromJson<int>(json['defaultRestTime']),
      showInstructions: serializer.fromJson<bool>(json['showInstructions']),
      playTimerSounds: serializer.fromJson<bool>(json['playTimerSounds']),
      autoSaveInterval: serializer.fromJson<int>(json['autoSaveInterval']),
      theme: serializer.fromJson<String>(json['theme']),
      notifications: serializer.fromJson<String>(json['notifications']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'units': serializer.toJson<String>(units),
      'defaultRestTime': serializer.toJson<int>(defaultRestTime),
      'showInstructions': serializer.toJson<bool>(showInstructions),
      'playTimerSounds': serializer.toJson<bool>(playTimerSounds),
      'autoSaveInterval': serializer.toJson<int>(autoSaveInterval),
      'theme': serializer.toJson<String>(theme),
      'notifications': serializer.toJson<String>(notifications),
    };
  }

  UserPreferencesTableData copyWith(
          {String? userId,
          String? units,
          int? defaultRestTime,
          bool? showInstructions,
          bool? playTimerSounds,
          int? autoSaveInterval,
          String? theme,
          String? notifications}) =>
      UserPreferencesTableData(
        userId: userId ?? this.userId,
        units: units ?? this.units,
        defaultRestTime: defaultRestTime ?? this.defaultRestTime,
        showInstructions: showInstructions ?? this.showInstructions,
        playTimerSounds: playTimerSounds ?? this.playTimerSounds,
        autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
        theme: theme ?? this.theme,
        notifications: notifications ?? this.notifications,
      );
  UserPreferencesTableData copyWithCompanion(
      UserPreferencesTableCompanion data) {
    return UserPreferencesTableData(
      userId: data.userId.present ? data.userId.value : this.userId,
      units: data.units.present ? data.units.value : this.units,
      defaultRestTime: data.defaultRestTime.present
          ? data.defaultRestTime.value
          : this.defaultRestTime,
      showInstructions: data.showInstructions.present
          ? data.showInstructions.value
          : this.showInstructions,
      playTimerSounds: data.playTimerSounds.present
          ? data.playTimerSounds.value
          : this.playTimerSounds,
      autoSaveInterval: data.autoSaveInterval.present
          ? data.autoSaveInterval.value
          : this.autoSaveInterval,
      theme: data.theme.present ? data.theme.value : this.theme,
      notifications: data.notifications.present
          ? data.notifications.value
          : this.notifications,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesTableData(')
          ..write('userId: $userId, ')
          ..write('units: $units, ')
          ..write('defaultRestTime: $defaultRestTime, ')
          ..write('showInstructions: $showInstructions, ')
          ..write('playTimerSounds: $playTimerSounds, ')
          ..write('autoSaveInterval: $autoSaveInterval, ')
          ..write('theme: $theme, ')
          ..write('notifications: $notifications')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userId,
      units,
      defaultRestTime,
      showInstructions,
      playTimerSounds,
      autoSaveInterval,
      theme,
      notifications);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferencesTableData &&
          other.userId == this.userId &&
          other.units == this.units &&
          other.defaultRestTime == this.defaultRestTime &&
          other.showInstructions == this.showInstructions &&
          other.playTimerSounds == this.playTimerSounds &&
          other.autoSaveInterval == this.autoSaveInterval &&
          other.theme == this.theme &&
          other.notifications == this.notifications);
}

class UserPreferencesTableCompanion
    extends UpdateCompanion<UserPreferencesTableData> {
  final Value<String> userId;
  final Value<String> units;
  final Value<int> defaultRestTime;
  final Value<bool> showInstructions;
  final Value<bool> playTimerSounds;
  final Value<int> autoSaveInterval;
  final Value<String> theme;
  final Value<String> notifications;
  final Value<int> rowid;
  const UserPreferencesTableCompanion({
    this.userId = const Value.absent(),
    this.units = const Value.absent(),
    this.defaultRestTime = const Value.absent(),
    this.showInstructions = const Value.absent(),
    this.playTimerSounds = const Value.absent(),
    this.autoSaveInterval = const Value.absent(),
    this.theme = const Value.absent(),
    this.notifications = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesTableCompanion.insert({
    required String userId,
    required String units,
    required int defaultRestTime,
    this.showInstructions = const Value.absent(),
    this.playTimerSounds = const Value.absent(),
    this.autoSaveInterval = const Value.absent(),
    this.theme = const Value.absent(),
    this.notifications = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        units = Value(units),
        defaultRestTime = Value(defaultRestTime);
  static Insertable<UserPreferencesTableData> custom({
    Expression<String>? userId,
    Expression<String>? units,
    Expression<int>? defaultRestTime,
    Expression<bool>? showInstructions,
    Expression<bool>? playTimerSounds,
    Expression<int>? autoSaveInterval,
    Expression<String>? theme,
    Expression<String>? notifications,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (units != null) 'units': units,
      if (defaultRestTime != null) 'default_rest_time': defaultRestTime,
      if (showInstructions != null) 'show_instructions': showInstructions,
      if (playTimerSounds != null) 'play_timer_sounds': playTimerSounds,
      if (autoSaveInterval != null) 'auto_save_interval': autoSaveInterval,
      if (theme != null) 'theme': theme,
      if (notifications != null) 'notifications': notifications,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesTableCompanion copyWith(
      {Value<String>? userId,
      Value<String>? units,
      Value<int>? defaultRestTime,
      Value<bool>? showInstructions,
      Value<bool>? playTimerSounds,
      Value<int>? autoSaveInterval,
      Value<String>? theme,
      Value<String>? notifications,
      Value<int>? rowid}) {
    return UserPreferencesTableCompanion(
      userId: userId ?? this.userId,
      units: units ?? this.units,
      defaultRestTime: defaultRestTime ?? this.defaultRestTime,
      showInstructions: showInstructions ?? this.showInstructions,
      playTimerSounds: playTimerSounds ?? this.playTimerSounds,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      theme: theme ?? this.theme,
      notifications: notifications ?? this.notifications,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (defaultRestTime.present) {
      map['default_rest_time'] = Variable<int>(defaultRestTime.value);
    }
    if (showInstructions.present) {
      map['show_instructions'] = Variable<bool>(showInstructions.value);
    }
    if (playTimerSounds.present) {
      map['play_timer_sounds'] = Variable<bool>(playTimerSounds.value);
    }
    if (autoSaveInterval.present) {
      map['auto_save_interval'] = Variable<int>(autoSaveInterval.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (notifications.present) {
      map['notifications'] = Variable<String>(notifications.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesTableCompanion(')
          ..write('userId: $userId, ')
          ..write('units: $units, ')
          ..write('defaultRestTime: $defaultRestTime, ')
          ..write('showInstructions: $showInstructions, ')
          ..write('playTimerSounds: $playTimerSounds, ')
          ..write('autoSaveInterval: $autoSaveInterval, ')
          ..write('theme: $theme, ')
          ..write('notifications: $notifications, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTableTable extends ExercisesTable
    with TableInfo<$ExercisesTableTable, ExercisesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exerciseTypeMeta =
      const VerificationMeta('exerciseType');
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
      'exercise_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('strength'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instructionsMeta =
      const VerificationMeta('instructions');
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
      'instructions', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _equipmentMeta =
      const VerificationMeta('equipment');
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
      'equipment', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _muscleGroupsMeta =
      const VerificationMeta('muscleGroups');
  @override
  late final GeneratedColumn<String> muscleGroups = GeneratedColumn<String>(
      'muscle_groups', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _imagesMeta = const VerificationMeta('images');
  @override
  late final GeneratedColumn<String> images = GeneratedColumn<String>(
      'images', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userNotesMeta =
      const VerificationMeta('userNotes');
  @override
  late final GeneratedColumn<String> userNotes = GeneratedColumn<String>(
      'user_notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isUserCreatedMeta =
      const VerificationMeta('isUserCreated');
  @override
  late final GeneratedColumn<bool> isUserCreated = GeneratedColumn<bool>(
      'is_user_created', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_user_created" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        category,
        exerciseType,
        description,
        instructions,
        equipment,
        muscleGroups,
        images,
        userNotes,
        isUserCreated,
        userId,
        createdAt,
        updatedAt,
        isActive
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises_table';
  @override
  VerificationContext validateIntegrity(Insertable<ExercisesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('exercise_type')) {
      context.handle(
          _exerciseTypeMeta,
          exerciseType.isAcceptableOrUnknown(
              data['exercise_type']!, _exerciseTypeMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
          _instructionsMeta,
          instructions.isAcceptableOrUnknown(
              data['instructions']!, _instructionsMeta));
    } else if (isInserting) {
      context.missing(_instructionsMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(_equipmentMeta,
          equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta));
    }
    if (data.containsKey('muscle_groups')) {
      context.handle(
          _muscleGroupsMeta,
          muscleGroups.isAcceptableOrUnknown(
              data['muscle_groups']!, _muscleGroupsMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupsMeta);
    }
    if (data.containsKey('images')) {
      context.handle(_imagesMeta,
          images.isAcceptableOrUnknown(data['images']!, _imagesMeta));
    } else if (isInserting) {
      context.missing(_imagesMeta);
    }
    if (data.containsKey('user_notes')) {
      context.handle(_userNotesMeta,
          userNotes.isAcceptableOrUnknown(data['user_notes']!, _userNotesMeta));
    }
    if (data.containsKey('is_user_created')) {
      context.handle(
          _isUserCreatedMeta,
          isUserCreated.isAcceptableOrUnknown(
              data['is_user_created']!, _isUserCreatedMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExercisesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExercisesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      exerciseType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exercise_type'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      instructions: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instructions'])!,
      equipment: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}equipment']),
      muscleGroups: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_groups'])!,
      images: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}images'])!,
      userNotes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_notes']),
      isUserCreated: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_user_created'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
    );
  }

  @override
  $ExercisesTableTable createAlias(String alias) {
    return $ExercisesTableTable(attachedDatabase, alias);
  }
}

class ExercisesTableData extends DataClass
    implements Insertable<ExercisesTableData> {
  /// Unique exercise identifier
  final String id;

  /// Exercise name
  final String name;

  /// Exercise category
  final String category;

  /// Exercise type (NEW in v2)
  final String exerciseType;

  /// Exercise description
  final String description;

  /// Step-by-step instructions (JSON array)
  final String instructions;

  /// Required equipment (JSON array)
  final String? equipment;

  /// Target muscle groups (JSON array) - renamed from muscleGroups for consistency
  final String muscleGroups;

  /// Exercise images (JSON array of local paths)
  final String images;

  /// User's personal notes about this exercise (renamed from userNotes for consistency)
  final String? userNotes;

  /// Whether this exercise was created by a user (NEW in v2)
  final bool isUserCreated;

  /// User ID for user-created exercises (NEW in v2)
  final String? userId;

  /// When this exercise was added to the library (changed to Unix timestamp in v2)
  final int createdAt;

  /// When this exercise was last updated (NEW in v2)
  final int updatedAt;

  /// Whether this exercise is active (for soft deletion, NEW in v2)
  final bool isActive;
  const ExercisesTableData(
      {required this.id,
      required this.name,
      required this.category,
      required this.exerciseType,
      required this.description,
      required this.instructions,
      this.equipment,
      required this.muscleGroups,
      required this.images,
      this.userNotes,
      required this.isUserCreated,
      this.userId,
      required this.createdAt,
      required this.updatedAt,
      required this.isActive});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['exercise_type'] = Variable<String>(exerciseType);
    map['description'] = Variable<String>(description);
    map['instructions'] = Variable<String>(instructions);
    if (!nullToAbsent || equipment != null) {
      map['equipment'] = Variable<String>(equipment);
    }
    map['muscle_groups'] = Variable<String>(muscleGroups);
    map['images'] = Variable<String>(images);
    if (!nullToAbsent || userNotes != null) {
      map['user_notes'] = Variable<String>(userNotes);
    }
    map['is_user_created'] = Variable<bool>(isUserCreated);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ExercisesTableCompanion toCompanion(bool nullToAbsent) {
    return ExercisesTableCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      exerciseType: Value(exerciseType),
      description: Value(description),
      instructions: Value(instructions),
      equipment: equipment == null && nullToAbsent
          ? const Value.absent()
          : Value(equipment),
      muscleGroups: Value(muscleGroups),
      images: Value(images),
      userNotes: userNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(userNotes),
      isUserCreated: Value(isUserCreated),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isActive: Value(isActive),
    );
  }

  factory ExercisesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExercisesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      description: serializer.fromJson<String>(json['description']),
      instructions: serializer.fromJson<String>(json['instructions']),
      equipment: serializer.fromJson<String?>(json['equipment']),
      muscleGroups: serializer.fromJson<String>(json['muscleGroups']),
      images: serializer.fromJson<String>(json['images']),
      userNotes: serializer.fromJson<String?>(json['userNotes']),
      isUserCreated: serializer.fromJson<bool>(json['isUserCreated']),
      userId: serializer.fromJson<String?>(json['userId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'description': serializer.toJson<String>(description),
      'instructions': serializer.toJson<String>(instructions),
      'equipment': serializer.toJson<String?>(equipment),
      'muscleGroups': serializer.toJson<String>(muscleGroups),
      'images': serializer.toJson<String>(images),
      'userNotes': serializer.toJson<String?>(userNotes),
      'isUserCreated': serializer.toJson<bool>(isUserCreated),
      'userId': serializer.toJson<String?>(userId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ExercisesTableData copyWith(
          {String? id,
          String? name,
          String? category,
          String? exerciseType,
          String? description,
          String? instructions,
          Value<String?> equipment = const Value.absent(),
          String? muscleGroups,
          String? images,
          Value<String?> userNotes = const Value.absent(),
          bool? isUserCreated,
          Value<String?> userId = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          bool? isActive}) =>
      ExercisesTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        exerciseType: exerciseType ?? this.exerciseType,
        description: description ?? this.description,
        instructions: instructions ?? this.instructions,
        equipment: equipment.present ? equipment.value : this.equipment,
        muscleGroups: muscleGroups ?? this.muscleGroups,
        images: images ?? this.images,
        userNotes: userNotes.present ? userNotes.value : this.userNotes,
        isUserCreated: isUserCreated ?? this.isUserCreated,
        userId: userId.present ? userId.value : this.userId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isActive: isActive ?? this.isActive,
      );
  ExercisesTableData copyWithCompanion(ExercisesTableCompanion data) {
    return ExercisesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      description:
          data.description.present ? data.description.value : this.description,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      muscleGroups: data.muscleGroups.present
          ? data.muscleGroups.value
          : this.muscleGroups,
      images: data.images.present ? data.images.value : this.images,
      userNotes: data.userNotes.present ? data.userNotes.value : this.userNotes,
      isUserCreated: data.isUserCreated.present
          ? data.isUserCreated.value
          : this.isUserCreated,
      userId: data.userId.present ? data.userId.value : this.userId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('equipment: $equipment, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('images: $images, ')
          ..write('userNotes: $userNotes, ')
          ..write('isUserCreated: $isUserCreated, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      category,
      exerciseType,
      description,
      instructions,
      equipment,
      muscleGroups,
      images,
      userNotes,
      isUserCreated,
      userId,
      createdAt,
      updatedAt,
      isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExercisesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.exerciseType == this.exerciseType &&
          other.description == this.description &&
          other.instructions == this.instructions &&
          other.equipment == this.equipment &&
          other.muscleGroups == this.muscleGroups &&
          other.images == this.images &&
          other.userNotes == this.userNotes &&
          other.isUserCreated == this.isUserCreated &&
          other.userId == this.userId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isActive == this.isActive);
}

class ExercisesTableCompanion extends UpdateCompanion<ExercisesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> category;
  final Value<String> exerciseType;
  final Value<String> description;
  final Value<String> instructions;
  final Value<String?> equipment;
  final Value<String> muscleGroups;
  final Value<String> images;
  final Value<String?> userNotes;
  final Value<bool> isUserCreated;
  final Value<String?> userId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ExercisesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.description = const Value.absent(),
    this.instructions = const Value.absent(),
    this.equipment = const Value.absent(),
    this.muscleGroups = const Value.absent(),
    this.images = const Value.absent(),
    this.userNotes = const Value.absent(),
    this.isUserCreated = const Value.absent(),
    this.userId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesTableCompanion.insert({
    required String id,
    required String name,
    required String category,
    this.exerciseType = const Value.absent(),
    required String description,
    required String instructions,
    this.equipment = const Value.absent(),
    required String muscleGroups,
    required String images,
    this.userNotes = const Value.absent(),
    this.isUserCreated = const Value.absent(),
    this.userId = const Value.absent(),
    required int createdAt,
    this.updatedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        category = Value(category),
        description = Value(description),
        instructions = Value(instructions),
        muscleGroups = Value(muscleGroups),
        images = Value(images),
        createdAt = Value(createdAt);
  static Insertable<ExercisesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? exerciseType,
    Expression<String>? description,
    Expression<String>? instructions,
    Expression<String>? equipment,
    Expression<String>? muscleGroups,
    Expression<String>? images,
    Expression<String>? userNotes,
    Expression<bool>? isUserCreated,
    Expression<String>? userId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (description != null) 'description': description,
      if (instructions != null) 'instructions': instructions,
      if (equipment != null) 'equipment': equipment,
      if (muscleGroups != null) 'muscle_groups': muscleGroups,
      if (images != null) 'images': images,
      if (userNotes != null) 'user_notes': userNotes,
      if (isUserCreated != null) 'is_user_created': isUserCreated,
      if (userId != null) 'user_id': userId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? category,
      Value<String>? exerciseType,
      Value<String>? description,
      Value<String>? instructions,
      Value<String?>? equipment,
      Value<String>? muscleGroups,
      Value<String>? images,
      Value<String?>? userNotes,
      Value<bool>? isUserCreated,
      Value<String?>? userId,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<bool>? isActive,
      Value<int>? rowid}) {
    return ExercisesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      exerciseType: exerciseType ?? this.exerciseType,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      equipment: equipment ?? this.equipment,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      images: images ?? this.images,
      userNotes: userNotes ?? this.userNotes,
      isUserCreated: isUserCreated ?? this.isUserCreated,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (muscleGroups.present) {
      map['muscle_groups'] = Variable<String>(muscleGroups.value);
    }
    if (images.present) {
      map['images'] = Variable<String>(images.value);
    }
    if (userNotes.present) {
      map['user_notes'] = Variable<String>(userNotes.value);
    }
    if (isUserCreated.present) {
      map['is_user_created'] = Variable<bool>(isUserCreated.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('description: $description, ')
          ..write('instructions: $instructions, ')
          ..write('equipment: $equipment, ')
          ..write('muscleGroups: $muscleGroups, ')
          ..write('images: $images, ')
          ..write('userNotes: $userNotes, ')
          ..write('isUserCreated: $isUserCreated, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTableTable extends WorkoutsTable
    with TableInfo<$WorkoutsTableTable, WorkoutsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startTimeMeta =
      const VerificationMeta('startTime');
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
      'start_time', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endTimeMeta =
      const VerificationMeta('endTime');
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
      'end_time', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _totalVolumeMeta =
      const VerificationMeta('totalVolume');
  @override
  late final GeneratedColumn<double> totalVolume = GeneratedColumn<double>(
      'total_volume', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalExercisesMeta =
      const VerificationMeta('totalExercises');
  @override
  late final GeneratedColumn<int> totalExercises = GeneratedColumn<int>(
      'total_exercises', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalSetsMeta =
      const VerificationMeta('totalSets');
  @override
  late final GeneratedColumn<int> totalSets = GeneratedColumn<int>(
      'total_sets', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _durationMeta =
      const VerificationMeta('duration');
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
      'duration', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        name,
        startTime,
        endTime,
        status,
        notes,
        totalVolume,
        totalExercises,
        totalSets,
        duration,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts_table';
  @override
  VerificationContext validateIntegrity(Insertable<WorkoutsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(_startTimeMeta,
          startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta));
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(_endTimeMeta,
          endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('total_volume')) {
      context.handle(
          _totalVolumeMeta,
          totalVolume.isAcceptableOrUnknown(
              data['total_volume']!, _totalVolumeMeta));
    }
    if (data.containsKey('total_exercises')) {
      context.handle(
          _totalExercisesMeta,
          totalExercises.isAcceptableOrUnknown(
              data['total_exercises']!, _totalExercisesMeta));
    }
    if (data.containsKey('total_sets')) {
      context.handle(_totalSetsMeta,
          totalSets.isAcceptableOrUnknown(data['total_sets']!, _totalSetsMeta));
    }
    if (data.containsKey('duration')) {
      context.handle(_durationMeta,
          duration.isAcceptableOrUnknown(data['duration']!, _durationMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      startTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_time'])!,
      endTime: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_time']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      totalVolume: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_volume'])!,
      totalExercises: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_exercises'])!,
      totalSets: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_sets'])!,
      duration: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $WorkoutsTableTable createAlias(String alias) {
    return $WorkoutsTableTable(attachedDatabase, alias);
  }
}

class WorkoutsTableData extends DataClass
    implements Insertable<WorkoutsTableData> {
  /// Unique workout identifier
  final String id;

  /// Foreign key to UsersTable.id
  final String userId;

  /// Auto-generated workout name
  final String name;

  /// Workout start timestamp
  final DateTime startTime;

  /// Workout end timestamp (null if still active)
  final DateTime? endTime;

  /// Current workout status
  final String status;

  /// Session notes entered by user
  final String? notes;

  /// Total volume lifted (calculated, kg or lbs)
  final double totalVolume;

  /// Total exercises completed
  final int totalExercises;

  /// Total sets completed
  final int totalSets;

  /// Total workout duration in seconds
  final int? duration;

  /// When this workout record was created
  final DateTime createdAt;

  /// When this workout record was last updated
  final DateTime updatedAt;
  const WorkoutsTableData(
      {required this.id,
      required this.userId,
      required this.name,
      required this.startTime,
      this.endTime,
      required this.status,
      this.notes,
      required this.totalVolume,
      required this.totalExercises,
      required this.totalSets,
      this.duration,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['total_volume'] = Variable<double>(totalVolume);
    map['total_exercises'] = Variable<int>(totalExercises);
    map['total_sets'] = Variable<int>(totalSets);
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<int>(duration);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkoutsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsTableCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      status: Value(status),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      totalVolume: Value(totalVolume),
      totalExercises: Value(totalExercises),
      totalSets: Value(totalSets),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkoutsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutsTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      totalVolume: serializer.fromJson<double>(json['totalVolume']),
      totalExercises: serializer.fromJson<int>(json['totalExercises']),
      totalSets: serializer.fromJson<int>(json['totalSets']),
      duration: serializer.fromJson<int?>(json['duration']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'totalVolume': serializer.toJson<double>(totalVolume),
      'totalExercises': serializer.toJson<int>(totalExercises),
      'totalSets': serializer.toJson<int>(totalSets),
      'duration': serializer.toJson<int?>(duration),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorkoutsTableData copyWith(
          {String? id,
          String? userId,
          String? name,
          DateTime? startTime,
          Value<DateTime?> endTime = const Value.absent(),
          String? status,
          Value<String?> notes = const Value.absent(),
          double? totalVolume,
          int? totalExercises,
          int? totalSets,
          Value<int?> duration = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      WorkoutsTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        name: name ?? this.name,
        startTime: startTime ?? this.startTime,
        endTime: endTime.present ? endTime.value : this.endTime,
        status: status ?? this.status,
        notes: notes.present ? notes.value : this.notes,
        totalVolume: totalVolume ?? this.totalVolume,
        totalExercises: totalExercises ?? this.totalExercises,
        totalSets: totalSets ?? this.totalSets,
        duration: duration.present ? duration.value : this.duration,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  WorkoutsTableData copyWithCompanion(WorkoutsTableCompanion data) {
    return WorkoutsTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      totalVolume:
          data.totalVolume.present ? data.totalVolume.value : this.totalVolume,
      totalExercises: data.totalExercises.present
          ? data.totalExercises.value
          : this.totalExercises,
      totalSets: data.totalSets.present ? data.totalSets.value : this.totalSets,
      duration: data.duration.present ? data.duration.value : this.duration,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('totalExercises: $totalExercises, ')
          ..write('totalSets: $totalSets, ')
          ..write('duration: $duration, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      name,
      startTime,
      endTime,
      status,
      notes,
      totalVolume,
      totalExercises,
      totalSets,
      duration,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutsTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.totalVolume == this.totalVolume &&
          other.totalExercises == this.totalExercises &&
          other.totalSets == this.totalSets &&
          other.duration == this.duration &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorkoutsTableCompanion extends UpdateCompanion<WorkoutsTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<String> status;
  final Value<String?> notes;
  final Value<double> totalVolume;
  final Value<int> totalExercises;
  final Value<int> totalSets;
  final Value<int?> duration;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorkoutsTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.totalVolume = const Value.absent(),
    this.totalExercises = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.duration = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutsTableCompanion.insert({
    required String id,
    required String userId,
    required String name,
    required DateTime startTime,
    this.endTime = const Value.absent(),
    required String status,
    this.notes = const Value.absent(),
    this.totalVolume = const Value.absent(),
    this.totalExercises = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.duration = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        name = Value(name),
        startTime = Value(startTime),
        status = Value(status),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WorkoutsTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<double>? totalVolume,
    Expression<int>? totalExercises,
    Expression<int>? totalSets,
    Expression<int>? duration,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (totalVolume != null) 'total_volume': totalVolume,
      if (totalExercises != null) 'total_exercises': totalExercises,
      if (totalSets != null) 'total_sets': totalSets,
      if (duration != null) 'duration': duration,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? name,
      Value<DateTime>? startTime,
      Value<DateTime?>? endTime,
      Value<String>? status,
      Value<String?>? notes,
      Value<double>? totalVolume,
      Value<int>? totalExercises,
      Value<int>? totalSets,
      Value<int?>? duration,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return WorkoutsTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      totalVolume: totalVolume ?? this.totalVolume,
      totalExercises: totalExercises ?? this.totalExercises,
      totalSets: totalSets ?? this.totalSets,
      duration: duration ?? this.duration,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (totalVolume.present) {
      map['total_volume'] = Variable<double>(totalVolume.value);
    }
    if (totalExercises.present) {
      map['total_exercises'] = Variable<int>(totalExercises.value);
    }
    if (totalSets.present) {
      map['total_sets'] = Variable<int>(totalSets.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('totalExercises: $totalExercises, ')
          ..write('totalSets: $totalSets, ')
          ..write('duration: $duration, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseEntriesTableTable extends ExerciseEntriesTable
    with TableInfo<$ExerciseEntriesTableTable, ExerciseEntriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workoutIdMeta =
      const VerificationMeta('workoutId');
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
      'workout_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exerciseIdMeta =
      const VerificationMeta('exerciseId');
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
      'exercise_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalVolumeMeta =
      const VerificationMeta('totalVolume');
  @override
  late final GeneratedColumn<double> totalVolume = GeneratedColumn<double>(
      'total_volume', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalSetsMeta =
      const VerificationMeta('totalSets');
  @override
  late final GeneratedColumn<int> totalSets = GeneratedColumn<int>(
      'total_sets', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        workoutId,
        exerciseId,
        notes,
        completed,
        order,
        totalVolume,
        totalSets,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_entries_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExerciseEntriesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(_workoutIdMeta,
          workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta));
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
          _exerciseIdMeta,
          exerciseId.isAcceptableOrUnknown(
              data['exercise_id']!, _exerciseIdMeta));
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('total_volume')) {
      context.handle(
          _totalVolumeMeta,
          totalVolume.isAcceptableOrUnknown(
              data['total_volume']!, _totalVolumeMeta));
    }
    if (data.containsKey('total_sets')) {
      context.handle(_totalSetsMeta,
          totalSets.isAcceptableOrUnknown(data['total_sets']!, _totalSetsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseEntriesTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseEntriesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      workoutId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}workout_id'])!,
      exerciseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exercise_id'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      totalVolume: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_volume'])!,
      totalSets: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_sets'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ExerciseEntriesTableTable createAlias(String alias) {
    return $ExerciseEntriesTableTable(attachedDatabase, alias);
  }
}

class ExerciseEntriesTableData extends DataClass
    implements Insertable<ExerciseEntriesTableData> {
  /// Unique entry identifier
  final String id;

  /// Foreign key to WorkoutsTable.id
  final String workoutId;

  /// Foreign key to ExercisesTable.id
  final String exerciseId;

  /// Entry-specific notes
  final String? notes;

  /// Whether this exercise entry was completed
  final bool completed;

  /// Order of this exercise in the workout
  final int order;

  /// Total volume for this exercise (calculated)
  final double totalVolume;

  /// Total sets completed for this exercise
  final int totalSets;

  /// When this entry was created
  final DateTime createdAt;

  /// When this entry was last updated
  final DateTime updatedAt;
  const ExerciseEntriesTableData(
      {required this.id,
      required this.workoutId,
      required this.exerciseId,
      this.notes,
      required this.completed,
      required this.order,
      required this.totalVolume,
      required this.totalSets,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['exercise_id'] = Variable<String>(exerciseId);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['completed'] = Variable<bool>(completed);
    map['order'] = Variable<int>(order);
    map['total_volume'] = Variable<double>(totalVolume);
    map['total_sets'] = Variable<int>(totalSets);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ExerciseEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return ExerciseEntriesTableCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      exerciseId: Value(exerciseId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      completed: Value(completed),
      order: Value(order),
      totalVolume: Value(totalVolume),
      totalSets: Value(totalSets),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ExerciseEntriesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseEntriesTableData(
      id: serializer.fromJson<String>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      notes: serializer.fromJson<String?>(json['notes']),
      completed: serializer.fromJson<bool>(json['completed']),
      order: serializer.fromJson<int>(json['order']),
      totalVolume: serializer.fromJson<double>(json['totalVolume']),
      totalSets: serializer.fromJson<int>(json['totalSets']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'notes': serializer.toJson<String?>(notes),
      'completed': serializer.toJson<bool>(completed),
      'order': serializer.toJson<int>(order),
      'totalVolume': serializer.toJson<double>(totalVolume),
      'totalSets': serializer.toJson<int>(totalSets),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ExerciseEntriesTableData copyWith(
          {String? id,
          String? workoutId,
          String? exerciseId,
          Value<String?> notes = const Value.absent(),
          bool? completed,
          int? order,
          double? totalVolume,
          int? totalSets,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      ExerciseEntriesTableData(
        id: id ?? this.id,
        workoutId: workoutId ?? this.workoutId,
        exerciseId: exerciseId ?? this.exerciseId,
        notes: notes.present ? notes.value : this.notes,
        completed: completed ?? this.completed,
        order: order ?? this.order,
        totalVolume: totalVolume ?? this.totalVolume,
        totalSets: totalSets ?? this.totalSets,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ExerciseEntriesTableData copyWithCompanion(
      ExerciseEntriesTableCompanion data) {
    return ExerciseEntriesTableData(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      exerciseId:
          data.exerciseId.present ? data.exerciseId.value : this.exerciseId,
      notes: data.notes.present ? data.notes.value : this.notes,
      completed: data.completed.present ? data.completed.value : this.completed,
      order: data.order.present ? data.order.value : this.order,
      totalVolume:
          data.totalVolume.present ? data.totalVolume.value : this.totalVolume,
      totalSets: data.totalSets.present ? data.totalSets.value : this.totalSets,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseEntriesTableData(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('notes: $notes, ')
          ..write('completed: $completed, ')
          ..write('order: $order, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('totalSets: $totalSets, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, workoutId, exerciseId, notes, completed,
      order, totalVolume, totalSets, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseEntriesTableData &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.exerciseId == this.exerciseId &&
          other.notes == this.notes &&
          other.completed == this.completed &&
          other.order == this.order &&
          other.totalVolume == this.totalVolume &&
          other.totalSets == this.totalSets &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ExerciseEntriesTableCompanion
    extends UpdateCompanion<ExerciseEntriesTableData> {
  final Value<String> id;
  final Value<String> workoutId;
  final Value<String> exerciseId;
  final Value<String?> notes;
  final Value<bool> completed;
  final Value<int> order;
  final Value<double> totalVolume;
  final Value<int> totalSets;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ExerciseEntriesTableCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.notes = const Value.absent(),
    this.completed = const Value.absent(),
    this.order = const Value.absent(),
    this.totalVolume = const Value.absent(),
    this.totalSets = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseEntriesTableCompanion.insert({
    required String id,
    required String workoutId,
    required String exerciseId,
    this.notes = const Value.absent(),
    this.completed = const Value.absent(),
    required int order,
    this.totalVolume = const Value.absent(),
    this.totalSets = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        workoutId = Value(workoutId),
        exerciseId = Value(exerciseId),
        order = Value(order),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ExerciseEntriesTableData> custom({
    Expression<String>? id,
    Expression<String>? workoutId,
    Expression<String>? exerciseId,
    Expression<String>? notes,
    Expression<bool>? completed,
    Expression<int>? order,
    Expression<double>? totalVolume,
    Expression<int>? totalSets,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (notes != null) 'notes': notes,
      if (completed != null) 'completed': completed,
      if (order != null) 'order': order,
      if (totalVolume != null) 'total_volume': totalVolume,
      if (totalSets != null) 'total_sets': totalSets,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseEntriesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? workoutId,
      Value<String>? exerciseId,
      Value<String?>? notes,
      Value<bool>? completed,
      Value<int>? order,
      Value<double>? totalVolume,
      Value<int>? totalSets,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return ExerciseEntriesTableCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
      order: order ?? this.order,
      totalVolume: totalVolume ?? this.totalVolume,
      totalSets: totalSets ?? this.totalSets,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (totalVolume.present) {
      map['total_volume'] = Variable<double>(totalVolume.value);
    }
    if (totalSets.present) {
      map['total_sets'] = Variable<int>(totalSets.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('notes: $notes, ')
          ..write('completed: $completed, ')
          ..write('order: $order, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('totalSets: $totalSets, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTableTable extends WorkoutSetsTable
    with TableInfo<$WorkoutSetsTableTable, WorkoutSetsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exerciseEntryIdMeta =
      const VerificationMeta('exerciseEntryId');
  @override
  late final GeneratedColumn<String> exerciseEntryId = GeneratedColumn<String>(
      'exercise_entry_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
      'weight', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
      'reps', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _durationMeta =
      const VerificationMeta('duration');
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
      'duration', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _distanceMeta =
      const VerificationMeta('distance');
  @override
  late final GeneratedColumn<double> distance = GeneratedColumn<double>(
      'distance', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _workTimeMeta =
      const VerificationMeta('workTime');
  @override
  late final GeneratedColumn<int> workTime = GeneratedColumn<int>(
      'work_time', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _restTimeMeta =
      const VerificationMeta('restTime');
  @override
  late final GeneratedColumn<int> restTime = GeneratedColumn<int>(
      'rest_time', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _perceivedExertionMeta =
      const VerificationMeta('perceivedExertion');
  @override
  late final GeneratedColumn<double> perceivedExertion =
      GeneratedColumn<double>('perceived_exertion', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
      'order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _distanceMetersMeta =
      const VerificationMeta('distanceMeters');
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
      'distance_meters', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _heartRateMeta =
      const VerificationMeta('heartRate');
  @override
  late final GeneratedColumn<int> heartRate = GeneratedColumn<int>(
      'heart_rate', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _powerWattsMeta =
      const VerificationMeta('powerWatts');
  @override
  late final GeneratedColumn<double> powerWatts = GeneratedColumn<double>(
      'power_watts', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _cadenceMeta =
      const VerificationMeta('cadence');
  @override
  late final GeneratedColumn<int> cadence = GeneratedColumn<int>(
      'cadence', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _workSecMeta =
      const VerificationMeta('workSec');
  @override
  late final GeneratedColumn<int> workSec = GeneratedColumn<int>(
      'work_sec', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _restSecMeta =
      const VerificationMeta('restSec');
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
      'rest_sec', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _roundsMeta = const VerificationMeta('rounds');
  @override
  late final GeneratedColumn<int> rounds = GeneratedColumn<int>(
      'rounds', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _holdTypeMeta =
      const VerificationMeta('holdType');
  @override
  late final GeneratedColumn<String> holdType = GeneratedColumn<String>(
      'hold_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        exerciseEntryId,
        type,
        weight,
        reps,
        duration,
        distance,
        workTime,
        restTime,
        perceivedExertion,
        completed,
        order,
        timestamp,
        notes,
        createdAt,
        updatedAt,
        distanceMeters,
        heartRate,
        powerWatts,
        cadence,
        workSec,
        restSec,
        rounds,
        holdType
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<WorkoutSetsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('exercise_entry_id')) {
      context.handle(
          _exerciseEntryIdMeta,
          exerciseEntryId.isAcceptableOrUnknown(
              data['exercise_entry_id']!, _exerciseEntryIdMeta));
    } else if (isInserting) {
      context.missing(_exerciseEntryIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(_weightMeta,
          weight.isAcceptableOrUnknown(data['weight']!, _weightMeta));
    }
    if (data.containsKey('reps')) {
      context.handle(
          _repsMeta, reps.isAcceptableOrUnknown(data['reps']!, _repsMeta));
    }
    if (data.containsKey('duration')) {
      context.handle(_durationMeta,
          duration.isAcceptableOrUnknown(data['duration']!, _durationMeta));
    }
    if (data.containsKey('distance')) {
      context.handle(_distanceMeta,
          distance.isAcceptableOrUnknown(data['distance']!, _distanceMeta));
    }
    if (data.containsKey('work_time')) {
      context.handle(_workTimeMeta,
          workTime.isAcceptableOrUnknown(data['work_time']!, _workTimeMeta));
    }
    if (data.containsKey('rest_time')) {
      context.handle(_restTimeMeta,
          restTime.isAcceptableOrUnknown(data['rest_time']!, _restTimeMeta));
    }
    if (data.containsKey('perceived_exertion')) {
      context.handle(
          _perceivedExertionMeta,
          perceivedExertion.isAcceptableOrUnknown(
              data['perceived_exertion']!, _perceivedExertionMeta));
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    }
    if (data.containsKey('order')) {
      context.handle(
          _orderMeta, order.isAcceptableOrUnknown(data['order']!, _orderMeta));
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
          _distanceMetersMeta,
          distanceMeters.isAcceptableOrUnknown(
              data['distance_meters']!, _distanceMetersMeta));
    }
    if (data.containsKey('heart_rate')) {
      context.handle(_heartRateMeta,
          heartRate.isAcceptableOrUnknown(data['heart_rate']!, _heartRateMeta));
    }
    if (data.containsKey('power_watts')) {
      context.handle(
          _powerWattsMeta,
          powerWatts.isAcceptableOrUnknown(
              data['power_watts']!, _powerWattsMeta));
    }
    if (data.containsKey('cadence')) {
      context.handle(_cadenceMeta,
          cadence.isAcceptableOrUnknown(data['cadence']!, _cadenceMeta));
    }
    if (data.containsKey('work_sec')) {
      context.handle(_workSecMeta,
          workSec.isAcceptableOrUnknown(data['work_sec']!, _workSecMeta));
    }
    if (data.containsKey('rest_sec')) {
      context.handle(_restSecMeta,
          restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta));
    }
    if (data.containsKey('rounds')) {
      context.handle(_roundsMeta,
          rounds.isAcceptableOrUnknown(data['rounds']!, _roundsMeta));
    }
    if (data.containsKey('hold_type')) {
      context.handle(_holdTypeMeta,
          holdType.isAcceptableOrUnknown(data['hold_type']!, _holdTypeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSetsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSetsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      exerciseEntryId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}exercise_entry_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      weight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight']),
      reps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reps']),
      duration: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration']),
      distance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}distance']),
      workTime: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}work_time']),
      restTime: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rest_time']),
      perceivedExertion: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}perceived_exertion']),
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      order: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      distanceMeters: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}distance_meters']),
      heartRate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}heart_rate']),
      powerWatts: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}power_watts']),
      cadence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cadence']),
      workSec: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}work_sec']),
      restSec: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rest_sec']),
      rounds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rounds']),
      holdType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hold_type']),
    );
  }

  @override
  $WorkoutSetsTableTable createAlias(String alias) {
    return $WorkoutSetsTableTable(attachedDatabase, alias);
  }
}

class WorkoutSetsTableData extends DataClass
    implements Insertable<WorkoutSetsTableData> {
  /// Unique set identifier
  final String id;

  /// Foreign key to ExerciseEntriesTable.id
  final String exerciseEntryId;

  /// Set type based on exercise category
  final String type;

  /// Weight lifted (kg or lbs, for strength exercises)
  final double? weight;

  /// Number of repetitions (for strength/bodyweight exercises)
  final int? reps;

  /// Duration in seconds (for cardio/time-based exercises)
  final int? duration;

  /// Distance covered (for cardio exercises, km or miles)
  final double? distance;

  /// Work time in seconds (for interval training)
  final int? workTime;

  /// Rest time in seconds (for interval training)
  final int? restTime;

  /// Perceived exertion rating (1-10 scale)
  final double? perceivedExertion;

  /// Whether this set was completed successfully
  final bool completed;

  /// Set order within the exercise entry
  final int order;

  /// When this set was performed
  final DateTime timestamp;

  /// Additional notes about this specific set
  final String? notes;

  /// When this set record was created
  final DateTime createdAt;

  /// When this set record was last updated
  final DateTime updatedAt;

  /// Cardio-specific: Distance in base unit (meters internally, displayed as km/mi)
  final double? distanceMeters;

  /// Cardio-specific: Heart rate in BPM (valid range: 40-220)
  final int? heartRate;

  /// Cardio-specific: Power output in watts
  final double? powerWatts;

  /// Cardio-specific: Cadence in RPM (cycling) or SPM (running/rowing)
  final int? cadence;

  /// HIIT-specific: Work interval duration in seconds
  final int? workSec;

  /// HIIT-specific: Rest interval duration in seconds
  final int? restSec;

  /// HIIT-specific: Number of rounds/repetitions
  final int? rounds;

  /// Stretch-specific: Hold type ('static' or 'dynamic')
  final String? holdType;
  const WorkoutSetsTableData(
      {required this.id,
      required this.exerciseEntryId,
      required this.type,
      this.weight,
      this.reps,
      this.duration,
      this.distance,
      this.workTime,
      this.restTime,
      this.perceivedExertion,
      required this.completed,
      required this.order,
      required this.timestamp,
      this.notes,
      required this.createdAt,
      required this.updatedAt,
      this.distanceMeters,
      this.heartRate,
      this.powerWatts,
      this.cadence,
      this.workSec,
      this.restSec,
      this.rounds,
      this.holdType});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['exercise_entry_id'] = Variable<String>(exerciseEntryId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<int>(duration);
    }
    if (!nullToAbsent || distance != null) {
      map['distance'] = Variable<double>(distance);
    }
    if (!nullToAbsent || workTime != null) {
      map['work_time'] = Variable<int>(workTime);
    }
    if (!nullToAbsent || restTime != null) {
      map['rest_time'] = Variable<int>(restTime);
    }
    if (!nullToAbsent || perceivedExertion != null) {
      map['perceived_exertion'] = Variable<double>(perceivedExertion);
    }
    map['completed'] = Variable<bool>(completed);
    map['order'] = Variable<int>(order);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<double>(distanceMeters);
    }
    if (!nullToAbsent || heartRate != null) {
      map['heart_rate'] = Variable<int>(heartRate);
    }
    if (!nullToAbsent || powerWatts != null) {
      map['power_watts'] = Variable<double>(powerWatts);
    }
    if (!nullToAbsent || cadence != null) {
      map['cadence'] = Variable<int>(cadence);
    }
    if (!nullToAbsent || workSec != null) {
      map['work_sec'] = Variable<int>(workSec);
    }
    if (!nullToAbsent || restSec != null) {
      map['rest_sec'] = Variable<int>(restSec);
    }
    if (!nullToAbsent || rounds != null) {
      map['rounds'] = Variable<int>(rounds);
    }
    if (!nullToAbsent || holdType != null) {
      map['hold_type'] = Variable<String>(holdType);
    }
    return map;
  }

  WorkoutSetsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsTableCompanion(
      id: Value(id),
      exerciseEntryId: Value(exerciseEntryId),
      type: Value(type),
      weight:
          weight == null && nullToAbsent ? const Value.absent() : Value(weight),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      distance: distance == null && nullToAbsent
          ? const Value.absent()
          : Value(distance),
      workTime: workTime == null && nullToAbsent
          ? const Value.absent()
          : Value(workTime),
      restTime: restTime == null && nullToAbsent
          ? const Value.absent()
          : Value(restTime),
      perceivedExertion: perceivedExertion == null && nullToAbsent
          ? const Value.absent()
          : Value(perceivedExertion),
      completed: Value(completed),
      order: Value(order),
      timestamp: Value(timestamp),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      heartRate: heartRate == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRate),
      powerWatts: powerWatts == null && nullToAbsent
          ? const Value.absent()
          : Value(powerWatts),
      cadence: cadence == null && nullToAbsent
          ? const Value.absent()
          : Value(cadence),
      workSec: workSec == null && nullToAbsent
          ? const Value.absent()
          : Value(workSec),
      restSec: restSec == null && nullToAbsent
          ? const Value.absent()
          : Value(restSec),
      rounds:
          rounds == null && nullToAbsent ? const Value.absent() : Value(rounds),
      holdType: holdType == null && nullToAbsent
          ? const Value.absent()
          : Value(holdType),
    );
  }

  factory WorkoutSetsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSetsTableData(
      id: serializer.fromJson<String>(json['id']),
      exerciseEntryId: serializer.fromJson<String>(json['exerciseEntryId']),
      type: serializer.fromJson<String>(json['type']),
      weight: serializer.fromJson<double?>(json['weight']),
      reps: serializer.fromJson<int?>(json['reps']),
      duration: serializer.fromJson<int?>(json['duration']),
      distance: serializer.fromJson<double?>(json['distance']),
      workTime: serializer.fromJson<int?>(json['workTime']),
      restTime: serializer.fromJson<int?>(json['restTime']),
      perceivedExertion:
          serializer.fromJson<double?>(json['perceivedExertion']),
      completed: serializer.fromJson<bool>(json['completed']),
      order: serializer.fromJson<int>(json['order']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      distanceMeters: serializer.fromJson<double?>(json['distanceMeters']),
      heartRate: serializer.fromJson<int?>(json['heartRate']),
      powerWatts: serializer.fromJson<double?>(json['powerWatts']),
      cadence: serializer.fromJson<int?>(json['cadence']),
      workSec: serializer.fromJson<int?>(json['workSec']),
      restSec: serializer.fromJson<int?>(json['restSec']),
      rounds: serializer.fromJson<int?>(json['rounds']),
      holdType: serializer.fromJson<String?>(json['holdType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'exerciseEntryId': serializer.toJson<String>(exerciseEntryId),
      'type': serializer.toJson<String>(type),
      'weight': serializer.toJson<double?>(weight),
      'reps': serializer.toJson<int?>(reps),
      'duration': serializer.toJson<int?>(duration),
      'distance': serializer.toJson<double?>(distance),
      'workTime': serializer.toJson<int?>(workTime),
      'restTime': serializer.toJson<int?>(restTime),
      'perceivedExertion': serializer.toJson<double?>(perceivedExertion),
      'completed': serializer.toJson<bool>(completed),
      'order': serializer.toJson<int>(order),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'distanceMeters': serializer.toJson<double?>(distanceMeters),
      'heartRate': serializer.toJson<int?>(heartRate),
      'powerWatts': serializer.toJson<double?>(powerWatts),
      'cadence': serializer.toJson<int?>(cadence),
      'workSec': serializer.toJson<int?>(workSec),
      'restSec': serializer.toJson<int?>(restSec),
      'rounds': serializer.toJson<int?>(rounds),
      'holdType': serializer.toJson<String?>(holdType),
    };
  }

  WorkoutSetsTableData copyWith(
          {String? id,
          String? exerciseEntryId,
          String? type,
          Value<double?> weight = const Value.absent(),
          Value<int?> reps = const Value.absent(),
          Value<int?> duration = const Value.absent(),
          Value<double?> distance = const Value.absent(),
          Value<int?> workTime = const Value.absent(),
          Value<int?> restTime = const Value.absent(),
          Value<double?> perceivedExertion = const Value.absent(),
          bool? completed,
          int? order,
          DateTime? timestamp,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<double?> distanceMeters = const Value.absent(),
          Value<int?> heartRate = const Value.absent(),
          Value<double?> powerWatts = const Value.absent(),
          Value<int?> cadence = const Value.absent(),
          Value<int?> workSec = const Value.absent(),
          Value<int?> restSec = const Value.absent(),
          Value<int?> rounds = const Value.absent(),
          Value<String?> holdType = const Value.absent()}) =>
      WorkoutSetsTableData(
        id: id ?? this.id,
        exerciseEntryId: exerciseEntryId ?? this.exerciseEntryId,
        type: type ?? this.type,
        weight: weight.present ? weight.value : this.weight,
        reps: reps.present ? reps.value : this.reps,
        duration: duration.present ? duration.value : this.duration,
        distance: distance.present ? distance.value : this.distance,
        workTime: workTime.present ? workTime.value : this.workTime,
        restTime: restTime.present ? restTime.value : this.restTime,
        perceivedExertion: perceivedExertion.present
            ? perceivedExertion.value
            : this.perceivedExertion,
        completed: completed ?? this.completed,
        order: order ?? this.order,
        timestamp: timestamp ?? this.timestamp,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        distanceMeters:
            distanceMeters.present ? distanceMeters.value : this.distanceMeters,
        heartRate: heartRate.present ? heartRate.value : this.heartRate,
        powerWatts: powerWatts.present ? powerWatts.value : this.powerWatts,
        cadence: cadence.present ? cadence.value : this.cadence,
        workSec: workSec.present ? workSec.value : this.workSec,
        restSec: restSec.present ? restSec.value : this.restSec,
        rounds: rounds.present ? rounds.value : this.rounds,
        holdType: holdType.present ? holdType.value : this.holdType,
      );
  WorkoutSetsTableData copyWithCompanion(WorkoutSetsTableCompanion data) {
    return WorkoutSetsTableData(
      id: data.id.present ? data.id.value : this.id,
      exerciseEntryId: data.exerciseEntryId.present
          ? data.exerciseEntryId.value
          : this.exerciseEntryId,
      type: data.type.present ? data.type.value : this.type,
      weight: data.weight.present ? data.weight.value : this.weight,
      reps: data.reps.present ? data.reps.value : this.reps,
      duration: data.duration.present ? data.duration.value : this.duration,
      distance: data.distance.present ? data.distance.value : this.distance,
      workTime: data.workTime.present ? data.workTime.value : this.workTime,
      restTime: data.restTime.present ? data.restTime.value : this.restTime,
      perceivedExertion: data.perceivedExertion.present
          ? data.perceivedExertion.value
          : this.perceivedExertion,
      completed: data.completed.present ? data.completed.value : this.completed,
      order: data.order.present ? data.order.value : this.order,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      heartRate: data.heartRate.present ? data.heartRate.value : this.heartRate,
      powerWatts:
          data.powerWatts.present ? data.powerWatts.value : this.powerWatts,
      cadence: data.cadence.present ? data.cadence.value : this.cadence,
      workSec: data.workSec.present ? data.workSec.value : this.workSec,
      restSec: data.restSec.present ? data.restSec.value : this.restSec,
      rounds: data.rounds.present ? data.rounds.value : this.rounds,
      holdType: data.holdType.present ? data.holdType.value : this.holdType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsTableData(')
          ..write('id: $id, ')
          ..write('exerciseEntryId: $exerciseEntryId, ')
          ..write('type: $type, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('duration: $duration, ')
          ..write('distance: $distance, ')
          ..write('workTime: $workTime, ')
          ..write('restTime: $restTime, ')
          ..write('perceivedExertion: $perceivedExertion, ')
          ..write('completed: $completed, ')
          ..write('order: $order, ')
          ..write('timestamp: $timestamp, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('heartRate: $heartRate, ')
          ..write('powerWatts: $powerWatts, ')
          ..write('cadence: $cadence, ')
          ..write('workSec: $workSec, ')
          ..write('restSec: $restSec, ')
          ..write('rounds: $rounds, ')
          ..write('holdType: $holdType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        exerciseEntryId,
        type,
        weight,
        reps,
        duration,
        distance,
        workTime,
        restTime,
        perceivedExertion,
        completed,
        order,
        timestamp,
        notes,
        createdAt,
        updatedAt,
        distanceMeters,
        heartRate,
        powerWatts,
        cadence,
        workSec,
        restSec,
        rounds,
        holdType
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSetsTableData &&
          other.id == this.id &&
          other.exerciseEntryId == this.exerciseEntryId &&
          other.type == this.type &&
          other.weight == this.weight &&
          other.reps == this.reps &&
          other.duration == this.duration &&
          other.distance == this.distance &&
          other.workTime == this.workTime &&
          other.restTime == this.restTime &&
          other.perceivedExertion == this.perceivedExertion &&
          other.completed == this.completed &&
          other.order == this.order &&
          other.timestamp == this.timestamp &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.distanceMeters == this.distanceMeters &&
          other.heartRate == this.heartRate &&
          other.powerWatts == this.powerWatts &&
          other.cadence == this.cadence &&
          other.workSec == this.workSec &&
          other.restSec == this.restSec &&
          other.rounds == this.rounds &&
          other.holdType == this.holdType);
}

class WorkoutSetsTableCompanion extends UpdateCompanion<WorkoutSetsTableData> {
  final Value<String> id;
  final Value<String> exerciseEntryId;
  final Value<String> type;
  final Value<double?> weight;
  final Value<int?> reps;
  final Value<int?> duration;
  final Value<double?> distance;
  final Value<int?> workTime;
  final Value<int?> restTime;
  final Value<double?> perceivedExertion;
  final Value<bool> completed;
  final Value<int> order;
  final Value<DateTime> timestamp;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<double?> distanceMeters;
  final Value<int?> heartRate;
  final Value<double?> powerWatts;
  final Value<int?> cadence;
  final Value<int?> workSec;
  final Value<int?> restSec;
  final Value<int?> rounds;
  final Value<String?> holdType;
  final Value<int> rowid;
  const WorkoutSetsTableCompanion({
    this.id = const Value.absent(),
    this.exerciseEntryId = const Value.absent(),
    this.type = const Value.absent(),
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    this.duration = const Value.absent(),
    this.distance = const Value.absent(),
    this.workTime = const Value.absent(),
    this.restTime = const Value.absent(),
    this.perceivedExertion = const Value.absent(),
    this.completed = const Value.absent(),
    this.order = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.powerWatts = const Value.absent(),
    this.cadence = const Value.absent(),
    this.workSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.rounds = const Value.absent(),
    this.holdType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetsTableCompanion.insert({
    required String id,
    required String exerciseEntryId,
    required String type,
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    this.duration = const Value.absent(),
    this.distance = const Value.absent(),
    this.workTime = const Value.absent(),
    this.restTime = const Value.absent(),
    this.perceivedExertion = const Value.absent(),
    this.completed = const Value.absent(),
    required int order,
    required DateTime timestamp,
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.distanceMeters = const Value.absent(),
    this.heartRate = const Value.absent(),
    this.powerWatts = const Value.absent(),
    this.cadence = const Value.absent(),
    this.workSec = const Value.absent(),
    this.restSec = const Value.absent(),
    this.rounds = const Value.absent(),
    this.holdType = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        exerciseEntryId = Value(exerciseEntryId),
        type = Value(type),
        order = Value(order),
        timestamp = Value(timestamp),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WorkoutSetsTableData> custom({
    Expression<String>? id,
    Expression<String>? exerciseEntryId,
    Expression<String>? type,
    Expression<double>? weight,
    Expression<int>? reps,
    Expression<int>? duration,
    Expression<double>? distance,
    Expression<int>? workTime,
    Expression<int>? restTime,
    Expression<double>? perceivedExertion,
    Expression<bool>? completed,
    Expression<int>? order,
    Expression<DateTime>? timestamp,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<double>? distanceMeters,
    Expression<int>? heartRate,
    Expression<double>? powerWatts,
    Expression<int>? cadence,
    Expression<int>? workSec,
    Expression<int>? restSec,
    Expression<int>? rounds,
    Expression<String>? holdType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseEntryId != null) 'exercise_entry_id': exerciseEntryId,
      if (type != null) 'type': type,
      if (weight != null) 'weight': weight,
      if (reps != null) 'reps': reps,
      if (duration != null) 'duration': duration,
      if (distance != null) 'distance': distance,
      if (workTime != null) 'work_time': workTime,
      if (restTime != null) 'rest_time': restTime,
      if (perceivedExertion != null) 'perceived_exertion': perceivedExertion,
      if (completed != null) 'completed': completed,
      if (order != null) 'order': order,
      if (timestamp != null) 'timestamp': timestamp,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (heartRate != null) 'heart_rate': heartRate,
      if (powerWatts != null) 'power_watts': powerWatts,
      if (cadence != null) 'cadence': cadence,
      if (workSec != null) 'work_sec': workSec,
      if (restSec != null) 'rest_sec': restSec,
      if (rounds != null) 'rounds': rounds,
      if (holdType != null) 'hold_type': holdType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? exerciseEntryId,
      Value<String>? type,
      Value<double?>? weight,
      Value<int?>? reps,
      Value<int?>? duration,
      Value<double?>? distance,
      Value<int?>? workTime,
      Value<int?>? restTime,
      Value<double?>? perceivedExertion,
      Value<bool>? completed,
      Value<int>? order,
      Value<DateTime>? timestamp,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<double?>? distanceMeters,
      Value<int?>? heartRate,
      Value<double?>? powerWatts,
      Value<int?>? cadence,
      Value<int?>? workSec,
      Value<int?>? restSec,
      Value<int?>? rounds,
      Value<String?>? holdType,
      Value<int>? rowid}) {
    return WorkoutSetsTableCompanion(
      id: id ?? this.id,
      exerciseEntryId: exerciseEntryId ?? this.exerciseEntryId,
      type: type ?? this.type,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      duration: duration ?? this.duration,
      distance: distance ?? this.distance,
      workTime: workTime ?? this.workTime,
      restTime: restTime ?? this.restTime,
      perceivedExertion: perceivedExertion ?? this.perceivedExertion,
      completed: completed ?? this.completed,
      order: order ?? this.order,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      heartRate: heartRate ?? this.heartRate,
      powerWatts: powerWatts ?? this.powerWatts,
      cadence: cadence ?? this.cadence,
      workSec: workSec ?? this.workSec,
      restSec: restSec ?? this.restSec,
      rounds: rounds ?? this.rounds,
      holdType: holdType ?? this.holdType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (exerciseEntryId.present) {
      map['exercise_entry_id'] = Variable<String>(exerciseEntryId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    if (distance.present) {
      map['distance'] = Variable<double>(distance.value);
    }
    if (workTime.present) {
      map['work_time'] = Variable<int>(workTime.value);
    }
    if (restTime.present) {
      map['rest_time'] = Variable<int>(restTime.value);
    }
    if (perceivedExertion.present) {
      map['perceived_exertion'] = Variable<double>(perceivedExertion.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (heartRate.present) {
      map['heart_rate'] = Variable<int>(heartRate.value);
    }
    if (powerWatts.present) {
      map['power_watts'] = Variable<double>(powerWatts.value);
    }
    if (cadence.present) {
      map['cadence'] = Variable<int>(cadence.value);
    }
    if (workSec.present) {
      map['work_sec'] = Variable<int>(workSec.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (rounds.present) {
      map['rounds'] = Variable<int>(rounds.value);
    }
    if (holdType.present) {
      map['hold_type'] = Variable<String>(holdType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsTableCompanion(')
          ..write('id: $id, ')
          ..write('exerciseEntryId: $exerciseEntryId, ')
          ..write('type: $type, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('duration: $duration, ')
          ..write('distance: $distance, ')
          ..write('workTime: $workTime, ')
          ..write('restTime: $restTime, ')
          ..write('perceivedExertion: $perceivedExertion, ')
          ..write('completed: $completed, ')
          ..write('order: $order, ')
          ..write('timestamp: $timestamp, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('heartRate: $heartRate, ')
          ..write('powerWatts: $powerWatts, ')
          ..write('cadence: $cadence, ')
          ..write('workSec: $workSec, ')
          ..write('restSec: $restSec, ')
          ..write('rounds: $rounds, ')
          ..write('holdType: $holdType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedbackTableTable extends FeedbackTable
    with TableInfo<$FeedbackTableTable, FeedbackTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbackTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _screenshotMeta =
      const VerificationMeta('screenshot');
  @override
  late final GeneratedColumn<String> screenshot = GeneratedColumn<String>(
      'screenshot', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceInfoMeta =
      const VerificationMeta('deviceInfo');
  @override
  late final GeneratedColumn<String> deviceInfo = GeneratedColumn<String>(
      'device_info', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _appVersionMeta =
      const VerificationMeta('appVersion');
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
      'app_version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _submittedAtMeta =
      const VerificationMeta('submittedAt');
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
      'submitted_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _submittedAtCloudMeta =
      const VerificationMeta('submittedAtCloud');
  @override
  late final GeneratedColumn<DateTime> submittedAtCloud =
      GeneratedColumn<DateTime>('submitted_at_cloud', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _adminResponseMeta =
      const VerificationMeta('adminResponse');
  @override
  late final GeneratedColumn<String> adminResponse = GeneratedColumn<String>(
      'admin_response', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reviewedAtMeta =
      const VerificationMeta('reviewedAt');
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
      'reviewed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
      'remote_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _shouldRetryMeta =
      const VerificationMeta('shouldRetry');
  @override
  late final GeneratedColumn<bool> shouldRetry = GeneratedColumn<bool>(
      'should_retry', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("should_retry" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        content,
        type,
        screenshot,
        status,
        deviceInfo,
        appVersion,
        submittedAt,
        submittedAtCloud,
        adminResponse,
        reviewedAt,
        remoteId,
        retryCount,
        shouldRetry,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback_table';
  @override
  VerificationContext validateIntegrity(Insertable<FeedbackTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('screenshot')) {
      context.handle(
          _screenshotMeta,
          screenshot.isAcceptableOrUnknown(
              data['screenshot']!, _screenshotMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('device_info')) {
      context.handle(
          _deviceInfoMeta,
          deviceInfo.isAcceptableOrUnknown(
              data['device_info']!, _deviceInfoMeta));
    } else if (isInserting) {
      context.missing(_deviceInfoMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
          _appVersionMeta,
          appVersion.isAcceptableOrUnknown(
              data['app_version']!, _appVersionMeta));
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
          _submittedAtMeta,
          submittedAt.isAcceptableOrUnknown(
              data['submitted_at']!, _submittedAtMeta));
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    if (data.containsKey('submitted_at_cloud')) {
      context.handle(
          _submittedAtCloudMeta,
          submittedAtCloud.isAcceptableOrUnknown(
              data['submitted_at_cloud']!, _submittedAtCloudMeta));
    }
    if (data.containsKey('admin_response')) {
      context.handle(
          _adminResponseMeta,
          adminResponse.isAcceptableOrUnknown(
              data['admin_response']!, _adminResponseMeta));
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
          _reviewedAtMeta,
          reviewedAt.isAcceptableOrUnknown(
              data['reviewed_at']!, _reviewedAtMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('should_retry')) {
      context.handle(
          _shouldRetryMeta,
          shouldRetry.isAcceptableOrUnknown(
              data['should_retry']!, _shouldRetryMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      screenshot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}screenshot']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deviceInfo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_info'])!,
      appVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}app_version'])!,
      submittedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}submitted_at'])!,
      submittedAtCloud: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}submitted_at_cloud']),
      adminResponse: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}admin_response']),
      reviewedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}reviewed_at']),
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_id']),
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      shouldRetry: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}should_retry'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $FeedbackTableTable createAlias(String alias) {
    return $FeedbackTableTable(attachedDatabase, alias);
  }
}

class FeedbackTableData extends DataClass
    implements Insertable<FeedbackTableData> {
  /// Unique feedback identifier
  final String id;

  /// Foreign key to UsersTable.id
  final String userId;

  /// Feedback content (max 1000 characters)
  final String content;

  /// Feedback type
  final String type;

  /// Screenshot data (Base64 encoded)
  final String? screenshot;

  /// Current feedback status
  final String status;

  /// Device information (JSON encoded)
  final String deviceInfo;

  /// App version when feedback was submitted
  final String appVersion;

  /// When feedback was created locally
  final DateTime submittedAt;

  /// When feedback was submitted to cloud (null if not synced)
  final DateTime? submittedAtCloud;

  /// Admin response to feedback
  final String? adminResponse;

  /// When admin responded
  final DateTime? reviewedAt;

  /// Remote feedback ID from server
  final String? remoteId;

  /// Number of retry attempts for cloud submission
  final int retryCount;

  /// Whether to retry cloud submission
  final bool shouldRetry;

  /// When this feedback record was created
  final DateTime createdAt;

  /// When this feedback record was last updated
  final DateTime updatedAt;
  const FeedbackTableData(
      {required this.id,
      required this.userId,
      required this.content,
      required this.type,
      this.screenshot,
      required this.status,
      required this.deviceInfo,
      required this.appVersion,
      required this.submittedAt,
      this.submittedAtCloud,
      this.adminResponse,
      this.reviewedAt,
      this.remoteId,
      required this.retryCount,
      required this.shouldRetry,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['content'] = Variable<String>(content);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || screenshot != null) {
      map['screenshot'] = Variable<String>(screenshot);
    }
    map['status'] = Variable<String>(status);
    map['device_info'] = Variable<String>(deviceInfo);
    map['app_version'] = Variable<String>(appVersion);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    if (!nullToAbsent || submittedAtCloud != null) {
      map['submitted_at_cloud'] = Variable<DateTime>(submittedAtCloud);
    }
    if (!nullToAbsent || adminResponse != null) {
      map['admin_response'] = Variable<String>(adminResponse);
    }
    if (!nullToAbsent || reviewedAt != null) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    }
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['retry_count'] = Variable<int>(retryCount);
    map['should_retry'] = Variable<bool>(shouldRetry);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FeedbackTableCompanion toCompanion(bool nullToAbsent) {
    return FeedbackTableCompanion(
      id: Value(id),
      userId: Value(userId),
      content: Value(content),
      type: Value(type),
      screenshot: screenshot == null && nullToAbsent
          ? const Value.absent()
          : Value(screenshot),
      status: Value(status),
      deviceInfo: Value(deviceInfo),
      appVersion: Value(appVersion),
      submittedAt: Value(submittedAt),
      submittedAtCloud: submittedAtCloud == null && nullToAbsent
          ? const Value.absent()
          : Value(submittedAtCloud),
      adminResponse: adminResponse == null && nullToAbsent
          ? const Value.absent()
          : Value(adminResponse),
      reviewedAt: reviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedAt),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      retryCount: Value(retryCount),
      shouldRetry: Value(shouldRetry),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FeedbackTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      content: serializer.fromJson<String>(json['content']),
      type: serializer.fromJson<String>(json['type']),
      screenshot: serializer.fromJson<String?>(json['screenshot']),
      status: serializer.fromJson<String>(json['status']),
      deviceInfo: serializer.fromJson<String>(json['deviceInfo']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
      submittedAtCloud:
          serializer.fromJson<DateTime?>(json['submittedAtCloud']),
      adminResponse: serializer.fromJson<String?>(json['adminResponse']),
      reviewedAt: serializer.fromJson<DateTime?>(json['reviewedAt']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      shouldRetry: serializer.fromJson<bool>(json['shouldRetry']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'content': serializer.toJson<String>(content),
      'type': serializer.toJson<String>(type),
      'screenshot': serializer.toJson<String?>(screenshot),
      'status': serializer.toJson<String>(status),
      'deviceInfo': serializer.toJson<String>(deviceInfo),
      'appVersion': serializer.toJson<String>(appVersion),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
      'submittedAtCloud': serializer.toJson<DateTime?>(submittedAtCloud),
      'adminResponse': serializer.toJson<String?>(adminResponse),
      'reviewedAt': serializer.toJson<DateTime?>(reviewedAt),
      'remoteId': serializer.toJson<String?>(remoteId),
      'retryCount': serializer.toJson<int>(retryCount),
      'shouldRetry': serializer.toJson<bool>(shouldRetry),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FeedbackTableData copyWith(
          {String? id,
          String? userId,
          String? content,
          String? type,
          Value<String?> screenshot = const Value.absent(),
          String? status,
          String? deviceInfo,
          String? appVersion,
          DateTime? submittedAt,
          Value<DateTime?> submittedAtCloud = const Value.absent(),
          Value<String?> adminResponse = const Value.absent(),
          Value<DateTime?> reviewedAt = const Value.absent(),
          Value<String?> remoteId = const Value.absent(),
          int? retryCount,
          bool? shouldRetry,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      FeedbackTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        content: content ?? this.content,
        type: type ?? this.type,
        screenshot: screenshot.present ? screenshot.value : this.screenshot,
        status: status ?? this.status,
        deviceInfo: deviceInfo ?? this.deviceInfo,
        appVersion: appVersion ?? this.appVersion,
        submittedAt: submittedAt ?? this.submittedAt,
        submittedAtCloud: submittedAtCloud.present
            ? submittedAtCloud.value
            : this.submittedAtCloud,
        adminResponse:
            adminResponse.present ? adminResponse.value : this.adminResponse,
        reviewedAt: reviewedAt.present ? reviewedAt.value : this.reviewedAt,
        remoteId: remoteId.present ? remoteId.value : this.remoteId,
        retryCount: retryCount ?? this.retryCount,
        shouldRetry: shouldRetry ?? this.shouldRetry,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  FeedbackTableData copyWithCompanion(FeedbackTableCompanion data) {
    return FeedbackTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      content: data.content.present ? data.content.value : this.content,
      type: data.type.present ? data.type.value : this.type,
      screenshot:
          data.screenshot.present ? data.screenshot.value : this.screenshot,
      status: data.status.present ? data.status.value : this.status,
      deviceInfo:
          data.deviceInfo.present ? data.deviceInfo.value : this.deviceInfo,
      appVersion:
          data.appVersion.present ? data.appVersion.value : this.appVersion,
      submittedAt:
          data.submittedAt.present ? data.submittedAt.value : this.submittedAt,
      submittedAtCloud: data.submittedAtCloud.present
          ? data.submittedAtCloud.value
          : this.submittedAtCloud,
      adminResponse: data.adminResponse.present
          ? data.adminResponse.value
          : this.adminResponse,
      reviewedAt:
          data.reviewedAt.present ? data.reviewedAt.value : this.reviewedAt,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      shouldRetry:
          data.shouldRetry.present ? data.shouldRetry.value : this.shouldRetry,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('content: $content, ')
          ..write('type: $type, ')
          ..write('screenshot: $screenshot, ')
          ..write('status: $status, ')
          ..write('deviceInfo: $deviceInfo, ')
          ..write('appVersion: $appVersion, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('submittedAtCloud: $submittedAtCloud, ')
          ..write('adminResponse: $adminResponse, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('remoteId: $remoteId, ')
          ..write('retryCount: $retryCount, ')
          ..write('shouldRetry: $shouldRetry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      userId,
      content,
      type,
      screenshot,
      status,
      deviceInfo,
      appVersion,
      submittedAt,
      submittedAtCloud,
      adminResponse,
      reviewedAt,
      remoteId,
      retryCount,
      shouldRetry,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.content == this.content &&
          other.type == this.type &&
          other.screenshot == this.screenshot &&
          other.status == this.status &&
          other.deviceInfo == this.deviceInfo &&
          other.appVersion == this.appVersion &&
          other.submittedAt == this.submittedAt &&
          other.submittedAtCloud == this.submittedAtCloud &&
          other.adminResponse == this.adminResponse &&
          other.reviewedAt == this.reviewedAt &&
          other.remoteId == this.remoteId &&
          other.retryCount == this.retryCount &&
          other.shouldRetry == this.shouldRetry &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FeedbackTableCompanion extends UpdateCompanion<FeedbackTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> content;
  final Value<String> type;
  final Value<String?> screenshot;
  final Value<String> status;
  final Value<String> deviceInfo;
  final Value<String> appVersion;
  final Value<DateTime> submittedAt;
  final Value<DateTime?> submittedAtCloud;
  final Value<String?> adminResponse;
  final Value<DateTime?> reviewedAt;
  final Value<String?> remoteId;
  final Value<int> retryCount;
  final Value<bool> shouldRetry;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FeedbackTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.content = const Value.absent(),
    this.type = const Value.absent(),
    this.screenshot = const Value.absent(),
    this.status = const Value.absent(),
    this.deviceInfo = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.submittedAtCloud = const Value.absent(),
    this.adminResponse = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.shouldRetry = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedbackTableCompanion.insert({
    required String id,
    required String userId,
    required String content,
    required String type,
    this.screenshot = const Value.absent(),
    required String status,
    required String deviceInfo,
    required String appVersion,
    required DateTime submittedAt,
    this.submittedAtCloud = const Value.absent(),
    this.adminResponse = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.shouldRetry = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        content = Value(content),
        type = Value(type),
        status = Value(status),
        deviceInfo = Value(deviceInfo),
        appVersion = Value(appVersion),
        submittedAt = Value(submittedAt),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FeedbackTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? content,
    Expression<String>? type,
    Expression<String>? screenshot,
    Expression<String>? status,
    Expression<String>? deviceInfo,
    Expression<String>? appVersion,
    Expression<DateTime>? submittedAt,
    Expression<DateTime>? submittedAtCloud,
    Expression<String>? adminResponse,
    Expression<DateTime>? reviewedAt,
    Expression<String>? remoteId,
    Expression<int>? retryCount,
    Expression<bool>? shouldRetry,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (content != null) 'content': content,
      if (type != null) 'type': type,
      if (screenshot != null) 'screenshot': screenshot,
      if (status != null) 'status': status,
      if (deviceInfo != null) 'device_info': deviceInfo,
      if (appVersion != null) 'app_version': appVersion,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (submittedAtCloud != null) 'submitted_at_cloud': submittedAtCloud,
      if (adminResponse != null) 'admin_response': adminResponse,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (remoteId != null) 'remote_id': remoteId,
      if (retryCount != null) 'retry_count': retryCount,
      if (shouldRetry != null) 'should_retry': shouldRetry,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedbackTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? content,
      Value<String>? type,
      Value<String?>? screenshot,
      Value<String>? status,
      Value<String>? deviceInfo,
      Value<String>? appVersion,
      Value<DateTime>? submittedAt,
      Value<DateTime?>? submittedAtCloud,
      Value<String?>? adminResponse,
      Value<DateTime?>? reviewedAt,
      Value<String?>? remoteId,
      Value<int>? retryCount,
      Value<bool>? shouldRetry,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return FeedbackTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      type: type ?? this.type,
      screenshot: screenshot ?? this.screenshot,
      status: status ?? this.status,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      appVersion: appVersion ?? this.appVersion,
      submittedAt: submittedAt ?? this.submittedAt,
      submittedAtCloud: submittedAtCloud ?? this.submittedAtCloud,
      adminResponse: adminResponse ?? this.adminResponse,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      remoteId: remoteId ?? this.remoteId,
      retryCount: retryCount ?? this.retryCount,
      shouldRetry: shouldRetry ?? this.shouldRetry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (screenshot.present) {
      map['screenshot'] = Variable<String>(screenshot.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deviceInfo.present) {
      map['device_info'] = Variable<String>(deviceInfo.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (submittedAtCloud.present) {
      map['submitted_at_cloud'] = Variable<DateTime>(submittedAtCloud.value);
    }
    if (adminResponse.present) {
      map['admin_response'] = Variable<String>(adminResponse.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (shouldRetry.present) {
      map['should_retry'] = Variable<bool>(shouldRetry.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('content: $content, ')
          ..write('type: $type, ')
          ..write('screenshot: $screenshot, ')
          ..write('status: $status, ')
          ..write('deviceInfo: $deviceInfo, ')
          ..write('appVersion: $appVersion, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('submittedAtCloud: $submittedAtCloud, ')
          ..write('adminResponse: $adminResponse, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('remoteId: $remoteId, ')
          ..write('retryCount: $retryCount, ')
          ..write('shouldRetry: $shouldRetry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutDraftsTableTable extends WorkoutDraftsTable
    with TableInfo<$WorkoutDraftsTableTable, WorkoutDraftsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutDraftsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _workoutIdMeta =
      const VerificationMeta('workoutId');
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
      'workout_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _draftJsonMeta =
      const VerificationMeta('draftJson');
  @override
  late final GeneratedColumn<String> draftJson = GeneratedColumn<String>(
      'draft_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [workoutId, draftJson, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_drafts_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<WorkoutDraftsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('workout_id')) {
      context.handle(_workoutIdMeta,
          workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta));
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('draft_json')) {
      context.handle(_draftJsonMeta,
          draftJson.isAcceptableOrUnknown(data['draft_json']!, _draftJsonMeta));
    } else if (isInserting) {
      context.missing(_draftJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {workoutId};
  @override
  WorkoutDraftsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutDraftsTableData(
      workoutId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}workout_id'])!,
      draftJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}draft_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $WorkoutDraftsTableTable createAlias(String alias) {
    return $WorkoutDraftsTableTable(attachedDatabase, alias);
  }
}

class WorkoutDraftsTableData extends DataClass
    implements Insertable<WorkoutDraftsTableData> {
  /// Foreign key to WorkoutsTable.id (also serves as PK)
  final String workoutId;

  /// Complete draft state as JSON
  /// Includes workout metadata, exercises, and sets
  /// Size cap: warn if > 128KB (something's wrong)
  final String draftJson;

  /// When this draft was first created
  final DateTime createdAt;

  /// When this draft was last updated
  final DateTime updatedAt;
  const WorkoutDraftsTableData(
      {required this.workoutId,
      required this.draftJson,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['workout_id'] = Variable<String>(workoutId);
    map['draft_json'] = Variable<String>(draftJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorkoutDraftsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutDraftsTableCompanion(
      workoutId: Value(workoutId),
      draftJson: Value(draftJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkoutDraftsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutDraftsTableData(
      workoutId: serializer.fromJson<String>(json['workoutId']),
      draftJson: serializer.fromJson<String>(json['draftJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'workoutId': serializer.toJson<String>(workoutId),
      'draftJson': serializer.toJson<String>(draftJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorkoutDraftsTableData copyWith(
          {String? workoutId,
          String? draftJson,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      WorkoutDraftsTableData(
        workoutId: workoutId ?? this.workoutId,
        draftJson: draftJson ?? this.draftJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  WorkoutDraftsTableData copyWithCompanion(WorkoutDraftsTableCompanion data) {
    return WorkoutDraftsTableData(
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      draftJson: data.draftJson.present ? data.draftJson.value : this.draftJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutDraftsTableData(')
          ..write('workoutId: $workoutId, ')
          ..write('draftJson: $draftJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(workoutId, draftJson, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutDraftsTableData &&
          other.workoutId == this.workoutId &&
          other.draftJson == this.draftJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorkoutDraftsTableCompanion
    extends UpdateCompanion<WorkoutDraftsTableData> {
  final Value<String> workoutId;
  final Value<String> draftJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorkoutDraftsTableCompanion({
    this.workoutId = const Value.absent(),
    this.draftJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutDraftsTableCompanion.insert({
    required String workoutId,
    required String draftJson,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : workoutId = Value(workoutId),
        draftJson = Value(draftJson),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WorkoutDraftsTableData> custom({
    Expression<String>? workoutId,
    Expression<String>? draftJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (workoutId != null) 'workout_id': workoutId,
      if (draftJson != null) 'draft_json': draftJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutDraftsTableCompanion copyWith(
      {Value<String>? workoutId,
      Value<String>? draftJson,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return WorkoutDraftsTableCompanion(
      workoutId: workoutId ?? this.workoutId,
      draftJson: draftJson ?? this.draftJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (draftJson.present) {
      map['draft_json'] = Variable<String>(draftJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutDraftsTableCompanion(')
          ..write('workoutId: $workoutId, ')
          ..write('draftJson: $draftJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTableTable usersTable = $UsersTableTable(this);
  late final $UserPreferencesTableTable userPreferencesTable =
      $UserPreferencesTableTable(this);
  late final $ExercisesTableTable exercisesTable = $ExercisesTableTable(this);
  late final $WorkoutsTableTable workoutsTable = $WorkoutsTableTable(this);
  late final $ExerciseEntriesTableTable exerciseEntriesTable =
      $ExerciseEntriesTableTable(this);
  late final $WorkoutSetsTableTable workoutSetsTable =
      $WorkoutSetsTableTable(this);
  late final $FeedbackTableTable feedbackTable = $FeedbackTableTable(this);
  late final $WorkoutDraftsTableTable workoutDraftsTable =
      $WorkoutDraftsTableTable(this);
  late final UserDao userDao = UserDao(this as AppDatabase);
  late final UserPreferencesDao userPreferencesDao =
      UserPreferencesDao(this as AppDatabase);
  late final ExerciseDao exerciseDao = ExerciseDao(this as AppDatabase);
  late final WorkoutDao workoutDao = WorkoutDao(this as AppDatabase);
  late final ExerciseEntryDao exerciseEntryDao =
      ExerciseEntryDao(this as AppDatabase);
  late final WorkoutSetDao workoutSetDao = WorkoutSetDao(this as AppDatabase);
  late final FeedbackDao feedbackDao = FeedbackDao(this as AppDatabase);
  late final WorkoutDraftDao workoutDraftDao =
      WorkoutDraftDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        usersTable,
        userPreferencesTable,
        exercisesTable,
        workoutsTable,
        exerciseEntriesTable,
        workoutSetsTable,
        feedbackTable,
        workoutDraftsTable
      ];
}

typedef $$UsersTableTableCreateCompanionBuilder = UsersTableCompanion Function({
  required String id,
  required String email,
  required String name,
  Value<String?> avatar,
  required DateTime createdAt,
  required DateTime lastLogin,
  Value<int> rowid,
});
typedef $$UsersTableTableUpdateCompanionBuilder = UsersTableCompanion Function({
  Value<String> id,
  Value<String> email,
  Value<String> name,
  Value<String?> avatar,
  Value<DateTime> createdAt,
  Value<DateTime> lastLogin,
  Value<int> rowid,
});

class $$UsersTableTableFilterComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastLogin => $composableBuilder(
      column: $table.lastLogin, builder: (column) => ColumnFilters(column));
}

class $$UsersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatar => $composableBuilder(
      column: $table.avatar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastLogin => $composableBuilder(
      column: $table.lastLogin, builder: (column) => ColumnOrderings(column));
}

class $$UsersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastLogin =>
      $composableBuilder(column: $table.lastLogin, builder: (column) => column);
}

class $$UsersTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTableTable,
    UsersTableData,
    $$UsersTableTableFilterComposer,
    $$UsersTableTableOrderingComposer,
    $$UsersTableTableAnnotationComposer,
    $$UsersTableTableCreateCompanionBuilder,
    $$UsersTableTableUpdateCompanionBuilder,
    (
      UsersTableData,
      BaseReferences<_$AppDatabase, $UsersTableTable, UsersTableData>
    ),
    UsersTableData,
    PrefetchHooks Function()> {
  $$UsersTableTableTableManager(_$AppDatabase db, $UsersTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> avatar = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> lastLogin = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersTableCompanion(
            id: id,
            email: email,
            name: name,
            avatar: avatar,
            createdAt: createdAt,
            lastLogin: lastLogin,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String email,
            required String name,
            Value<String?> avatar = const Value.absent(),
            required DateTime createdAt,
            required DateTime lastLogin,
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersTableCompanion.insert(
            id: id,
            email: email,
            name: name,
            avatar: avatar,
            createdAt: createdAt,
            lastLogin: lastLogin,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UsersTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UsersTableTable,
    UsersTableData,
    $$UsersTableTableFilterComposer,
    $$UsersTableTableOrderingComposer,
    $$UsersTableTableAnnotationComposer,
    $$UsersTableTableCreateCompanionBuilder,
    $$UsersTableTableUpdateCompanionBuilder,
    (
      UsersTableData,
      BaseReferences<_$AppDatabase, $UsersTableTable, UsersTableData>
    ),
    UsersTableData,
    PrefetchHooks Function()>;
typedef $$UserPreferencesTableTableCreateCompanionBuilder
    = UserPreferencesTableCompanion Function({
  required String userId,
  required String units,
  required int defaultRestTime,
  Value<bool> showInstructions,
  Value<bool> playTimerSounds,
  Value<int> autoSaveInterval,
  Value<String> theme,
  Value<String> notifications,
  Value<int> rowid,
});
typedef $$UserPreferencesTableTableUpdateCompanionBuilder
    = UserPreferencesTableCompanion Function({
  Value<String> userId,
  Value<String> units,
  Value<int> defaultRestTime,
  Value<bool> showInstructions,
  Value<bool> playTimerSounds,
  Value<int> autoSaveInterval,
  Value<String> theme,
  Value<String> notifications,
  Value<int> rowid,
});

class $$UserPreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get units => $composableBuilder(
      column: $table.units, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get defaultRestTime => $composableBuilder(
      column: $table.defaultRestTime,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get showInstructions => $composableBuilder(
      column: $table.showInstructions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get playTimerSounds => $composableBuilder(
      column: $table.playTimerSounds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get autoSaveInterval => $composableBuilder(
      column: $table.autoSaveInterval,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notifications => $composableBuilder(
      column: $table.notifications, builder: (column) => ColumnFilters(column));
}

class $$UserPreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get units => $composableBuilder(
      column: $table.units, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get defaultRestTime => $composableBuilder(
      column: $table.defaultRestTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get showInstructions => $composableBuilder(
      column: $table.showInstructions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get playTimerSounds => $composableBuilder(
      column: $table.playTimerSounds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get autoSaveInterval => $composableBuilder(
      column: $table.autoSaveInterval,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get theme => $composableBuilder(
      column: $table.theme, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notifications => $composableBuilder(
      column: $table.notifications,
      builder: (column) => ColumnOrderings(column));
}

class $$UserPreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<int> get defaultRestTime => $composableBuilder(
      column: $table.defaultRestTime, builder: (column) => column);

  GeneratedColumn<bool> get showInstructions => $composableBuilder(
      column: $table.showInstructions, builder: (column) => column);

  GeneratedColumn<bool> get playTimerSounds => $composableBuilder(
      column: $table.playTimerSounds, builder: (column) => column);

  GeneratedColumn<int> get autoSaveInterval => $composableBuilder(
      column: $table.autoSaveInterval, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get notifications => $composableBuilder(
      column: $table.notifications, builder: (column) => column);
}

class $$UserPreferencesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserPreferencesTableTable,
    UserPreferencesTableData,
    $$UserPreferencesTableTableFilterComposer,
    $$UserPreferencesTableTableOrderingComposer,
    $$UserPreferencesTableTableAnnotationComposer,
    $$UserPreferencesTableTableCreateCompanionBuilder,
    $$UserPreferencesTableTableUpdateCompanionBuilder,
    (
      UserPreferencesTableData,
      BaseReferences<_$AppDatabase, $UserPreferencesTableTable,
          UserPreferencesTableData>
    ),
    UserPreferencesTableData,
    PrefetchHooks Function()> {
  $$UserPreferencesTableTableTableManager(
      _$AppDatabase db, $UserPreferencesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> units = const Value.absent(),
            Value<int> defaultRestTime = const Value.absent(),
            Value<bool> showInstructions = const Value.absent(),
            Value<bool> playTimerSounds = const Value.absent(),
            Value<int> autoSaveInterval = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> notifications = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesTableCompanion(
            userId: userId,
            units: units,
            defaultRestTime: defaultRestTime,
            showInstructions: showInstructions,
            playTimerSounds: playTimerSounds,
            autoSaveInterval: autoSaveInterval,
            theme: theme,
            notifications: notifications,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required String units,
            required int defaultRestTime,
            Value<bool> showInstructions = const Value.absent(),
            Value<bool> playTimerSounds = const Value.absent(),
            Value<int> autoSaveInterval = const Value.absent(),
            Value<String> theme = const Value.absent(),
            Value<String> notifications = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserPreferencesTableCompanion.insert(
            userId: userId,
            units: units,
            defaultRestTime: defaultRestTime,
            showInstructions: showInstructions,
            playTimerSounds: playTimerSounds,
            autoSaveInterval: autoSaveInterval,
            theme: theme,
            notifications: notifications,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserPreferencesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $UserPreferencesTableTable,
        UserPreferencesTableData,
        $$UserPreferencesTableTableFilterComposer,
        $$UserPreferencesTableTableOrderingComposer,
        $$UserPreferencesTableTableAnnotationComposer,
        $$UserPreferencesTableTableCreateCompanionBuilder,
        $$UserPreferencesTableTableUpdateCompanionBuilder,
        (
          UserPreferencesTableData,
          BaseReferences<_$AppDatabase, $UserPreferencesTableTable,
              UserPreferencesTableData>
        ),
        UserPreferencesTableData,
        PrefetchHooks Function()>;
typedef $$ExercisesTableTableCreateCompanionBuilder = ExercisesTableCompanion
    Function({
  required String id,
  required String name,
  required String category,
  Value<String> exerciseType,
  required String description,
  required String instructions,
  Value<String?> equipment,
  required String muscleGroups,
  required String images,
  Value<String?> userNotes,
  Value<bool> isUserCreated,
  Value<String?> userId,
  required int createdAt,
  Value<int> updatedAt,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$ExercisesTableTableUpdateCompanionBuilder = ExercisesTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> category,
  Value<String> exerciseType,
  Value<String> description,
  Value<String> instructions,
  Value<String?> equipment,
  Value<String> muscleGroups,
  Value<String> images,
  Value<String?> userNotes,
  Value<bool> isUserCreated,
  Value<String?> userId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<bool> isActive,
  Value<int> rowid,
});

class $$ExercisesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseType => $composableBuilder(
      column: $table.exerciseType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get instructions => $composableBuilder(
      column: $table.instructions, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get equipment => $composableBuilder(
      column: $table.equipment, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroups => $composableBuilder(
      column: $table.muscleGroups, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get images => $composableBuilder(
      column: $table.images, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userNotes => $composableBuilder(
      column: $table.userNotes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isUserCreated => $composableBuilder(
      column: $table.isUserCreated, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));
}

class $$ExercisesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseType => $composableBuilder(
      column: $table.exerciseType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get instructions => $composableBuilder(
      column: $table.instructions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get equipment => $composableBuilder(
      column: $table.equipment, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroups => $composableBuilder(
      column: $table.muscleGroups,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get images => $composableBuilder(
      column: $table.images, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userNotes => $composableBuilder(
      column: $table.userNotes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isUserCreated => $composableBuilder(
      column: $table.isUserCreated,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));
}

class $$ExercisesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTableTable> {
  $$ExercisesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get exerciseType => $composableBuilder(
      column: $table.exerciseType, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
      column: $table.instructions, builder: (column) => column);

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<String> get muscleGroups => $composableBuilder(
      column: $table.muscleGroups, builder: (column) => column);

  GeneratedColumn<String> get images =>
      $composableBuilder(column: $table.images, builder: (column) => column);

  GeneratedColumn<String> get userNotes =>
      $composableBuilder(column: $table.userNotes, builder: (column) => column);

  GeneratedColumn<bool> get isUserCreated => $composableBuilder(
      column: $table.isUserCreated, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$ExercisesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExercisesTableTable,
    ExercisesTableData,
    $$ExercisesTableTableFilterComposer,
    $$ExercisesTableTableOrderingComposer,
    $$ExercisesTableTableAnnotationComposer,
    $$ExercisesTableTableCreateCompanionBuilder,
    $$ExercisesTableTableUpdateCompanionBuilder,
    (
      ExercisesTableData,
      BaseReferences<_$AppDatabase, $ExercisesTableTable, ExercisesTableData>
    ),
    ExercisesTableData,
    PrefetchHooks Function()> {
  $$ExercisesTableTableTableManager(
      _$AppDatabase db, $ExercisesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> exerciseType = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> instructions = const Value.absent(),
            Value<String?> equipment = const Value.absent(),
            Value<String> muscleGroups = const Value.absent(),
            Value<String> images = const Value.absent(),
            Value<String?> userNotes = const Value.absent(),
            Value<bool> isUserCreated = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExercisesTableCompanion(
            id: id,
            name: name,
            category: category,
            exerciseType: exerciseType,
            description: description,
            instructions: instructions,
            equipment: equipment,
            muscleGroups: muscleGroups,
            images: images,
            userNotes: userNotes,
            isUserCreated: isUserCreated,
            userId: userId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isActive: isActive,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String category,
            Value<String> exerciseType = const Value.absent(),
            required String description,
            required String instructions,
            Value<String?> equipment = const Value.absent(),
            required String muscleGroups,
            required String images,
            Value<String?> userNotes = const Value.absent(),
            Value<bool> isUserCreated = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            required int createdAt,
            Value<int> updatedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExercisesTableCompanion.insert(
            id: id,
            name: name,
            category: category,
            exerciseType: exerciseType,
            description: description,
            instructions: instructions,
            equipment: equipment,
            muscleGroups: muscleGroups,
            images: images,
            userNotes: userNotes,
            isUserCreated: isUserCreated,
            userId: userId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            isActive: isActive,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExercisesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExercisesTableTable,
    ExercisesTableData,
    $$ExercisesTableTableFilterComposer,
    $$ExercisesTableTableOrderingComposer,
    $$ExercisesTableTableAnnotationComposer,
    $$ExercisesTableTableCreateCompanionBuilder,
    $$ExercisesTableTableUpdateCompanionBuilder,
    (
      ExercisesTableData,
      BaseReferences<_$AppDatabase, $ExercisesTableTable, ExercisesTableData>
    ),
    ExercisesTableData,
    PrefetchHooks Function()>;
typedef $$WorkoutsTableTableCreateCompanionBuilder = WorkoutsTableCompanion
    Function({
  required String id,
  required String userId,
  required String name,
  required DateTime startTime,
  Value<DateTime?> endTime,
  required String status,
  Value<String?> notes,
  Value<double> totalVolume,
  Value<int> totalExercises,
  Value<int> totalSets,
  Value<int?> duration,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$WorkoutsTableTableUpdateCompanionBuilder = WorkoutsTableCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> name,
  Value<DateTime> startTime,
  Value<DateTime?> endTime,
  Value<String> status,
  Value<String?> notes,
  Value<double> totalVolume,
  Value<int> totalExercises,
  Value<int> totalSets,
  Value<int?> duration,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$WorkoutsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalExercises => $composableBuilder(
      column: $table.totalExercises,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalSets => $composableBuilder(
      column: $table.totalSets, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$WorkoutsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
      column: $table.endTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalExercises => $composableBuilder(
      column: $table.totalExercises,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalSets => $composableBuilder(
      column: $table.totalSets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => column);

  GeneratedColumn<int> get totalExercises => $composableBuilder(
      column: $table.totalExercises, builder: (column) => column);

  GeneratedColumn<int> get totalSets =>
      $composableBuilder(column: $table.totalSets, builder: (column) => column);

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkoutsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutsTableTable,
    WorkoutsTableData,
    $$WorkoutsTableTableFilterComposer,
    $$WorkoutsTableTableOrderingComposer,
    $$WorkoutsTableTableAnnotationComposer,
    $$WorkoutsTableTableCreateCompanionBuilder,
    $$WorkoutsTableTableUpdateCompanionBuilder,
    (
      WorkoutsTableData,
      BaseReferences<_$AppDatabase, $WorkoutsTableTable, WorkoutsTableData>
    ),
    WorkoutsTableData,
    PrefetchHooks Function()> {
  $$WorkoutsTableTableTableManager(_$AppDatabase db, $WorkoutsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<DateTime> startTime = const Value.absent(),
            Value<DateTime?> endTime = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<double> totalVolume = const Value.absent(),
            Value<int> totalExercises = const Value.absent(),
            Value<int> totalSets = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutsTableCompanion(
            id: id,
            userId: userId,
            name: name,
            startTime: startTime,
            endTime: endTime,
            status: status,
            notes: notes,
            totalVolume: totalVolume,
            totalExercises: totalExercises,
            totalSets: totalSets,
            duration: duration,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String name,
            required DateTime startTime,
            Value<DateTime?> endTime = const Value.absent(),
            required String status,
            Value<String?> notes = const Value.absent(),
            Value<double> totalVolume = const Value.absent(),
            Value<int> totalExercises = const Value.absent(),
            Value<int> totalSets = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutsTableCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            startTime: startTime,
            endTime: endTime,
            status: status,
            notes: notes,
            totalVolume: totalVolume,
            totalExercises: totalExercises,
            totalSets: totalSets,
            duration: duration,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WorkoutsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutsTableTable,
    WorkoutsTableData,
    $$WorkoutsTableTableFilterComposer,
    $$WorkoutsTableTableOrderingComposer,
    $$WorkoutsTableTableAnnotationComposer,
    $$WorkoutsTableTableCreateCompanionBuilder,
    $$WorkoutsTableTableUpdateCompanionBuilder,
    (
      WorkoutsTableData,
      BaseReferences<_$AppDatabase, $WorkoutsTableTable, WorkoutsTableData>
    ),
    WorkoutsTableData,
    PrefetchHooks Function()>;
typedef $$ExerciseEntriesTableTableCreateCompanionBuilder
    = ExerciseEntriesTableCompanion Function({
  required String id,
  required String workoutId,
  required String exerciseId,
  Value<String?> notes,
  Value<bool> completed,
  required int order,
  Value<double> totalVolume,
  Value<int> totalSets,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ExerciseEntriesTableTableUpdateCompanionBuilder
    = ExerciseEntriesTableCompanion Function({
  Value<String> id,
  Value<String> workoutId,
  Value<String> exerciseId,
  Value<String?> notes,
  Value<bool> completed,
  Value<int> order,
  Value<double> totalVolume,
  Value<int> totalSets,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ExerciseEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseEntriesTableTable> {
  $$ExerciseEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workoutId => $composableBuilder(
      column: $table.workoutId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalSets => $composableBuilder(
      column: $table.totalSets, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ExerciseEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseEntriesTableTable> {
  $$ExerciseEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workoutId => $composableBuilder(
      column: $table.workoutId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalSets => $composableBuilder(
      column: $table.totalSets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ExerciseEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseEntriesTableTable> {
  $$ExerciseEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
      column: $table.exerciseId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<double> get totalVolume => $composableBuilder(
      column: $table.totalVolume, builder: (column) => column);

  GeneratedColumn<int> get totalSets =>
      $composableBuilder(column: $table.totalSets, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ExerciseEntriesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExerciseEntriesTableTable,
    ExerciseEntriesTableData,
    $$ExerciseEntriesTableTableFilterComposer,
    $$ExerciseEntriesTableTableOrderingComposer,
    $$ExerciseEntriesTableTableAnnotationComposer,
    $$ExerciseEntriesTableTableCreateCompanionBuilder,
    $$ExerciseEntriesTableTableUpdateCompanionBuilder,
    (
      ExerciseEntriesTableData,
      BaseReferences<_$AppDatabase, $ExerciseEntriesTableTable,
          ExerciseEntriesTableData>
    ),
    ExerciseEntriesTableData,
    PrefetchHooks Function()> {
  $$ExerciseEntriesTableTableTableManager(
      _$AppDatabase db, $ExerciseEntriesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseEntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseEntriesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseEntriesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> workoutId = const Value.absent(),
            Value<String> exerciseId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<double> totalVolume = const Value.absent(),
            Value<int> totalSets = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExerciseEntriesTableCompanion(
            id: id,
            workoutId: workoutId,
            exerciseId: exerciseId,
            notes: notes,
            completed: completed,
            order: order,
            totalVolume: totalVolume,
            totalSets: totalSets,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String workoutId,
            required String exerciseId,
            Value<String?> notes = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            required int order,
            Value<double> totalVolume = const Value.absent(),
            Value<int> totalSets = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ExerciseEntriesTableCompanion.insert(
            id: id,
            workoutId: workoutId,
            exerciseId: exerciseId,
            notes: notes,
            completed: completed,
            order: order,
            totalVolume: totalVolume,
            totalSets: totalSets,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExerciseEntriesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ExerciseEntriesTableTable,
        ExerciseEntriesTableData,
        $$ExerciseEntriesTableTableFilterComposer,
        $$ExerciseEntriesTableTableOrderingComposer,
        $$ExerciseEntriesTableTableAnnotationComposer,
        $$ExerciseEntriesTableTableCreateCompanionBuilder,
        $$ExerciseEntriesTableTableUpdateCompanionBuilder,
        (
          ExerciseEntriesTableData,
          BaseReferences<_$AppDatabase, $ExerciseEntriesTableTable,
              ExerciseEntriesTableData>
        ),
        ExerciseEntriesTableData,
        PrefetchHooks Function()>;
typedef $$WorkoutSetsTableTableCreateCompanionBuilder
    = WorkoutSetsTableCompanion Function({
  required String id,
  required String exerciseEntryId,
  required String type,
  Value<double?> weight,
  Value<int?> reps,
  Value<int?> duration,
  Value<double?> distance,
  Value<int?> workTime,
  Value<int?> restTime,
  Value<double?> perceivedExertion,
  Value<bool> completed,
  required int order,
  required DateTime timestamp,
  Value<String?> notes,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<double?> distanceMeters,
  Value<int?> heartRate,
  Value<double?> powerWatts,
  Value<int?> cadence,
  Value<int?> workSec,
  Value<int?> restSec,
  Value<int?> rounds,
  Value<String?> holdType,
  Value<int> rowid,
});
typedef $$WorkoutSetsTableTableUpdateCompanionBuilder
    = WorkoutSetsTableCompanion Function({
  Value<String> id,
  Value<String> exerciseEntryId,
  Value<String> type,
  Value<double?> weight,
  Value<int?> reps,
  Value<int?> duration,
  Value<double?> distance,
  Value<int?> workTime,
  Value<int?> restTime,
  Value<double?> perceivedExertion,
  Value<bool> completed,
  Value<int> order,
  Value<DateTime> timestamp,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<double?> distanceMeters,
  Value<int?> heartRate,
  Value<double?> powerWatts,
  Value<int?> cadence,
  Value<int?> workSec,
  Value<int?> restSec,
  Value<int?> rounds,
  Value<String?> holdType,
  Value<int> rowid,
});

class $$WorkoutSetsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTableTable> {
  $$WorkoutSetsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseEntryId => $composableBuilder(
      column: $table.exerciseEntryId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get distance => $composableBuilder(
      column: $table.distance, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get workTime => $composableBuilder(
      column: $table.workTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get restTime => $composableBuilder(
      column: $table.restTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get perceivedExertion => $composableBuilder(
      column: $table.perceivedExertion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get heartRate => $composableBuilder(
      column: $table.heartRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get powerWatts => $composableBuilder(
      column: $table.powerWatts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cadence => $composableBuilder(
      column: $table.cadence, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get workSec => $composableBuilder(
      column: $table.workSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get restSec => $composableBuilder(
      column: $table.restSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rounds => $composableBuilder(
      column: $table.rounds, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get holdType => $composableBuilder(
      column: $table.holdType, builder: (column) => ColumnFilters(column));
}

class $$WorkoutSetsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTableTable> {
  $$WorkoutSetsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseEntryId => $composableBuilder(
      column: $table.exerciseEntryId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get duration => $composableBuilder(
      column: $table.duration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get distance => $composableBuilder(
      column: $table.distance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get workTime => $composableBuilder(
      column: $table.workTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get restTime => $composableBuilder(
      column: $table.restTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get perceivedExertion => $composableBuilder(
      column: $table.perceivedExertion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get order => $composableBuilder(
      column: $table.order, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get heartRate => $composableBuilder(
      column: $table.heartRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get powerWatts => $composableBuilder(
      column: $table.powerWatts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cadence => $composableBuilder(
      column: $table.cadence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get workSec => $composableBuilder(
      column: $table.workSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get restSec => $composableBuilder(
      column: $table.restSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rounds => $composableBuilder(
      column: $table.rounds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get holdType => $composableBuilder(
      column: $table.holdType, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutSetsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetsTableTable> {
  $$WorkoutSetsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseEntryId => $composableBuilder(
      column: $table.exerciseEntryId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<double> get distance =>
      $composableBuilder(column: $table.distance, builder: (column) => column);

  GeneratedColumn<int> get workTime =>
      $composableBuilder(column: $table.workTime, builder: (column) => column);

  GeneratedColumn<int> get restTime =>
      $composableBuilder(column: $table.restTime, builder: (column) => column);

  GeneratedColumn<double> get perceivedExertion => $composableBuilder(
      column: $table.perceivedExertion, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
      column: $table.distanceMeters, builder: (column) => column);

  GeneratedColumn<int> get heartRate =>
      $composableBuilder(column: $table.heartRate, builder: (column) => column);

  GeneratedColumn<double> get powerWatts => $composableBuilder(
      column: $table.powerWatts, builder: (column) => column);

  GeneratedColumn<int> get cadence =>
      $composableBuilder(column: $table.cadence, builder: (column) => column);

  GeneratedColumn<int> get workSec =>
      $composableBuilder(column: $table.workSec, builder: (column) => column);

  GeneratedColumn<int> get restSec =>
      $composableBuilder(column: $table.restSec, builder: (column) => column);

  GeneratedColumn<int> get rounds =>
      $composableBuilder(column: $table.rounds, builder: (column) => column);

  GeneratedColumn<String> get holdType =>
      $composableBuilder(column: $table.holdType, builder: (column) => column);
}

class $$WorkoutSetsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutSetsTableTable,
    WorkoutSetsTableData,
    $$WorkoutSetsTableTableFilterComposer,
    $$WorkoutSetsTableTableOrderingComposer,
    $$WorkoutSetsTableTableAnnotationComposer,
    $$WorkoutSetsTableTableCreateCompanionBuilder,
    $$WorkoutSetsTableTableUpdateCompanionBuilder,
    (
      WorkoutSetsTableData,
      BaseReferences<_$AppDatabase, $WorkoutSetsTableTable,
          WorkoutSetsTableData>
    ),
    WorkoutSetsTableData,
    PrefetchHooks Function()> {
  $$WorkoutSetsTableTableTableManager(
      _$AppDatabase db, $WorkoutSetsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> exerciseEntryId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double?> weight = const Value.absent(),
            Value<int?> reps = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            Value<double?> distance = const Value.absent(),
            Value<int?> workTime = const Value.absent(),
            Value<int?> restTime = const Value.absent(),
            Value<double?> perceivedExertion = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<int> order = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<double?> distanceMeters = const Value.absent(),
            Value<int?> heartRate = const Value.absent(),
            Value<double?> powerWatts = const Value.absent(),
            Value<int?> cadence = const Value.absent(),
            Value<int?> workSec = const Value.absent(),
            Value<int?> restSec = const Value.absent(),
            Value<int?> rounds = const Value.absent(),
            Value<String?> holdType = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutSetsTableCompanion(
            id: id,
            exerciseEntryId: exerciseEntryId,
            type: type,
            weight: weight,
            reps: reps,
            duration: duration,
            distance: distance,
            workTime: workTime,
            restTime: restTime,
            perceivedExertion: perceivedExertion,
            completed: completed,
            order: order,
            timestamp: timestamp,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            distanceMeters: distanceMeters,
            heartRate: heartRate,
            powerWatts: powerWatts,
            cadence: cadence,
            workSec: workSec,
            restSec: restSec,
            rounds: rounds,
            holdType: holdType,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String exerciseEntryId,
            required String type,
            Value<double?> weight = const Value.absent(),
            Value<int?> reps = const Value.absent(),
            Value<int?> duration = const Value.absent(),
            Value<double?> distance = const Value.absent(),
            Value<int?> workTime = const Value.absent(),
            Value<int?> restTime = const Value.absent(),
            Value<double?> perceivedExertion = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            required int order,
            required DateTime timestamp,
            Value<String?> notes = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<double?> distanceMeters = const Value.absent(),
            Value<int?> heartRate = const Value.absent(),
            Value<double?> powerWatts = const Value.absent(),
            Value<int?> cadence = const Value.absent(),
            Value<int?> workSec = const Value.absent(),
            Value<int?> restSec = const Value.absent(),
            Value<int?> rounds = const Value.absent(),
            Value<String?> holdType = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutSetsTableCompanion.insert(
            id: id,
            exerciseEntryId: exerciseEntryId,
            type: type,
            weight: weight,
            reps: reps,
            duration: duration,
            distance: distance,
            workTime: workTime,
            restTime: restTime,
            perceivedExertion: perceivedExertion,
            completed: completed,
            order: order,
            timestamp: timestamp,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            distanceMeters: distanceMeters,
            heartRate: heartRate,
            powerWatts: powerWatts,
            cadence: cadence,
            workSec: workSec,
            restSec: restSec,
            rounds: rounds,
            holdType: holdType,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WorkoutSetsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutSetsTableTable,
    WorkoutSetsTableData,
    $$WorkoutSetsTableTableFilterComposer,
    $$WorkoutSetsTableTableOrderingComposer,
    $$WorkoutSetsTableTableAnnotationComposer,
    $$WorkoutSetsTableTableCreateCompanionBuilder,
    $$WorkoutSetsTableTableUpdateCompanionBuilder,
    (
      WorkoutSetsTableData,
      BaseReferences<_$AppDatabase, $WorkoutSetsTableTable,
          WorkoutSetsTableData>
    ),
    WorkoutSetsTableData,
    PrefetchHooks Function()>;
typedef $$FeedbackTableTableCreateCompanionBuilder = FeedbackTableCompanion
    Function({
  required String id,
  required String userId,
  required String content,
  required String type,
  Value<String?> screenshot,
  required String status,
  required String deviceInfo,
  required String appVersion,
  required DateTime submittedAt,
  Value<DateTime?> submittedAtCloud,
  Value<String?> adminResponse,
  Value<DateTime?> reviewedAt,
  Value<String?> remoteId,
  Value<int> retryCount,
  Value<bool> shouldRetry,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$FeedbackTableTableUpdateCompanionBuilder = FeedbackTableCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> content,
  Value<String> type,
  Value<String?> screenshot,
  Value<String> status,
  Value<String> deviceInfo,
  Value<String> appVersion,
  Value<DateTime> submittedAt,
  Value<DateTime?> submittedAtCloud,
  Value<String?> adminResponse,
  Value<DateTime?> reviewedAt,
  Value<String?> remoteId,
  Value<int> retryCount,
  Value<bool> shouldRetry,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$FeedbackTableTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbackTableTable> {
  $$FeedbackTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get screenshot => $composableBuilder(
      column: $table.screenshot, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceInfo => $composableBuilder(
      column: $table.deviceInfo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedAtCloud => $composableBuilder(
      column: $table.submittedAtCloud,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get adminResponse => $composableBuilder(
      column: $table.adminResponse, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get shouldRetry => $composableBuilder(
      column: $table.shouldRetry, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$FeedbackTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbackTableTable> {
  $$FeedbackTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get screenshot => $composableBuilder(
      column: $table.screenshot, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceInfo => $composableBuilder(
      column: $table.deviceInfo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedAtCloud => $composableBuilder(
      column: $table.submittedAtCloud,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get adminResponse => $composableBuilder(
      column: $table.adminResponse,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get shouldRetry => $composableBuilder(
      column: $table.shouldRetry, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$FeedbackTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbackTableTable> {
  $$FeedbackTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get screenshot => $composableBuilder(
      column: $table.screenshot, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get deviceInfo => $composableBuilder(
      column: $table.deviceInfo, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
      column: $table.appVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
      column: $table.submittedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAtCloud => $composableBuilder(
      column: $table.submittedAtCloud, builder: (column) => column);

  GeneratedColumn<String> get adminResponse => $composableBuilder(
      column: $table.adminResponse, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<bool> get shouldRetry => $composableBuilder(
      column: $table.shouldRetry, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FeedbackTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FeedbackTableTable,
    FeedbackTableData,
    $$FeedbackTableTableFilterComposer,
    $$FeedbackTableTableOrderingComposer,
    $$FeedbackTableTableAnnotationComposer,
    $$FeedbackTableTableCreateCompanionBuilder,
    $$FeedbackTableTableUpdateCompanionBuilder,
    (
      FeedbackTableData,
      BaseReferences<_$AppDatabase, $FeedbackTableTable, FeedbackTableData>
    ),
    FeedbackTableData,
    PrefetchHooks Function()> {
  $$FeedbackTableTableTableManager(_$AppDatabase db, $FeedbackTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbackTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbackTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbackTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> screenshot = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> deviceInfo = const Value.absent(),
            Value<String> appVersion = const Value.absent(),
            Value<DateTime> submittedAt = const Value.absent(),
            Value<DateTime?> submittedAtCloud = const Value.absent(),
            Value<String?> adminResponse = const Value.absent(),
            Value<DateTime?> reviewedAt = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<bool> shouldRetry = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FeedbackTableCompanion(
            id: id,
            userId: userId,
            content: content,
            type: type,
            screenshot: screenshot,
            status: status,
            deviceInfo: deviceInfo,
            appVersion: appVersion,
            submittedAt: submittedAt,
            submittedAtCloud: submittedAtCloud,
            adminResponse: adminResponse,
            reviewedAt: reviewedAt,
            remoteId: remoteId,
            retryCount: retryCount,
            shouldRetry: shouldRetry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String content,
            required String type,
            Value<String?> screenshot = const Value.absent(),
            required String status,
            required String deviceInfo,
            required String appVersion,
            required DateTime submittedAt,
            Value<DateTime?> submittedAtCloud = const Value.absent(),
            Value<String?> adminResponse = const Value.absent(),
            Value<DateTime?> reviewedAt = const Value.absent(),
            Value<String?> remoteId = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<bool> shouldRetry = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FeedbackTableCompanion.insert(
            id: id,
            userId: userId,
            content: content,
            type: type,
            screenshot: screenshot,
            status: status,
            deviceInfo: deviceInfo,
            appVersion: appVersion,
            submittedAt: submittedAt,
            submittedAtCloud: submittedAtCloud,
            adminResponse: adminResponse,
            reviewedAt: reviewedAt,
            remoteId: remoteId,
            retryCount: retryCount,
            shouldRetry: shouldRetry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FeedbackTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FeedbackTableTable,
    FeedbackTableData,
    $$FeedbackTableTableFilterComposer,
    $$FeedbackTableTableOrderingComposer,
    $$FeedbackTableTableAnnotationComposer,
    $$FeedbackTableTableCreateCompanionBuilder,
    $$FeedbackTableTableUpdateCompanionBuilder,
    (
      FeedbackTableData,
      BaseReferences<_$AppDatabase, $FeedbackTableTable, FeedbackTableData>
    ),
    FeedbackTableData,
    PrefetchHooks Function()>;
typedef $$WorkoutDraftsTableTableCreateCompanionBuilder
    = WorkoutDraftsTableCompanion Function({
  required String workoutId,
  required String draftJson,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$WorkoutDraftsTableTableUpdateCompanionBuilder
    = WorkoutDraftsTableCompanion Function({
  Value<String> workoutId,
  Value<String> draftJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$WorkoutDraftsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutDraftsTableTable> {
  $$WorkoutDraftsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get workoutId => $composableBuilder(
      column: $table.workoutId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get draftJson => $composableBuilder(
      column: $table.draftJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$WorkoutDraftsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutDraftsTableTable> {
  $$WorkoutDraftsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get workoutId => $composableBuilder(
      column: $table.workoutId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get draftJson => $composableBuilder(
      column: $table.draftJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$WorkoutDraftsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutDraftsTableTable> {
  $$WorkoutDraftsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get draftJson =>
      $composableBuilder(column: $table.draftJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkoutDraftsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutDraftsTableTable,
    WorkoutDraftsTableData,
    $$WorkoutDraftsTableTableFilterComposer,
    $$WorkoutDraftsTableTableOrderingComposer,
    $$WorkoutDraftsTableTableAnnotationComposer,
    $$WorkoutDraftsTableTableCreateCompanionBuilder,
    $$WorkoutDraftsTableTableUpdateCompanionBuilder,
    (
      WorkoutDraftsTableData,
      BaseReferences<_$AppDatabase, $WorkoutDraftsTableTable,
          WorkoutDraftsTableData>
    ),
    WorkoutDraftsTableData,
    PrefetchHooks Function()> {
  $$WorkoutDraftsTableTableTableManager(
      _$AppDatabase db, $WorkoutDraftsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutDraftsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutDraftsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutDraftsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> workoutId = const Value.absent(),
            Value<String> draftJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutDraftsTableCompanion(
            workoutId: workoutId,
            draftJson: draftJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String workoutId,
            required String draftJson,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutDraftsTableCompanion.insert(
            workoutId: workoutId,
            draftJson: draftJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WorkoutDraftsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutDraftsTableTable,
    WorkoutDraftsTableData,
    $$WorkoutDraftsTableTableFilterComposer,
    $$WorkoutDraftsTableTableOrderingComposer,
    $$WorkoutDraftsTableTableAnnotationComposer,
    $$WorkoutDraftsTableTableCreateCompanionBuilder,
    $$WorkoutDraftsTableTableUpdateCompanionBuilder,
    (
      WorkoutDraftsTableData,
      BaseReferences<_$AppDatabase, $WorkoutDraftsTableTable,
          WorkoutDraftsTableData>
    ),
    WorkoutDraftsTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableTableManager get usersTable =>
      $$UsersTableTableTableManager(_db, _db.usersTable);
  $$UserPreferencesTableTableTableManager get userPreferencesTable =>
      $$UserPreferencesTableTableTableManager(_db, _db.userPreferencesTable);
  $$ExercisesTableTableTableManager get exercisesTable =>
      $$ExercisesTableTableTableManager(_db, _db.exercisesTable);
  $$WorkoutsTableTableTableManager get workoutsTable =>
      $$WorkoutsTableTableTableManager(_db, _db.workoutsTable);
  $$ExerciseEntriesTableTableTableManager get exerciseEntriesTable =>
      $$ExerciseEntriesTableTableTableManager(_db, _db.exerciseEntriesTable);
  $$WorkoutSetsTableTableTableManager get workoutSetsTable =>
      $$WorkoutSetsTableTableTableManager(_db, _db.workoutSetsTable);
  $$FeedbackTableTableTableManager get feedbackTable =>
      $$FeedbackTableTableTableManager(_db, _db.feedbackTable);
  $$WorkoutDraftsTableTableTableManager get workoutDraftsTable =>
      $$WorkoutDraftsTableTableTableManager(_db, _db.workoutDraftsTable);
}
