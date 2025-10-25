// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'integration_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

IntegrationCategory _$IntegrationCategoryFromJson(Map<String, dynamic> json) {
  return _IntegrationCategory.fromJson(json);
}

/// @nodoc
mixin _$IntegrationCategory {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;

  /// Serializes this IntegrationCategory to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IntegrationCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IntegrationCategoryCopyWith<IntegrationCategory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationCategoryCopyWith<$Res> {
  factory $IntegrationCategoryCopyWith(
          IntegrationCategory value, $Res Function(IntegrationCategory) then) =
      _$IntegrationCategoryCopyWithImpl<$Res, IntegrationCategory>;
  @useResult
  $Res call({String id, String name, String description, String icon});
}

/// @nodoc
class _$IntegrationCategoryCopyWithImpl<$Res, $Val extends IntegrationCategory>
    implements $IntegrationCategoryCopyWith<$Res> {
  _$IntegrationCategoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntegrationCategoryImplCopyWith<$Res>
    implements $IntegrationCategoryCopyWith<$Res> {
  factory _$$IntegrationCategoryImplCopyWith(_$IntegrationCategoryImpl value,
          $Res Function(_$IntegrationCategoryImpl) then) =
      __$$IntegrationCategoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String name, String description, String icon});
}

/// @nodoc
class __$$IntegrationCategoryImplCopyWithImpl<$Res>
    extends _$IntegrationCategoryCopyWithImpl<$Res, _$IntegrationCategoryImpl>
    implements _$$IntegrationCategoryImplCopyWith<$Res> {
  __$$IntegrationCategoryImplCopyWithImpl(_$IntegrationCategoryImpl _value,
      $Res Function(_$IntegrationCategoryImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
  }) {
    return _then(_$IntegrationCategoryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntegrationCategoryImpl implements _IntegrationCategory {
  const _$IntegrationCategoryImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.icon});

  factory _$IntegrationCategoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntegrationCategoryImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String icon;

  @override
  String toString() {
    return 'IntegrationCategory(id: $id, name: $name, description: $description, icon: $icon)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntegrationCategoryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, description, icon);

  /// Create a copy of IntegrationCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IntegrationCategoryImplCopyWith<_$IntegrationCategoryImpl> get copyWith =>
      __$$IntegrationCategoryImplCopyWithImpl<_$IntegrationCategoryImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntegrationCategoryImplToJson(
      this,
    );
  }
}

abstract class _IntegrationCategory implements IntegrationCategory {
  const factory _IntegrationCategory(
      {required final String id,
      required final String name,
      required final String description,
      required final String icon}) = _$IntegrationCategoryImpl;

  factory _IntegrationCategory.fromJson(Map<String, dynamic> json) =
      _$IntegrationCategoryImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String get icon;

  /// Create a copy of IntegrationCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IntegrationCategoryImplCopyWith<_$IntegrationCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$IntegrationStatus {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() notConnected,
    required TResult Function() connecting,
    required TResult Function(bool syncEnabled, bool twoWaySync,
            DateTime? lastSync, String? errorMessage)
        connected,
    required TResult Function(String errorMessage, DateTime? lastAttempt) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? notConnected,
    TResult? Function()? connecting,
    TResult? Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult? Function(String errorMessage, DateTime? lastAttempt)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? notConnected,
    TResult Function()? connecting,
    TResult Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult Function(String errorMessage, DateTime? lastAttempt)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_NotConnected value) notConnected,
    required TResult Function(_Connecting value) connecting,
    required TResult Function(_Connected value) connected,
    required TResult Function(_Error value) error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_NotConnected value)? notConnected,
    TResult? Function(_Connecting value)? connecting,
    TResult? Function(_Connected value)? connected,
    TResult? Function(_Error value)? error,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_NotConnected value)? notConnected,
    TResult Function(_Connecting value)? connecting,
    TResult Function(_Connected value)? connected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationStatusCopyWith<$Res> {
  factory $IntegrationStatusCopyWith(
          IntegrationStatus value, $Res Function(IntegrationStatus) then) =
      _$IntegrationStatusCopyWithImpl<$Res, IntegrationStatus>;
}

/// @nodoc
class _$IntegrationStatusCopyWithImpl<$Res, $Val extends IntegrationStatus>
    implements $IntegrationStatusCopyWith<$Res> {
  _$IntegrationStatusCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$NotConnectedImplCopyWith<$Res> {
  factory _$$NotConnectedImplCopyWith(
          _$NotConnectedImpl value, $Res Function(_$NotConnectedImpl) then) =
      __$$NotConnectedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$NotConnectedImplCopyWithImpl<$Res>
    extends _$IntegrationStatusCopyWithImpl<$Res, _$NotConnectedImpl>
    implements _$$NotConnectedImplCopyWith<$Res> {
  __$$NotConnectedImplCopyWithImpl(
      _$NotConnectedImpl _value, $Res Function(_$NotConnectedImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$NotConnectedImpl implements _NotConnected {
  const _$NotConnectedImpl();

  @override
  String toString() {
    return 'IntegrationStatus.notConnected()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$NotConnectedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() notConnected,
    required TResult Function() connecting,
    required TResult Function(bool syncEnabled, bool twoWaySync,
            DateTime? lastSync, String? errorMessage)
        connected,
    required TResult Function(String errorMessage, DateTime? lastAttempt) error,
  }) {
    return notConnected();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? notConnected,
    TResult? Function()? connecting,
    TResult? Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult? Function(String errorMessage, DateTime? lastAttempt)? error,
  }) {
    return notConnected?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? notConnected,
    TResult Function()? connecting,
    TResult Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult Function(String errorMessage, DateTime? lastAttempt)? error,
    required TResult orElse(),
  }) {
    if (notConnected != null) {
      return notConnected();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_NotConnected value) notConnected,
    required TResult Function(_Connecting value) connecting,
    required TResult Function(_Connected value) connected,
    required TResult Function(_Error value) error,
  }) {
    return notConnected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_NotConnected value)? notConnected,
    TResult? Function(_Connecting value)? connecting,
    TResult? Function(_Connected value)? connected,
    TResult? Function(_Error value)? error,
  }) {
    return notConnected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_NotConnected value)? notConnected,
    TResult Function(_Connecting value)? connecting,
    TResult Function(_Connected value)? connected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (notConnected != null) {
      return notConnected(this);
    }
    return orElse();
  }
}

abstract class _NotConnected implements IntegrationStatus {
  const factory _NotConnected() = _$NotConnectedImpl;
}

