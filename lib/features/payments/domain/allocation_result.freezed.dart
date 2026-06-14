// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'allocation_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AllocationResult {
  List<PaymentAllocation> get allocations => throw _privateConstructorUsedError;
  List<Entry> get updatedEntries => throw _privateConstructorUsedError;
  CreditBalance? get newCreditBalance => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AllocationResultCopyWith<AllocationResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AllocationResultCopyWith<$Res> {
  factory $AllocationResultCopyWith(
          AllocationResult value, $Res Function(AllocationResult) then) =
      _$AllocationResultCopyWithImpl<$Res, AllocationResult>;
  @useResult
  $Res call(
      {List<PaymentAllocation> allocations,
      List<Entry> updatedEntries,
      CreditBalance? newCreditBalance});

  $CreditBalanceCopyWith<$Res>? get newCreditBalance;
}

/// @nodoc
class _$AllocationResultCopyWithImpl<$Res, $Val extends AllocationResult>
    implements $AllocationResultCopyWith<$Res> {
  _$AllocationResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allocations = null,
    Object? updatedEntries = null,
    Object? newCreditBalance = freezed,
  }) {
    return _then(_value.copyWith(
      allocations: null == allocations
          ? _value.allocations
          : allocations // ignore: cast_nullable_to_non_nullable
              as List<PaymentAllocation>,
      updatedEntries: null == updatedEntries
          ? _value.updatedEntries
          : updatedEntries // ignore: cast_nullable_to_non_nullable
              as List<Entry>,
      newCreditBalance: freezed == newCreditBalance
          ? _value.newCreditBalance
          : newCreditBalance // ignore: cast_nullable_to_non_nullable
              as CreditBalance?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $CreditBalanceCopyWith<$Res>? get newCreditBalance {
    if (_value.newCreditBalance == null) {
      return null;
    }

    return $CreditBalanceCopyWith<$Res>(_value.newCreditBalance!, (value) {
      return _then(_value.copyWith(newCreditBalance: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AllocationResultImplCopyWith<$Res>
    implements $AllocationResultCopyWith<$Res> {
  factory _$$AllocationResultImplCopyWith(_$AllocationResultImpl value,
          $Res Function(_$AllocationResultImpl) then) =
      __$$AllocationResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<PaymentAllocation> allocations,
      List<Entry> updatedEntries,
      CreditBalance? newCreditBalance});

  @override
  $CreditBalanceCopyWith<$Res>? get newCreditBalance;
}

/// @nodoc
class __$$AllocationResultImplCopyWithImpl<$Res>
    extends _$AllocationResultCopyWithImpl<$Res, _$AllocationResultImpl>
    implements _$$AllocationResultImplCopyWith<$Res> {
  __$$AllocationResultImplCopyWithImpl(_$AllocationResultImpl _value,
      $Res Function(_$AllocationResultImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allocations = null,
    Object? updatedEntries = null,
    Object? newCreditBalance = freezed,
  }) {
    return _then(_$AllocationResultImpl(
      allocations: null == allocations
          ? _value._allocations
          : allocations // ignore: cast_nullable_to_non_nullable
              as List<PaymentAllocation>,
      updatedEntries: null == updatedEntries
          ? _value._updatedEntries
          : updatedEntries // ignore: cast_nullable_to_non_nullable
              as List<Entry>,
      newCreditBalance: freezed == newCreditBalance
          ? _value.newCreditBalance
          : newCreditBalance // ignore: cast_nullable_to_non_nullable
              as CreditBalance?,
    ));
  }
}

/// @nodoc

class _$AllocationResultImpl implements _AllocationResult {
  const _$AllocationResultImpl(
      {required final List<PaymentAllocation> allocations,
      required final List<Entry> updatedEntries,
      this.newCreditBalance})
      : _allocations = allocations,
        _updatedEntries = updatedEntries;

  final List<PaymentAllocation> _allocations;
  @override
  List<PaymentAllocation> get allocations {
    if (_allocations is EqualUnmodifiableListView) return _allocations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allocations);
  }

  final List<Entry> _updatedEntries;
  @override
  List<Entry> get updatedEntries {
    if (_updatedEntries is EqualUnmodifiableListView) return _updatedEntries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_updatedEntries);
  }

  @override
  final CreditBalance? newCreditBalance;

  @override
  String toString() {
    return 'AllocationResult(allocations: $allocations, updatedEntries: $updatedEntries, newCreditBalance: $newCreditBalance)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AllocationResultImpl &&
            const DeepCollectionEquality()
                .equals(other._allocations, _allocations) &&
            const DeepCollectionEquality()
                .equals(other._updatedEntries, _updatedEntries) &&
            (identical(other.newCreditBalance, newCreditBalance) ||
                other.newCreditBalance == newCreditBalance));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_allocations),
      const DeepCollectionEquality().hash(_updatedEntries),
      newCreditBalance);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AllocationResultImplCopyWith<_$AllocationResultImpl> get copyWith =>
      __$$AllocationResultImplCopyWithImpl<_$AllocationResultImpl>(
          this, _$identity);
}

abstract class _AllocationResult implements AllocationResult {
  const factory _AllocationResult(
      {required final List<PaymentAllocation> allocations,
      required final List<Entry> updatedEntries,
      final CreditBalance? newCreditBalance}) = _$AllocationResultImpl;

  @override
  List<PaymentAllocation> get allocations;
  @override
  List<Entry> get updatedEntries;
  @override
  CreditBalance? get newCreditBalance;
  @override
  @JsonKey(ignore: true)
  _$$AllocationResultImplCopyWith<_$AllocationResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
