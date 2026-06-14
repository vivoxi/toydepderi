// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'license_state_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$LicenseStateModel {
  bool get manualEnabled => throw _privateConstructorUsedError;
  bool get voiceEnabled => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;
  DateTime? get lastVerifiedAt => throw _privateConstructorUsedError;
  String? get deviceId => throw _privateConstructorUsedError;
  String? get tokenHash => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $LicenseStateModelCopyWith<LicenseStateModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LicenseStateModelCopyWith<$Res> {
  factory $LicenseStateModelCopyWith(
          LicenseStateModel value, $Res Function(LicenseStateModel) then) =
      _$LicenseStateModelCopyWithImpl<$Res, LicenseStateModel>;
  @useResult
  $Res call(
      {bool manualEnabled,
      bool voiceEnabled,
      DateTime? expiresAt,
      DateTime? lastVerifiedAt,
      String? deviceId,
      String? tokenHash});
}

/// @nodoc
class _$LicenseStateModelCopyWithImpl<$Res, $Val extends LicenseStateModel>
    implements $LicenseStateModelCopyWith<$Res> {
  _$LicenseStateModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? manualEnabled = null,
    Object? voiceEnabled = null,
    Object? expiresAt = freezed,
    Object? lastVerifiedAt = freezed,
    Object? deviceId = freezed,
    Object? tokenHash = freezed,
  }) {
    return _then(_value.copyWith(
      manualEnabled: null == manualEnabled
          ? _value.manualEnabled
          : manualEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      voiceEnabled: null == voiceEnabled
          ? _value.voiceEnabled
          : voiceEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      expiresAt: freezed == expiresAt
          ? _value.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastVerifiedAt: freezed == lastVerifiedAt
          ? _value.lastVerifiedAt
          : lastVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      tokenHash: freezed == tokenHash
          ? _value.tokenHash
          : tokenHash // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LicenseStateModelImplCopyWith<$Res>
    implements $LicenseStateModelCopyWith<$Res> {
  factory _$$LicenseStateModelImplCopyWith(_$LicenseStateModelImpl value,
          $Res Function(_$LicenseStateModelImpl) then) =
      __$$LicenseStateModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool manualEnabled,
      bool voiceEnabled,
      DateTime? expiresAt,
      DateTime? lastVerifiedAt,
      String? deviceId,
      String? tokenHash});
}

/// @nodoc
class __$$LicenseStateModelImplCopyWithImpl<$Res>
    extends _$LicenseStateModelCopyWithImpl<$Res, _$LicenseStateModelImpl>
    implements _$$LicenseStateModelImplCopyWith<$Res> {
  __$$LicenseStateModelImplCopyWithImpl(_$LicenseStateModelImpl _value,
      $Res Function(_$LicenseStateModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? manualEnabled = null,
    Object? voiceEnabled = null,
    Object? expiresAt = freezed,
    Object? lastVerifiedAt = freezed,
    Object? deviceId = freezed,
    Object? tokenHash = freezed,
  }) {
    return _then(_$LicenseStateModelImpl(
      manualEnabled: null == manualEnabled
          ? _value.manualEnabled
          : manualEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      voiceEnabled: null == voiceEnabled
          ? _value.voiceEnabled
          : voiceEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      expiresAt: freezed == expiresAt
          ? _value.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastVerifiedAt: freezed == lastVerifiedAt
          ? _value.lastVerifiedAt
          : lastVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      tokenHash: freezed == tokenHash
          ? _value.tokenHash
          : tokenHash // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$LicenseStateModelImpl extends _LicenseStateModel {
  const _$LicenseStateModelImpl(
      {this.manualEnabled = false,
      this.voiceEnabled = false,
      this.expiresAt,
      this.lastVerifiedAt,
      this.deviceId,
      this.tokenHash})
      : super._();

  @override
  @JsonKey()
  final bool manualEnabled;
  @override
  @JsonKey()
  final bool voiceEnabled;
  @override
  final DateTime? expiresAt;
  @override
  final DateTime? lastVerifiedAt;
  @override
  final String? deviceId;
  @override
  final String? tokenHash;

  @override
  String toString() {
    return 'LicenseStateModel(manualEnabled: $manualEnabled, voiceEnabled: $voiceEnabled, expiresAt: $expiresAt, lastVerifiedAt: $lastVerifiedAt, deviceId: $deviceId, tokenHash: $tokenHash)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LicenseStateModelImpl &&
            (identical(other.manualEnabled, manualEnabled) ||
                other.manualEnabled == manualEnabled) &&
            (identical(other.voiceEnabled, voiceEnabled) ||
                other.voiceEnabled == voiceEnabled) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.lastVerifiedAt, lastVerifiedAt) ||
                other.lastVerifiedAt == lastVerifiedAt) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.tokenHash, tokenHash) ||
                other.tokenHash == tokenHash));
  }

  @override
  int get hashCode => Object.hash(runtimeType, manualEnabled, voiceEnabled,
      expiresAt, lastVerifiedAt, deviceId, tokenHash);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LicenseStateModelImplCopyWith<_$LicenseStateModelImpl> get copyWith =>
      __$$LicenseStateModelImplCopyWithImpl<_$LicenseStateModelImpl>(
          this, _$identity);
}

abstract class _LicenseStateModel extends LicenseStateModel {
  const factory _LicenseStateModel(
      {final bool manualEnabled,
      final bool voiceEnabled,
      final DateTime? expiresAt,
      final DateTime? lastVerifiedAt,
      final String? deviceId,
      final String? tokenHash}) = _$LicenseStateModelImpl;
  const _LicenseStateModel._() : super._();

  @override
  bool get manualEnabled;
  @override
  bool get voiceEnabled;
  @override
  DateTime? get expiresAt;
  @override
  DateTime? get lastVerifiedAt;
  @override
  String? get deviceId;
  @override
  String? get tokenHash;
  @override
  @JsonKey(ignore: true)
  _$$LicenseStateModelImplCopyWith<_$LicenseStateModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