/// @nodoc
abstract class _$$ConnectingImplCopyWith<$Res> {
  factory _$$ConnectingImplCopyWith(
          _$ConnectingImpl value, $Res Function(_$ConnectingImpl) then) =
      __$$ConnectingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ConnectingImplCopyWithImpl<$Res>
    extends _$IntegrationStatusCopyWithImpl<$Res, _$ConnectingImpl>
    implements _$$ConnectingImplCopyWith<$Res> {
  __$$ConnectingImplCopyWithImpl(
      _$ConnectingImpl _value, $Res Function(_$ConnectingImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ConnectingImpl implements _Connecting {
  const _$ConnectingImpl();

  @override
  String toString() {
    return 'IntegrationStatus.connecting()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ConnectingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() notConnected,
    required TResult Function() connecting,
    required TResult Function(bool syncEnabled, bool twoWaySync,
            DateTime? lastSync, String? errorMessage)
        connected,
    required TResult Function(String errorMessage, DateTime? lastAttempt) error,
  }) {
    return connecting();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? notConnected,
    TResult? Function()? connecting,
    TResult? Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult? Function(String errorMessage, DateTime? lastAttempt)? error,
  }) {
    return connecting?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? notConnected,
    TResult Function()? connecting,
    TResult Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult Function(String errorMessage, DateTime? lastAttempt)? error,
    required TResult orElse(),
  }) {
    if (connecting != null) {
      return connecting();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_NotConnected value) notConnected,
    required TResult Function(_Connecting value) connecting,
    required TResult Function(_Connected value) connected,
    required TResult Function(_Error value) error,
  }) {
    return connecting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_NotConnected value)? notConnected,
    TResult? Function(_Connecting value)? connecting,
    TResult? Function(_Connected value)? connected,
    TResult? Function(_Error value)? error,
  }) {
    return connecting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_NotConnected value)? notConnected,
    TResult Function(_Connecting value)? connecting,
    TResult Function(_Connected value)? connected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (connecting != null) {
      return connecting(this);
    }
    return orElse();
  }
}

abstract class _Connecting implements IntegrationStatus {
  const factory _Connecting() = _$ConnectingImpl;
}

/// @nodoc
abstract class _$$ConnectedImplCopyWith<$Res> {
  factory _$$ConnectedImplCopyWith(
          _$ConnectedImpl value, $Res Function(_$ConnectedImpl) then) =
      __$$ConnectedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {bool syncEnabled,
      bool twoWaySync,
      DateTime? lastSync,
      String? errorMessage});
}

/// @nodoc
class __$$ConnectedImplCopyWithImpl<$Res>
    extends _$IntegrationStatusCopyWithImpl<$Res, _$ConnectedImpl>
    implements _$$ConnectedImplCopyWith<$Res> {
  __$$ConnectedImplCopyWithImpl(
      _$ConnectedImpl _value, $Res Function(_$ConnectedImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? syncEnabled = null,
    Object? twoWaySync = null,
    Object? lastSync = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(_$ConnectedImpl(
      syncEnabled: null == syncEnabled
          ? _value.syncEnabled
          : syncEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      twoWaySync: null == twoWaySync
          ? _value.twoWaySync
          : twoWaySync // ignore: cast_nullable_to_non_nullable
              as bool,
      lastSync: freezed == lastSync
          ? _value.lastSync
          : lastSync // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ConnectedImpl implements _Connected {
  const _$ConnectedImpl(
      {this.syncEnabled = true,
      this.twoWaySync = false,
      this.lastSync,
      this.errorMessage});

  @override
  @JsonKey()
  final bool syncEnabled;
  @override
  @JsonKey()
  final bool twoWaySync;
  @override
  final DateTime? lastSync;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'IntegrationStatus.connected(syncEnabled: $syncEnabled, twoWaySync: $twoWaySync, lastSync: $lastSync, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConnectedImpl &&
            (identical(other.syncEnabled, syncEnabled) ||
                other.syncEnabled == syncEnabled) &&
            (identical(other.twoWaySync, twoWaySync) ||
                other.twoWaySync == twoWaySync) &&
            (identical(other.lastSync, lastSync) ||
                other.lastSync == lastSync) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, syncEnabled, twoWaySync, lastSync, errorMessage);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConnectedImplCopyWith<_$ConnectedImpl> get copyWith =>
      __$$ConnectedImplCopyWithImpl<_$ConnectedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() notConnected,
    required TResult Function() connecting,
    required TResult Function(bool syncEnabled, bool twoWaySync,
            DateTime? lastSync, String? errorMessage)
        connected,
    required TResult Function(String errorMessage, DateTime? lastAttempt) error,
  }) {
    return connected(syncEnabled, twoWaySync, lastSync, errorMessage);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? notConnected,
    TResult? Function()? connecting,
    TResult? Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult? Function(String errorMessage, DateTime? lastAttempt)? error,
  }) {
    return connected?.call(syncEnabled, twoWaySync, lastSync, errorMessage);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? notConnected,
    TResult Function()? connecting,
    TResult Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult Function(String errorMessage, DateTime? lastAttempt)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected(syncEnabled, twoWaySync, lastSync, errorMessage);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_NotConnected value) notConnected,
    required TResult Function(_Connecting value) connecting,
    required TResult Function(_Connected value) connected,
    required TResult Function(_Error value) error,
  }) {
    return connected(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_NotConnected value)? notConnected,
    TResult? Function(_Connecting value)? connecting,
    TResult? Function(_Connected value)? connected,
    TResult? Function(_Error value)? error,
  }) {
    return connected?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_NotConnected value)? notConnected,
    TResult Function(_Connecting value)? connecting,
    TResult Function(_Connected value)? connected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (connected != null) {
      return connected(this);
    }
    return orElse();
  }
}

abstract class _Connected implements IntegrationStatus {
  const factory _Connected(
      {final bool syncEnabled,
      final bool twoWaySync,
      final DateTime? lastSync,
      final String? errorMessage}) = _$ConnectedImpl;

