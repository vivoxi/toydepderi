// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Entitlement {
  Plan get plan => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;
  bool get grandfathered => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EntitlementCopyWith<Entitlement> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EntitlementCopyWith<$Res> {
  factory $EntitlementCopyWith(
          Entitlement value, $Res Function(Entitlement) then) =
      _$EntitlementCopyWithImpl<$Res, Entitlement>;
  @useResult
  $Res call({Plan plan, DateTime? expiresAt, bool grandfathered});
}

/// @nodoc
class _$EntitlementCopyWithImpl<$Res, $Val extends Entitlement>
    implements $EntitlementCopyWith<$Res> {
  _$EntitlementCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? plan = null,
    Object? expiresAt = freezed,
    Object? grandfathered = null,
  }) {
    return _then(_value.copyWith(
      plan: null == plan
          ? _value.plan
          : plan // ignore: cast_nullable_to_non_nullable
              as Plan,
      expiresAt: freezed == expiresAt
          ? _value.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      grandfathered: null == grandfathered
          ? _value.grandfathered
          : grandfathered // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EntitlementImplCopyWith<$Res>
    implements $EntitlementCopyWith<$Res> {
  factory _$$EntitlementImplCopyWith(
          _$EntitlementImpl value, $Res Function(_$EntitlementImpl) then) =
      __$$EntitlementImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Plan plan, DateTime? expiresAt, bool grandfathered});
}

/// @nodoc
class __$$EntitlementImplCopyWithImpl<$Res>
    extends _$EntitlementCopyWithImpl<$Res, _$EntitlementImpl>
    implements _$$EntitlementImplCopyWith<$Res> {
  __$$EntitlementImplCopyWithImpl(
      _$EntitlementImpl _value, $Res Function(_$EntitlementImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? plan = null,
    Object? expiresAt = freezed,
    Object? grandfathered = null,
  }) {
    return _then(_$EntitlementImpl(
      plan: null == plan
          ? _value.plan
          : plan // ignore: cast_nullable_to_non_nullable
              as Plan,
      expiresAt: freezed == expiresAt
          ? _value.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      grandfathered: null == grandfathered
          ? _value.grandfathered
          : grandfathered // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$EntitlementImpl extends _Entitlement {
  const _$EntitlementImpl(
      {required this.plan, this.expiresAt, this.grandfathered = false})
      : super._();

  @override
  final Plan plan;
  @override
  final DateTime? expiresAt;
  @override
  @JsonKey()
  final bool grandfathered;

  @override
  String toString() {
    return 'Entitlement(plan: $plan, expiresAt: $expiresAt, grandfathered: $grandfathered)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EntitlementImpl &&
            (identical(other.plan, plan) || other.plan == plan) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.grandfathered, grandfathered) ||
                other.grandfathered == grandfathered));
  }

  @override
  int get hashCode => Object.hash(runtimeType, plan, expiresAt, grandfathered);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EntitlementImplCopyWith<_$EntitlementImpl> get copyWith =>
      __$$EntitlementImplCopyWithImpl<_$EntitlementImpl>(this, _$identity);
}

abstract class _Entitlement extends Entitlement {
  const factory _Entitlement(
      {required final Plan plan,
      final DateTime? expiresAt,
      final bool grandfathered}) = _$EntitlementImpl;
  const _Entitlement._() : super._();

  @override
  Plan get plan;
  @override
  DateTime? get expiresAt;
  @override
  bool get grandfathered;
  @override
  @JsonKey(ignore: true)
  _$$EntitlementImplCopyWith<_$EntitlementImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
