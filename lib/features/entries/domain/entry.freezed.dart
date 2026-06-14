// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Entry {
  String get id => throw _privateConstructorUsedError;
  String? get contactId => throw _privateConstructorUsedError;
  EntryType get entryType => throw _privateConstructorUsedError;
  int get amount => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  double get rate => throw _privateConstructorUsedError;
  int get amountTmt => throw _privateConstructorUsedError;
  int get amountUsd => throw _privateConstructorUsedError;
  SettlementType get settlementType => throw _privateConstructorUsedError;
  DateTime get entryDate => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  EntryStatus get status => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  bool get isDeleted => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $EntryCopyWith<Entry> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EntryCopyWith<$Res> {
  factory $EntryCopyWith(Entry value, $Res Function(Entry) then) =
      _$EntryCopyWithImpl<$Res, Entry>;
  @useResult
  $Res call(
      {String id,
      String? contactId,
      EntryType entryType,
      int amount,
      String currency,
      double rate,
      int amountTmt,
      int amountUsd,
      SettlementType settlementType,
      DateTime entryDate,
      DateTime? dueDate,
      EntryStatus status,
      String? note,
      bool isDeleted,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$EntryCopyWithImpl<$Res, $Val extends Entry>
    implements $EntryCopyWith<$Res> {
  _$EntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? contactId = freezed,
    Object? entryType = null,
    Object? amount = null,
    Object? currency = null,
    Object? rate = null,
    Object? amountTmt = null,
    Object? amountUsd = null,
    Object? settlementType = null,
    Object? entryDate = null,
    Object? dueDate = freezed,
    Object? status = null,
    Object? note = freezed,
    Object? isDeleted = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      contactId: freezed == contactId
          ? _value.contactId
          : contactId // ignore: cast_nullable_to_non_nullable
              as String?,
      entryType: null == entryType
          ? _value.entryType
          : entryType // ignore: cast_nullable_to_non_nullable
              as EntryType,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      rate: null == rate
          ? _value.rate
          : rate // ignore: cast_nullable_to_non_nullable
              as double,
      amountTmt: null == amountTmt
          ? _value.amountTmt
          : amountTmt // ignore: cast_nullable_to_non_nullable
              as int,
      amountUsd: null == amountUsd
          ? _value.amountUsd
          : amountUsd // ignore: cast_nullable_to_non_nullable
              as int,
      settlementType: null == settlementType
          ? _value.settlementType
          : settlementType // ignore: cast_nullable_to_non_nullable
              as SettlementType,
      entryDate: null == entryDate
          ? _value.entryDate
          : entryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as EntryStatus,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$EntryImplCopyWith<$Res> implements $EntryCopyWith<$Res> {
  factory _$$EntryImplCopyWith(
          _$EntryImpl value, $Res Function(_$EntryImpl) then) =
      __$$EntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String? contactId,
      EntryType entryType,
      int amount,
      String currency,
      double rate,
      int amountTmt,
      int amountUsd,
      SettlementType settlementType,
      DateTime entryDate,
      DateTime? dueDate,
      EntryStatus status,
      String? note,
      bool isDeleted,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$EntryImplCopyWithImpl<$Res>
    extends _$EntryCopyWithImpl<$Res, _$EntryImpl>
    implements _$$EntryImplCopyWith<$Res> {
  __$$EntryImplCopyWithImpl(
      _$EntryImpl _value, $Res Function(_$EntryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? contactId = freezed,
    Object? entryType = null,
    Object? amount = null,
    Object? currency = null,
    Object? rate = null,
    Object? amountTmt = null,
    Object? amountUsd = null,
    Object? settlementType = null,
    Object? entryDate = null,
    Object? dueDate = freezed,
    Object? status = null,
    Object? note = freezed,
    Object? isDeleted = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$EntryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      contactId: freezed == contactId
          ? _value.contactId
          : contactId // ignore: cast_nullable_to_non_nullable
              as String?,
      entryType: null == entryType
          ? _value.entryType
          : entryType // ignore: cast_nullable_to_non_nullable
              as EntryType,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as int,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      rate: null == rate
          ? _value.rate
          : rate // ignore: cast_nullable_to_non_nullable
              as double,
      amountTmt: null == amountTmt
          ? _value.amountTmt
          : amountTmt // ignore: cast_nullable_to_non_nullable
              as int,
      amountUsd: null == amountUsd
          ? _value.amountUsd
          : amountUsd // ignore: cast_nullable_to_non_nullable
              as int,
      settlementType: null == settlementType
          ? _value.settlementType
          : settlementType // ignore: cast_nullable_to_non_nullable
              as SettlementType,
      entryDate: null == entryDate
          ? _value.entryDate
          : entryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as EntryStatus,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      isDeleted: null == isDeleted
          ? _value.isDeleted
          : isDeleted // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$EntryImpl implements _Entry {
  const _$EntryImpl(
      {required this.id,
      this.contactId,
      required this.entryType,
      required this.amount,
      required this.currency,
      required this.rate,
      required this.amountTmt,
      required this.amountUsd,
      required this.settlementType,
      required this.entryDate,
      this.dueDate,
      required this.status,
      this.note,
      this.isDeleted = false,
      required this.createdAt,
      required this.updatedAt});

  @override
  final String id;
  @override
  final String? contactId;
  @override
  final EntryType entryType;
  @override
  final int amount;
  @override
  final String currency;
  @override
  final double rate;
  @override
  final int amountTmt;
  @override
  final int amountUsd;
  @override
  final SettlementType settlementType;
  @override
  final DateTime entryDate;
  @override
  final DateTime? dueDate;
  @override
  final EntryStatus status;
  @override
  final String? note;
  @override
  @JsonKey()
  final bool isDeleted;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'Entry(id: $id, contactId: $contactId, entryType: $entryType, amount: $amount, currency: $currency, rate: $rate, amountTmt: $amountTmt, amountUsd: $amountUsd, settlementType: $settlementType, entryDate: $entryDate, dueDate: $dueDate, status: $status, note: $note, isDeleted: $isDeleted, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.contactId, contactId) ||
                other.contactId == contactId) &&
            (identical(other.entryType, entryType) ||
                other.entryType == entryType) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.rate, rate) || other.rate == rate) &&
            (identical(other.amountTmt, amountTmt) ||
                other.amountTmt == amountTmt) &&
            (identical(other.amountUsd, amountUsd) ||
                other.amountUsd == amountUsd) &&
            (identical(other.settlementType, settlementType) ||
                other.settlementType == settlementType) &&
            (identical(other.entryDate, entryDate) ||
                other.entryDate == entryDate) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.isDeleted, isDeleted) ||
                other.isDeleted == isDeleted) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      contactId,
      entryType,
      amount,
      currency,
      rate,
      amountTmt,
      amountUsd,
      settlementType,
      entryDate,
      dueDate,
      status,
      note,
      isDeleted,
      createdAt,
      updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$EntryImplCopyWith<_$EntryImpl> get copyWith =>
      __$$EntryImplCopyWithImpl<_$EntryImpl>(this, _$identity);
}

abstract class _Entry implements Entry {
  const factory _Entry(
      {required final String id,
      final String? contactId,
      required final EntryType entryType,
      required final int amount,
      required final String currency,
      required final double rate,
      required final int amountTmt,
      required final int amountUsd,
      required final SettlementType settlementType,
      required final DateTime entryDate,
      final DateTime? dueDate,
      required final EntryStatus status,
      final String? note,
      final bool isDeleted,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$EntryImpl;

  @override
  String get id;
  @override
  String? get contactId;
  @override
  EntryType get entryType;
  @override
  int get amount;
  @override
  String get currency;
  @override
  double get rate;
  @override
  int get amountTmt;
  @override
  int get amountUsd;
  @override
  SettlementType get settlementType;
  @override
  DateTime get entryDate;
  @override
  DateTime? get dueDate;
  @override
  EntryStatus get status;
  @override
  String? get note;
  @override
  bool get isDeleted;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$EntryImplCopyWith<_$EntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