  bool get syncEnabled;
  bool get twoWaySync;
  DateTime? get lastSync;
  String? get errorMessage;

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConnectedImplCopyWith<_$ConnectedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String errorMessage, DateTime? lastAttempt});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$IntegrationStatusCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? errorMessage = null,
    Object? lastAttempt = freezed,
  }) {
    return _then(_$ErrorImpl(
      errorMessage: null == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String,
      lastAttempt: freezed == lastAttempt
          ? _value.lastAttempt
          : lastAttempt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl({required this.errorMessage, this.lastAttempt});

  @override
  final String errorMessage;
  @override
  final DateTime? lastAttempt;

  @override
  String toString() {
    return 'IntegrationStatus.error(errorMessage: $errorMessage, lastAttempt: $lastAttempt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.lastAttempt, lastAttempt) ||
                other.lastAttempt == lastAttempt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, errorMessage, lastAttempt);

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() notConnected,
    required TResult Function() connecting,
    required TResult Function(bool syncEnabled, bool twoWaySync,
            DateTime? lastSync, String? errorMessage)
        connected,
    required TResult Function(String errorMessage, DateTime? lastAttempt) error,
  }) {
    return error(errorMessage, lastAttempt);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? notConnected,
    TResult? Function()? connecting,
    TResult? Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult? Function(String errorMessage, DateTime? lastAttempt)? error,
  }) {
    return error?.call(errorMessage, lastAttempt);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? notConnected,
    TResult Function()? connecting,
    TResult Function(bool syncEnabled, bool twoWaySync, DateTime? lastSync,
            String? errorMessage)?
        connected,
    TResult Function(String errorMessage, DateTime? lastAttempt)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(errorMessage, lastAttempt);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_NotConnected value) notConnected,
    required TResult Function(_Connecting value) connecting,
    required TResult Function(_Connected value) connected,
    required TResult Function(_Error value) error,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_NotConnected value)? notConnected,
    TResult? Function(_Connecting value)? connecting,
    TResult? Function(_Connected value)? connected,
    TResult? Function(_Error value)? error,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_NotConnected value)? notConnected,
    TResult Function(_Connecting value)? connecting,
    TResult Function(_Connected value)? connected,
    TResult Function(_Error value)? error,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements IntegrationStatus {
  const factory _Error(
      {required final String errorMessage,
      final DateTime? lastAttempt}) = _$ErrorImpl;

  String get errorMessage;
  DateTime? get lastAttempt;

  /// Create a copy of IntegrationStatus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

IntegrationPermission _$IntegrationPermissionFromJson(
    Map<String, dynamic> json) {
  return _IntegrationPermission.fromJson(json);
}

/// @nodoc
mixin _$IntegrationPermission {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get required => throw _privateConstructorUsedError;
  bool get granted => throw _privateConstructorUsedError;
  String? get details => throw _privateConstructorUsedError;

  /// Serializes this IntegrationPermission to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IntegrationPermission
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IntegrationPermissionCopyWith<IntegrationPermission> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationPermissionCopyWith<$Res> {
  factory $IntegrationPermissionCopyWith(IntegrationPermission value,
          $Res Function(IntegrationPermission) then) =
      _$IntegrationPermissionCopyWithImpl<$Res, IntegrationPermission>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      bool required,
      bool granted,
      String? details});
}

/// @nodoc
class _$IntegrationPermissionCopyWithImpl<$Res,
        $Val extends IntegrationPermission>
    implements $IntegrationPermissionCopyWith<$Res> {
  _$IntegrationPermissionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationPermission
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? required = null,
    Object? granted = null,
    Object? details = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as bool,
      granted: null == granted
          ? _value.granted
          : granted // ignore: cast_nullable_to_non_nullable
              as bool,
      details: freezed == details
          ? _value.details
          : details // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntegrationPermissionImplCopyWith<$Res>
    implements $IntegrationPermissionCopyWith<$Res> {
  factory _$$IntegrationPermissionImplCopyWith(
          _$IntegrationPermissionImpl value,
          $Res Function(_$IntegrationPermissionImpl) then) =
      __$$IntegrationPermissionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      bool required,
      bool granted,
      String? details});
}

/// @nodoc
class __$$IntegrationPermissionImplCopyWithImpl<$Res>
    extends _$IntegrationPermissionCopyWithImpl<$Res,
        _$IntegrationPermissionImpl>
    implements _$$IntegrationPermissionImplCopyWith<$Res> {
  __$$IntegrationPermissionImplCopyWithImpl(_$IntegrationPermissionImpl _value,
      $Res Function(_$IntegrationPermissionImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationPermission
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? required = null,
    Object? granted = null,
    Object? details = freezed,
  }) {
    return _then(_$IntegrationPermissionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as bool,
      granted: null == granted
          ? _value.granted
          : granted // ignore: cast_nullable_to_non_nullable
              as bool,
      details: freezed == details
          ? _value.details
          : details // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntegrationPermissionImpl implements _IntegrationPermission {
  const _$IntegrationPermissionImpl(
      {required this.id,
      required this.name,
      required this.description,
      this.required = false,
      this.granted = false,
      this.details});

  factory _$IntegrationPermissionImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntegrationPermissionImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  @JsonKey()
  final bool required;
  @override
  @JsonKey()
  final bool granted;
  @override
  final String? details;

  @override
  String toString() {
    return 'IntegrationPermission(id: $id, name: $name, description: $description, required: $required, granted: $granted, details: $details)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntegrationPermissionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.required, required) ||
                other.required == required) &&
            (identical(other.granted, granted) || other.granted == granted) &&
            (identical(other.details, details) || other.details == details));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, description, required, granted, details);

  /// Create a copy of IntegrationPermission
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IntegrationPermissionImplCopyWith<_$IntegrationPermissionImpl>
      get copyWith => __$$IntegrationPermissionImplCopyWithImpl<
          _$IntegrationPermissionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntegrationPermissionImplToJson(
      this,
    );
  }
}

abstract class _IntegrationPermission implements IntegrationPermission {
  const factory _IntegrationPermission(
      {required final String id,
      required final String name,
      required final String description,
      final bool required,
      final bool granted,
      final String? details}) = _$IntegrationPermissionImpl;

  factory _IntegrationPermission.fromJson(Map<String, dynamic> json) =
      _$IntegrationPermissionImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  bool get required;
  @override
  bool get granted;
  @override
  String? get details;

  /// Create a copy of IntegrationPermission
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IntegrationPermissionImplCopyWith<_$IntegrationPermissionImpl>
      get copyWith => throw _privateConstructorUsedError;
}

AppIntegration _$AppIntegrationFromJson(Map<String, dynamic> json) {
  return _AppIntegration.fromJson(json);
}

/// @nodoc
mixin _$AppIntegration {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get icon => throw _privateConstructorUsedError;
  IntegrationCategory get category => throw _privateConstructorUsedError;
  bool get available => throw _privateConstructorUsedError;
  bool get premium => throw _privateConstructorUsedError;
  IntegrationStatus get status => throw _privateConstructorUsedError;
  List<IntegrationPermission> get permissions =>
      throw _privateConstructorUsedError;
  String get websiteUrl => throw _privateConstructorUsedError;
  String get supportUrl => throw _privateConstructorUsedError;
  String get privacyPolicyUrl => throw _privateConstructorUsedError;
  bool get isComingSoon => throw _privateConstructorUsedError;
  String get comingSoonText => throw _privateConstructorUsedError;
  List<String> get features => throw _privateConstructorUsedError;
  Map<String, dynamic>? get configuration => throw _privateConstructorUsedError;

  /// Serializes this AppIntegration to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppIntegrationCopyWith<AppIntegration> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppIntegrationCopyWith<$Res> {
  factory $AppIntegrationCopyWith(
          AppIntegration value, $Res Function(AppIntegration) then) =
      _$AppIntegrationCopyWithImpl<$Res, AppIntegration>;
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      IntegrationCategory category,
      bool available,
      bool premium,
      IntegrationStatus status,
      List<IntegrationPermission> permissions,
      String websiteUrl,
      String supportUrl,
      String privacyPolicyUrl,
      bool isComingSoon,
      String comingSoonText,
      List<String> features,
      Map<String, dynamic>? configuration});

  $IntegrationCategoryCopyWith<$Res> get category;
  $IntegrationStatusCopyWith<$Res> get status;
}

/// @nodoc
class _$AppIntegrationCopyWithImpl<$Res, $Val extends AppIntegration>
    implements $AppIntegrationCopyWith<$Res> {
  _$AppIntegrationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? category = null,
    Object? available = null,
    Object? premium = null,
    Object? status = null,
    Object? permissions = null,
    Object? websiteUrl = null,
    Object? supportUrl = null,
    Object? privacyPolicyUrl = null,
    Object? isComingSoon = null,
    Object? comingSoonText = null,
    Object? features = null,
    Object? configuration = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as IntegrationCategory,
      available: null == available
          ? _value.available
          : available // ignore: cast_nullable_to_non_nullable
              as bool,
      premium: null == premium
          ? _value.premium
          : premium // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as IntegrationStatus,
      permissions: null == permissions
          ? _value.permissions
          : permissions // ignore: cast_nullable_to_non_nullable
              as List<IntegrationPermission>,
      websiteUrl: null == websiteUrl
          ? _value.websiteUrl
          : websiteUrl // ignore: cast_nullable_to_non_nullable
              as String,
      supportUrl: null == supportUrl
          ? _value.supportUrl
          : supportUrl // ignore: cast_nullable_to_non_nullable
              as String,
      privacyPolicyUrl: null == privacyPolicyUrl
          ? _value.privacyPolicyUrl
          : privacyPolicyUrl // ignore: cast_nullable_to_non_nullable
              as String,
      isComingSoon: null == isComingSoon
          ? _value.isComingSoon
          : isComingSoon // ignore: cast_nullable_to_non_nullable
              as bool,
      comingSoonText: null == comingSoonText
          ? _value.comingSoonText
          : comingSoonText // ignore: cast_nullable_to_non_nullable
              as String,
      features: null == features
          ? _value.features
          : features // ignore: cast_nullable_to_non_nullable
              as List<String>,
      configuration: freezed == configuration
          ? _value.configuration
          : configuration // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IntegrationCategoryCopyWith<$Res> get category {
    return $IntegrationCategoryCopyWith<$Res>(_value.category, (value) {
      return _then(_value.copyWith(category: value) as $Val);
    });
  }

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $IntegrationStatusCopyWith<$Res> get status {
    return $IntegrationStatusCopyWith<$Res>(_value.status, (value) {
      return _then(_value.copyWith(status: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AppIntegrationImplCopyWith<$Res>
    implements $AppIntegrationCopyWith<$Res> {
  factory _$$AppIntegrationImplCopyWith(_$AppIntegrationImpl value,
          $Res Function(_$AppIntegrationImpl) then) =
      __$$AppIntegrationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String description,
      String icon,
      IntegrationCategory category,
      bool available,
      bool premium,
      IntegrationStatus status,
      List<IntegrationPermission> permissions,
      String websiteUrl,
      String supportUrl,
      String privacyPolicyUrl,
      bool isComingSoon,
      String comingSoonText,
      List<String> features,
      Map<String, dynamic>? configuration});

  @override
  $IntegrationCategoryCopyWith<$Res> get category;
  @override
  $IntegrationStatusCopyWith<$Res> get status;
}

/// @nodoc
class __$$AppIntegrationImplCopyWithImpl<$Res>
    extends _$AppIntegrationCopyWithImpl<$Res, _$AppIntegrationImpl>
    implements _$$AppIntegrationImplCopyWith<$Res> {
  __$$AppIntegrationImplCopyWithImpl(
      _$AppIntegrationImpl _value, $Res Function(_$AppIntegrationImpl) _then)
      : super(_value, _then);

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? icon = null,
    Object? category = null,
    Object? available = null,
    Object? premium = null,
    Object? status = null,
    Object? permissions = null,
    Object? websiteUrl = null,
    Object? supportUrl = null,
    Object? privacyPolicyUrl = null,
    Object? isComingSoon = null,
    Object? comingSoonText = null,
    Object? features = null,
    Object? configuration = freezed,
  }) {
    return _then(_$AppIntegrationImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as IntegrationCategory,
      available: null == available
          ? _value.available
          : available // ignore: cast_nullable_to_non_nullable
              as bool,
      premium: null == premium
          ? _value.premium
          : premium // ignore: cast_nullable_to_non_nullable
              as bool,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as IntegrationStatus,
      permissions: null == permissions
          ? _value._permissions
          : permissions // ignore: cast_nullable_to_non_nullable
              as List<IntegrationPermission>,
      websiteUrl: null == websiteUrl
          ? _value.websiteUrl
          : websiteUrl // ignore: cast_nullable_to_non_nullable
              as String,
      supportUrl: null == supportUrl
          ? _value.supportUrl
          : supportUrl // ignore: cast_nullable_to_non_nullable
              as String,
      privacyPolicyUrl: null == privacyPolicyUrl
          ? _value.privacyPolicyUrl
          : privacyPolicyUrl // ignore: cast_nullable_to_non_nullable
              as String,
      isComingSoon: null == isComingSoon
          ? _value.isComingSoon
          : isComingSoon // ignore: cast_nullable_to_non_nullable
              as bool,
      comingSoonText: null == comingSoonText
          ? _value.comingSoonText
          : comingSoonText // ignore: cast_nullable_to_non_nullable
              as String,
      features: null == features
          ? _value._features
          : features // ignore: cast_nullable_to_non_nullable
              as List<String>,
      configuration: freezed == configuration
          ? _value._configuration
          : configuration // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AppIntegrationImpl implements _AppIntegration {
  const _$AppIntegrationImpl(
      {required this.id,
      required this.name,
      required this.description,
      required this.icon,
      required this.category,
      this.available = false,
      this.premium = false,
      this.status = const IntegrationStatus.notConnected(),
      final List<IntegrationPermission> permissions = const [],
      this.websiteUrl = '',
      this.supportUrl = '',
      this.privacyPolicyUrl = '',
      this.isComingSoon = false,
      this.comingSoonText = '',
      final List<String> features = const [],
      final Map<String, dynamic>? configuration})
      : _permissions = permissions,
        _features = features,
        _configuration = configuration;

  factory _$AppIntegrationImpl.fromJson(Map<String, dynamic> json) =>
      _$$AppIntegrationImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String icon;
  @override
  final IntegrationCategory category;
  @override
  @JsonKey()
  final bool available;
  @override
  @JsonKey()
  final bool premium;
  @override
  @JsonKey()
  final IntegrationStatus status;
  final List<IntegrationPermission> _permissions;
  @override
  @JsonKey()
  List<IntegrationPermission> get permissions {
    if (_permissions is EqualUnmodifiableListView) return _permissions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_permissions);
  }

  @override
  @JsonKey()
  final String websiteUrl;
  @override
  @JsonKey()
  final String supportUrl;
  @override
  @JsonKey()
  final String privacyPolicyUrl;
  @override
  @JsonKey()
  final bool isComingSoon;
  @override
  @JsonKey()
  final String comingSoonText;
  final List<String> _features;
  @override
  @JsonKey()
  List<String> get features {
    if (_features is EqualUnmodifiableListView) return _features;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_features);
  }

  final Map<String, dynamic>? _configuration;
  @override
  Map<String, dynamic>? get configuration {
    final value = _configuration;
    if (value == null) return null;
    if (_configuration is EqualUnmodifiableMapView) return _configuration;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'AppIntegration(id: $id, name: $name, description: $description, icon: $icon, category: $category, available: $available, premium: $premium, status: $status, permissions: $permissions, websiteUrl: $websiteUrl, supportUrl: $supportUrl, privacyPolicyUrl: $privacyPolicyUrl, isComingSoon: $isComingSoon, comingSoonText: $comingSoonText, features: $features, configuration: $configuration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppIntegrationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.available, available) ||
                other.available == available) &&
            (identical(other.premium, premium) || other.premium == premium) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other._permissions, _permissions) &&
            (identical(other.websiteUrl, websiteUrl) ||
                other.websiteUrl == websiteUrl) &&
            (identical(other.supportUrl, supportUrl) ||
                other.supportUrl == supportUrl) &&
            (identical(other.privacyPolicyUrl, privacyPolicyUrl) ||
                other.privacyPolicyUrl == privacyPolicyUrl) &&
            (identical(other.isComingSoon, isComingSoon) ||
                other.isComingSoon == isComingSoon) &&
            (identical(other.comingSoonText, comingSoonText) ||
                other.comingSoonText == comingSoonText) &&
            const DeepCollectionEquality().equals(other._features, _features) &&
            const DeepCollectionEquality()
                .equals(other._configuration, _configuration));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      icon,
      category,
      available,
      premium,
      status,
      const DeepCollectionEquality().hash(_permissions),
      websiteUrl,
      supportUrl,
      privacyPolicyUrl,
      isComingSoon,
      comingSoonText,
      const DeepCollectionEquality().hash(_features),
      const DeepCollectionEquality().hash(_configuration));

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AppIntegrationImplCopyWith<_$AppIntegrationImpl> get copyWith =>
      __$$AppIntegrationImplCopyWithImpl<_$AppIntegrationImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AppIntegrationImplToJson(
      this,
    );
  }
}

abstract class _AppIntegration implements AppIntegration {
  const factory _AppIntegration(
      {required final String id,
      required final String name,
      required final String description,
      required final String icon,
      required final IntegrationCategory category,
      final bool available,
      final bool premium,
      final IntegrationStatus status,
      final List<IntegrationPermission> permissions,
      final String websiteUrl,
      final String supportUrl,
      final String privacyPolicyUrl,
      final bool isComingSoon,
      final String comingSoonText,
      final List<String> features,
      final Map<String, dynamic>? configuration}) = _$AppIntegrationImpl;

  factory _AppIntegration.fromJson(Map<String, dynamic> json) =
      _$AppIntegrationImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String get icon;
  @override
  IntegrationCategory get category;
  @override
  bool get available;
  @override
  bool get premium;
  @override
  IntegrationStatus get status;
  @override
  List<IntegrationPermission> get permissions;
  @override
  String get websiteUrl;
  @override
  String get supportUrl;
  @override
  String get privacyPolicyUrl;
  @override
  bool get isComingSoon;
  @override
  String get comingSoonText;
  @override
  List<String> get features;
  @override
  Map<String, dynamic>? get configuration;

  /// Create a copy of AppIntegration
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AppIntegrationImplCopyWith<_$AppIntegrationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

IntegrationSyncSettings _$IntegrationSyncSettingsFromJson(
    Map<String, dynamic> json) {
  return _IntegrationSyncSettings.fromJson(json);
}

/// @nodoc
mixin _$IntegrationSyncSettings {
  bool get autoSync => throw _privateConstructorUsedError;
  Duration get syncFrequency => throw _privateConstructorUsedError;
  bool get syncWorkouts => throw _privateConstructorUsedError;
  bool get syncMeasurements => throw _privateConstructorUsedError;
  bool get syncGoals => throw _privateConstructorUsedError;
  bool get syncOverWiFi => throw _privateConstructorUsedError;
  bool get syncOverCellular => throw _privateConstructorUsedError;
  bool get syncNotifications => throw _privateConstructorUsedError;

  /// Serializes this IntegrationSyncSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IntegrationSyncSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IntegrationSyncSettingsCopyWith<IntegrationSyncSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationSyncSettingsCopyWith<$Res> {
  factory $IntegrationSyncSettingsCopyWith(IntegrationSyncSettings value,
          $Res Function(IntegrationSyncSettings) then) =
      _$IntegrationSyncSettingsCopyWithImpl<$Res, IntegrationSyncSettings>;
  @useResult
  $Res call(
      {bool autoSync,
      Duration syncFrequency,
      bool syncWorkouts,
      bool syncMeasurements,
      bool syncGoals,
      bool syncOverWiFi,
      bool syncOverCellular,
      bool syncNotifications});
}

/// @nodoc
class _$IntegrationSyncSettingsCopyWithImpl<$Res,
        $Val extends IntegrationSyncSettings>
    implements $IntegrationSyncSettingsCopyWith<$Res> {
  _$IntegrationSyncSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationSyncSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoSync = null,
    Object? syncFrequency = null,
    Object? syncWorkouts = null,
    Object? syncMeasurements = null,
    Object? syncGoals = null,
    Object? syncOverWiFi = null,
    Object? syncOverCellular = null,
    Object? syncNotifications = null,
  }) {
    return _then(_value.copyWith(
      autoSync: null == autoSync
          ? _value.autoSync
          : autoSync // ignore: cast_nullable_to_non_nullable
              as bool,
      syncFrequency: null == syncFrequency
          ? _value.syncFrequency
          : syncFrequency // ignore: cast_nullable_to_non_nullable
              as Duration,
      syncWorkouts: null == syncWorkouts
          ? _value.syncWorkouts
          : syncWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      syncMeasurements: null == syncMeasurements
          ? _value.syncMeasurements
          : syncMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      syncGoals: null == syncGoals
          ? _value.syncGoals
          : syncGoals // ignore: cast_nullable_to_non_nullable
              as bool,
      syncOverWiFi: null == syncOverWiFi
          ? _value.syncOverWiFi
          : syncOverWiFi // ignore: cast_nullable_to_non_nullable
              as bool,
      syncOverCellular: null == syncOverCellular
          ? _value.syncOverCellular
          : syncOverCellular // ignore: cast_nullable_to_non_nullable
              as bool,
      syncNotifications: null == syncNotifications
          ? _value.syncNotifications
          : syncNotifications // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntegrationSyncSettingsImplCopyWith<$Res>
    implements $IntegrationSyncSettingsCopyWith<$Res> {
  factory _$$IntegrationSyncSettingsImplCopyWith(
          _$IntegrationSyncSettingsImpl value,
          $Res Function(_$IntegrationSyncSettingsImpl) then) =
      __$$IntegrationSyncSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool autoSync,
      Duration syncFrequency,
      bool syncWorkouts,
      bool syncMeasurements,
      bool syncGoals,
      bool syncOverWiFi,
      bool syncOverCellular,
      bool syncNotifications});
}

/// @nodoc
class __$$IntegrationSyncSettingsImplCopyWithImpl<$Res>
    extends _$IntegrationSyncSettingsCopyWithImpl<$Res,
        _$IntegrationSyncSettingsImpl>
    implements _$$IntegrationSyncSettingsImplCopyWith<$Res> {
  __$$IntegrationSyncSettingsImplCopyWithImpl(
      _$IntegrationSyncSettingsImpl _value,
      $Res Function(_$IntegrationSyncSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationSyncSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoSync = null,
    Object? syncFrequency = null,
    Object? syncWorkouts = null,
    Object? syncMeasurements = null,
    Object? syncGoals = null,
    Object? syncOverWiFi = null,
    Object? syncOverCellular = null,
    Object? syncNotifications = null,
  }) {
    return _then(_$IntegrationSyncSettingsImpl(
      autoSync: null == autoSync
          ? _value.autoSync
          : autoSync // ignore: cast_nullable_to_non_nullable
              as bool,
      syncFrequency: null == syncFrequency
          ? _value.syncFrequency
          : syncFrequency // ignore: cast_nullable_to_non_nullable
              as Duration,
      syncWorkouts: null == syncWorkouts
          ? _value.syncWorkouts
          : syncWorkouts // ignore: cast_nullable_to_non_nullable
              as bool,
      syncMeasurements: null == syncMeasurements
          ? _value.syncMeasurements
          : syncMeasurements // ignore: cast_nullable_to_non_nullable
              as bool,
      syncGoals: null == syncGoals
          ? _value.syncGoals
          : syncGoals // ignore: cast_nullable_to_non_nullable
              as bool,
      syncOverWiFi: null == syncOverWiFi
          ? _value.syncOverWiFi
          : syncOverWiFi // ignore: cast_nullable_to_non_nullable
              as bool,
      syncOverCellular: null == syncOverCellular
          ? _value.syncOverCellular
          : syncOverCellular // ignore: cast_nullable_to_non_nullable
              as bool,
      syncNotifications: null == syncNotifications
          ? _value.syncNotifications
          : syncNotifications // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntegrationSyncSettingsImpl implements _IntegrationSyncSettings {
  const _$IntegrationSyncSettingsImpl(
      {this.autoSync = true,
      this.syncFrequency = const Duration(hours: 1),
      this.syncWorkouts = true,
      this.syncMeasurements = true,
      this.syncGoals = false,
      this.syncOverWiFi = true,
      this.syncOverCellular = false,
      this.syncNotifications = true});

  factory _$IntegrationSyncSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntegrationSyncSettingsImplFromJson(json);

  @override
  @JsonKey()
  final bool autoSync;
  @override
  @JsonKey()
  final Duration syncFrequency;
  @override
  @JsonKey()
  final bool syncWorkouts;
  @override
  @JsonKey()
  final bool syncMeasurements;
  @override
  @JsonKey()
  final bool syncGoals;
  @override
  @JsonKey()
  final bool syncOverWiFi;
  @override
  @JsonKey()
  final bool syncOverCellular;
  @override
  @JsonKey()
  final bool syncNotifications;

  @override
  String toString() {
    return 'IntegrationSyncSettings(autoSync: $autoSync, syncFrequency: $syncFrequency, syncWorkouts: $syncWorkouts, syncMeasurements: $syncMeasurements, syncGoals: $syncGoals, syncOverWiFi: $syncOverWiFi, syncOverCellular: $syncOverCellular, syncNotifications: $syncNotifications)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntegrationSyncSettingsImpl &&
            (identical(other.autoSync, autoSync) ||
                other.autoSync == autoSync) &&
            (identical(other.syncFrequency, syncFrequency) ||
                other.syncFrequency == syncFrequency) &&
            (identical(other.syncWorkouts, syncWorkouts) ||
                other.syncWorkouts == syncWorkouts) &&
            (identical(other.syncMeasurements, syncMeasurements) ||
                other.syncMeasurements == syncMeasurements) &&
            (identical(other.syncGoals, syncGoals) ||
                other.syncGoals == syncGoals) &&
            (identical(other.syncOverWiFi, syncOverWiFi) ||
                other.syncOverWiFi == syncOverWiFi) &&
            (identical(other.syncOverCellular, syncOverCellular) ||
                other.syncOverCellular == syncOverCellular) &&
            (identical(other.syncNotifications, syncNotifications) ||
                other.syncNotifications == syncNotifications));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      autoSync,
      syncFrequency,
      syncWorkouts,
      syncMeasurements,
      syncGoals,
      syncOverWiFi,
      syncOverCellular,
      syncNotifications);

  /// Create a copy of IntegrationSyncSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IntegrationSyncSettingsImplCopyWith<_$IntegrationSyncSettingsImpl>
      get copyWith => __$$IntegrationSyncSettingsImplCopyWithImpl<
          _$IntegrationSyncSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntegrationSyncSettingsImplToJson(
      this,
    );
  }
}

abstract class _IntegrationSyncSettings implements IntegrationSyncSettings {
  const factory _IntegrationSyncSettings(
      {final bool autoSync,
      final Duration syncFrequency,
      final bool syncWorkouts,
      final bool syncMeasurements,
      final bool syncGoals,
      final bool syncOverWiFi,
      final bool syncOverCellular,
      final bool syncNotifications}) = _$IntegrationSyncSettingsImpl;

  factory _IntegrationSyncSettings.fromJson(Map<String, dynamic> json) =
      _$IntegrationSyncSettingsImpl.fromJson;

  @override
  bool get autoSync;
  @override
  Duration get syncFrequency;
  @override
  bool get syncWorkouts;
  @override
  bool get syncMeasurements;
  @override
  bool get syncGoals;
  @override
  bool get syncOverWiFi;
  @override
  bool get syncOverCellular;
  @override
  bool get syncNotifications;

  /// Create a copy of IntegrationSyncSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IntegrationSyncSettingsImplCopyWith<_$IntegrationSyncSettingsImpl>
      get copyWith => throw _privateConstructorUsedError;
}

IntegrationEvent _$IntegrationEventFromJson(Map<String, dynamic> json) {
  return _IntegrationEvent.fromJson(json);
}

/// @nodoc
mixin _$IntegrationEvent {
  String get id => throw _privateConstructorUsedError;
  String get integrationId => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get success => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  Map<String, dynamic>? get data => throw _privateConstructorUsedError;

  /// Serializes this IntegrationEvent to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IntegrationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IntegrationEventCopyWith<IntegrationEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationEventCopyWith<$Res> {
  factory $IntegrationEventCopyWith(
          IntegrationEvent value, $Res Function(IntegrationEvent) then) =
      _$IntegrationEventCopyWithImpl<$Res, IntegrationEvent>;
  @useResult
  $Res call(
      {String id,
      String integrationId,
      String type,
      DateTime timestamp,
      String description,
      bool success,
      String? errorMessage,
      Map<String, dynamic>? data});
}

/// @nodoc
class _$IntegrationEventCopyWithImpl<$Res, $Val extends IntegrationEvent>
    implements $IntegrationEventCopyWith<$Res> {
  _$IntegrationEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? integrationId = null,
    Object? type = null,
    Object? timestamp = null,
    Object? description = null,
    Object? success = null,
    Object? errorMessage = freezed,
    Object? data = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      integrationId: null == integrationId
          ? _value.integrationId
          : integrationId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntegrationEventImplCopyWith<$Res>
    implements $IntegrationEventCopyWith<$Res> {
  factory _$$IntegrationEventImplCopyWith(_$IntegrationEventImpl value,
          $Res Function(_$IntegrationEventImpl) then) =
      __$$IntegrationEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String integrationId,
      String type,
      DateTime timestamp,
      String description,
      bool success,
      String? errorMessage,
      Map<String, dynamic>? data});
}

/// @nodoc
class __$$IntegrationEventImplCopyWithImpl<$Res>
    extends _$IntegrationEventCopyWithImpl<$Res, _$IntegrationEventImpl>
    implements _$$IntegrationEventImplCopyWith<$Res> {
  __$$IntegrationEventImplCopyWithImpl(_$IntegrationEventImpl _value,
      $Res Function(_$IntegrationEventImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? integrationId = null,
    Object? type = null,
    Object? timestamp = null,
    Object? description = null,
    Object? success = null,
    Object? errorMessage = freezed,
    Object? data = freezed,
  }) {
    return _then(_$IntegrationEventImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      integrationId: null == integrationId
          ? _value.integrationId
          : integrationId // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      success: null == success
          ? _value.success
          : success // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      data: freezed == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntegrationEventImpl implements _IntegrationEvent {
  const _$IntegrationEventImpl(
      {required this.id,
      required this.integrationId,
      required this.type,
      required this.timestamp,
      required this.description,
      this.success = false,
      this.errorMessage,
      final Map<String, dynamic>? data})
      : _data = data;

  factory _$IntegrationEventImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntegrationEventImplFromJson(json);

  @override
  final String id;
  @override
  final String integrationId;
  @override
  final String type;
  @override
  final DateTime timestamp;
  @override
  final String description;
  @override
  @JsonKey()
  final bool success;
  @override
  final String? errorMessage;
  final Map<String, dynamic>? _data;
  @override
  Map<String, dynamic>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableMapView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'IntegrationEvent(id: $id, integrationId: $integrationId, type: $type, timestamp: $timestamp, description: $description, success: $success, errorMessage: $errorMessage, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntegrationEventImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.integrationId, integrationId) ||
                other.integrationId == integrationId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.success, success) || other.success == success) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      integrationId,
      type,
      timestamp,
      description,
      success,
      errorMessage,
      const DeepCollectionEquality().hash(_data));

  /// Create a copy of IntegrationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IntegrationEventImplCopyWith<_$IntegrationEventImpl> get copyWith =>
      __$$IntegrationEventImplCopyWithImpl<_$IntegrationEventImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntegrationEventImplToJson(
      this,
    );
  }
}

abstract class _IntegrationEvent implements IntegrationEvent {
  const factory _IntegrationEvent(
      {required final String id,
      required final String integrationId,
      required final String type,
      required final DateTime timestamp,
      required final String description,
      final bool success,
      final String? errorMessage,
      final Map<String, dynamic>? data}) = _$IntegrationEventImpl;

  factory _IntegrationEvent.fromJson(Map<String, dynamic> json) =
      _$IntegrationEventImpl.fromJson;

  @override
  String get id;
  @override
  String get integrationId;
  @override
  String get type;
  @override
  DateTime get timestamp;
  @override
  String get description;
  @override
  bool get success;
  @override
  String? get errorMessage;
  @override
  Map<String, dynamic>? get data;

  /// Create a copy of IntegrationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IntegrationEventImplCopyWith<_$IntegrationEventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

IntegrationAnalytics _$IntegrationAnalyticsFromJson(Map<String, dynamic> json) {
  return _IntegrationAnalytics.fromJson(json);
}

/// @nodoc
mixin _$IntegrationAnalytics {
  String get integrationId => throw _privateConstructorUsedError;
  int get totalSyncs => throw _privateConstructorUsedError;
  int get successfulSyncs => throw _privateConstructorUsedError;
  int get failedSyncs => throw _privateConstructorUsedError;
  DateTime get lastSync => throw _privateConstructorUsedError;
  DateTime get lastSuccess => throw _privateConstructorUsedError;
  int get dataPointsTransferred => throw _privateConstructorUsedError;
  Duration get totalSyncTime => throw _privateConstructorUsedError;
  double get averageSyncTime => throw _privateConstructorUsedError;

  /// Serializes this IntegrationAnalytics to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IntegrationAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IntegrationAnalyticsCopyWith<IntegrationAnalytics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IntegrationAnalyticsCopyWith<$Res> {
  factory $IntegrationAnalyticsCopyWith(IntegrationAnalytics value,
          $Res Function(IntegrationAnalytics) then) =
      _$IntegrationAnalyticsCopyWithImpl<$Res, IntegrationAnalytics>;
  @useResult
  $Res call(
      {String integrationId,
      int totalSyncs,
      int successfulSyncs,
      int failedSyncs,
      DateTime lastSync,
      DateTime lastSuccess,
      int dataPointsTransferred,
      Duration totalSyncTime,
      double averageSyncTime});
}

/// @nodoc
class _$IntegrationAnalyticsCopyWithImpl<$Res,
        $Val extends IntegrationAnalytics>
    implements $IntegrationAnalyticsCopyWith<$Res> {
  _$IntegrationAnalyticsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IntegrationAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? integrationId = null,
    Object? totalSyncs = null,
    Object? successfulSyncs = null,
    Object? failedSyncs = null,
    Object? lastSync = null,
    Object? lastSuccess = null,
    Object? dataPointsTransferred = null,
    Object? totalSyncTime = null,
    Object? averageSyncTime = null,
  }) {
    return _then(_value.copyWith(
      integrationId: null == integrationId
          ? _value.integrationId
          : integrationId // ignore: cast_nullable_to_non_nullable
              as String,
      totalSyncs: null == totalSyncs
          ? _value.totalSyncs
          : totalSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      successfulSyncs: null == successfulSyncs
          ? _value.successfulSyncs
          : successfulSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      failedSyncs: null == failedSyncs
          ? _value.failedSyncs
          : failedSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      lastSync: null == lastSync
          ? _value.lastSync
          : lastSync // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastSuccess: null == lastSuccess
          ? _value.lastSuccess
          : lastSuccess // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dataPointsTransferred: null == dataPointsTransferred
          ? _value.dataPointsTransferred
          : dataPointsTransferred // ignore: cast_nullable_to_non_nullable
              as int,
      totalSyncTime: null == totalSyncTime
          ? _value.totalSyncTime
          : totalSyncTime // ignore: cast_nullable_to_non_nullable
              as Duration,
      averageSyncTime: null == averageSyncTime
          ? _value.averageSyncTime
          : averageSyncTime // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IntegrationAnalyticsImplCopyWith<$Res>
    implements $IntegrationAnalyticsCopyWith<$Res> {
  factory _$$IntegrationAnalyticsImplCopyWith(_$IntegrationAnalyticsImpl value,
          $Res Function(_$IntegrationAnalyticsImpl) then) =
      __$$IntegrationAnalyticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String integrationId,
      int totalSyncs,
      int successfulSyncs,
      int failedSyncs,
      DateTime lastSync,
      DateTime lastSuccess,
      int dataPointsTransferred,
      Duration totalSyncTime,
      double averageSyncTime});
}

/// @nodoc
class __$$IntegrationAnalyticsImplCopyWithImpl<$Res>
    extends _$IntegrationAnalyticsCopyWithImpl<$Res, _$IntegrationAnalyticsImpl>
    implements _$$IntegrationAnalyticsImplCopyWith<$Res> {
  __$$IntegrationAnalyticsImplCopyWithImpl(_$IntegrationAnalyticsImpl _value,
      $Res Function(_$IntegrationAnalyticsImpl) _then)
      : super(_value, _then);

  /// Create a copy of IntegrationAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? integrationId = null,
    Object? totalSyncs = null,
    Object? successfulSyncs = null,
    Object? failedSyncs = null,
    Object? lastSync = null,
    Object? lastSuccess = null,
    Object? dataPointsTransferred = null,
    Object? totalSyncTime = null,
    Object? averageSyncTime = null,
  }) {
    return _then(_$IntegrationAnalyticsImpl(
      integrationId: null == integrationId
          ? _value.integrationId
          : integrationId // ignore: cast_nullable_to_non_nullable
              as String,
      totalSyncs: null == totalSyncs
          ? _value.totalSyncs
          : totalSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      successfulSyncs: null == successfulSyncs
          ? _value.successfulSyncs
          : successfulSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      failedSyncs: null == failedSyncs
          ? _value.failedSyncs
          : failedSyncs // ignore: cast_nullable_to_non_nullable
              as int,
      lastSync: null == lastSync
          ? _value.lastSync
          : lastSync // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastSuccess: null == lastSuccess
          ? _value.lastSuccess
          : lastSuccess // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dataPointsTransferred: null == dataPointsTransferred
          ? _value.dataPointsTransferred
          : dataPointsTransferred // ignore: cast_nullable_to_non_nullable
              as int,
      totalSyncTime: null == totalSyncTime
          ? _value.totalSyncTime
          : totalSyncTime // ignore: cast_nullable_to_non_nullable
              as Duration,
      averageSyncTime: null == averageSyncTime
          ? _value.averageSyncTime
          : averageSyncTime // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IntegrationAnalyticsImpl implements _IntegrationAnalytics {
  const _$IntegrationAnalyticsImpl(
      {required this.integrationId,
      required this.totalSyncs,
      required this.successfulSyncs,
      required this.failedSyncs,
      required this.lastSync,
      required this.lastSuccess,
      this.dataPointsTransferred = 0,
      this.totalSyncTime = 0,
      this.averageSyncTime = 0});

  factory _$IntegrationAnalyticsImpl.fromJson(Map<String, dynamic> json) =>
      _$$IntegrationAnalyticsImplFromJson(json);

  @override
  final String integrationId;
  @override
  final int totalSyncs;
  @override
  final int successfulSyncs;
  @override
  final int failedSyncs;
  @override
  final DateTime lastSync;
  @override
  final DateTime lastSuccess;
  @override
  @JsonKey()
  final int dataPointsTransferred;
  @override
  @JsonKey()
  final Duration totalSyncTime;
  @override
  @JsonKey()
  final double averageSyncTime;

  @override
  String toString() {
    return 'IntegrationAnalytics(integrationId: $integrationId, totalSyncs: $totalSyncs, successfulSyncs: $successfulSyncs, failedSyncs: $failedSyncs, lastSync: $lastSync, lastSuccess: $lastSuccess, dataPointsTransferred: $dataPointsTransferred, totalSyncTime: $totalSyncTime, averageSyncTime: $averageSyncTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IntegrationAnalyticsImpl &&
            (identical(other.integrationId, integrationId) ||
                other.integrationId == integrationId) &&
            (identical(other.totalSyncs, totalSyncs) ||
                other.totalSyncs == totalSyncs) &&
            (identical(other.successfulSyncs, successfulSyncs) ||
                other.successfulSyncs == successfulSyncs) &&
            (identical(other.failedSyncs, failedSyncs) ||
                other.failedSyncs == failedSyncs) &&
            (identical(other.lastSync, lastSync) ||
                other.lastSync == lastSync) &&
            (identical(other.lastSuccess, lastSuccess) ||
                other.lastSuccess == lastSuccess) &&
            (identical(other.dataPointsTransferred, dataPointsTransferred) ||
                other.dataPointsTransferred == dataPointsTransferred) &&
            (identical(other.totalSyncTime, totalSyncTime) ||
                other.totalSyncTime == totalSyncTime) &&
            (identical(other.averageSyncTime, averageSyncTime) ||
                other.averageSyncTime == averageSyncTime));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      integrationId,
      totalSyncs,
      successfulSyncs,
      failedSyncs,
      lastSync,
      lastSuccess,
      dataPointsTransferred,
      totalSyncTime,
      averageSyncTime);

  /// Create a copy of IntegrationAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IntegrationAnalyticsImplCopyWith<_$IntegrationAnalyticsImpl>
      get copyWith =>
          __$$IntegrationAnalyticsImplCopyWithImpl<_$IntegrationAnalyticsImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IntegrationAnalyticsImplToJson(
      this,
    );
  }
}

abstract class _IntegrationAnalytics implements IntegrationAnalytics {
  const factory _IntegrationAnalytics(
      {required final String integrationId,
      required final int totalSyncs,
      required final int successfulSyncs,
      required final int failedSyncs,
      required final DateTime lastSync,
      required final DateTime lastSuccess,
      final int dataPointsTransferred,
      final Duration totalSyncTime,
      final double averageSyncTime}) = _$IntegrationAnalyticsImpl;

  factory _IntegrationAnalytics.fromJson(Map<String, dynamic> json) =
      _$IntegrationAnalyticsImpl.fromJson;

  @override
  String get integrationId;
  @override
  int get totalSyncs;
  @override
  int get successfulSyncs;
  @override
  int get failedSyncs;
  @override
  DateTime get lastSync;
  @override
  DateTime get lastSuccess;
  @override
  int get dataPointsTransferred;
  @override
  Duration get totalSyncTime;
  @override
  double get averageSyncTime;

  /// Create a copy of IntegrationAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IntegrationAnalyticsImplCopyWith<_$IntegrationAnalyticsImpl>
      get copyWith => throw _privateConstructorUsedError;
}
