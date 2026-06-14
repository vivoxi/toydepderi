// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parsed_voice_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ParsedVoiceEntry {
  /// What the user described: a ledger entry (receivable/payable tied to a
  /// contact) or a standalone expense. Defaults to 'entry' so older backend
  /// responses that omit the field keep mapping to receivable/payable.
  String get kind => throw _privateConstructorUsedError; // 'entry' | 'expense'
  /// The raw words the AI heard/read, echoed back so the user can verify what
  /// was understood. Null for older backend responses that omit it.
  String? get transcript => throw _privateConstructorUsedError;
  String? get contactName => throw _privateConstructorUsedError;
  String get entryType =>
      throw _privateConstructorUsedError; // 'receivable' | 'payable'
  /// Money direction from the user's point of view: 'in' (received/borrowed)
  /// or 'out' (gave/lent/paid). The app combines this with the contact's
  /// current balance to decide whether an entry is a NEW debt or a PAYMENT
  /// that settles an existing one. Null for older backend responses.
  String? get flow => throw _privateConstructorUsedError; // 'in' | 'out'
  /// Preset expense category key (when [kind] == 'expense'); null otherwise.
  String? get categoryKey => throw _privateConstructorUsedError;
  int get amount => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  double get rate => throw _privateConstructorUsedError;
  String? get date => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  double get confidence => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ParsedVoiceEntryCopyWith<ParsedVoiceEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ParsedVoiceEntryCopyWith<$Res> {
  factory $ParsedVoiceEntryCopyWith(
          ParsedVoiceEntry value, $Res Function(ParsedVoiceEntry) then) =
      _$ParsedVoiceEntryCopyWithImpl<$Res, ParsedVoiceEntry>;
  @useResult
  $Res call(
      {String kind,
      String? transcript,
      String? contactName,
      String entryType,
      String? flow,
      String? categoryKey,
      int amount,
      String currency,
      double rate,
      String? date,
      String? note,
      double confidence});
}

/// @nodoc
class _$ParsedVoiceEntryCopyWithImpl<$Res, $Val extends ParsedVoiceEntry>
    implements $ParsedVoiceEntryCopyWith<$Res> {
  _$ParsedVoiceEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? kind = null,
    Object? transcript = freezed,
    Object? contactName = freezed,
    Object? entryType = null,
    Object? flow = freezed,
    Object? categoryKey = freezed,
    Object? amount = null,
    Object? currency = null,
    Object? rate = null,
    Object? date = freezed,
    Object? note = freezed,
    Object? confidence = null,
  }) {
    return _then(_value.copyWith(
      kind: null == kind
          ? _value.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as String,
      transcript: freezed == transcript
          ? _value.transcript
          : transcript // ignore: cast_nullable_to_non_nullable
              as String?,
      contactName: freezed == contactName
          ? _value.contactName
          : contactName // ignore: cast_nullable_to_non_nullable
              as String?,
      entryType: null == entryType
          ? _value.entryType
          : entryType // ignore: cast_nullable_to_non_nullable
              as String,
      flow: freezed == flow
          ? _value.flow
          : flow // ignore: cast_nullable_to_non_nullable
              as String?,
      categoryKey: freezed == categoryKey
          ? _value.categoryKey
          : categoryKey // ignore: cast_nullable_to_non_nullable
              as String?,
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
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      confidence: null == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ParsedVoiceEntryImplCopyWith<$Res>
    implements $ParsedVoiceEntryCopyWith<$Res> {
  factory _$$ParsedVoiceEntryImplCopyWith(_$ParsedVoiceEntryImpl value,
          $Res Function(_$ParsedVoiceEntryImpl) then) =
      __$$ParsedVoiceEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String kind,
      String? transcript,
      String? contactName,
      String entryType,
      String? flow,
      String? categoryKey,
      int amount,
      String currency,
      double rate,
      String? date,
      String? note,
      double confidence});
}

/// @nodoc
class __$$ParsedVoiceEntryImplCopyWithImpl<$Res>
    extends _$ParsedVoiceEntryCopyWithImpl<$Res, _$ParsedVoiceEntryImpl>
    implements _$$ParsedVoiceEntryImplCopyWith<$Res> {
  __$$ParsedVoiceEntryImplCopyWithImpl(_$ParsedVoiceEntryImpl _value,
      $Res Function(_$ParsedVoiceEntryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? kind = null,
    Object? transcript = freezed,
    Object? contactName = freezed,
    Object? entryType = null,
    Object? flow = freezed,
    Object? categoryKey = freezed,
    Object? amount = null,
    Object? currency = null,
    Object? rate = null,
    Object? date = freezed,
    Object? note = freezed,
    Object? confidence = null,
  }) {
    return _then(_$ParsedVoiceEntryImpl(
      kind: null == kind
          ? _value.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as String,
      transcript: freezed == transcript
          ? _value.transcript
          : transcript // ignore: cast_nullable_to_non_nullable
              as String?,
      contactName: freezed == contactName
          ? _value.contactName
          : contactName // ignore: cast_nullable_to_non_nullable
              as String?,
      entryType: null == entryType
          ? _value.entryType
          : entryType // ignore: cast_nullable_to_non_nullable
              as String,
      flow: freezed == flow
          ? _value.flow
          : flow // ignore: cast_nullable_to_non_nullable
              as String?,
      categoryKey: freezed == categoryKey
          ? _value.categoryKey
          : categoryKey // ignore: cast_nullable_to_non_nullable
              as String?,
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
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      confidence: null == confidence
          ? _value.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$ParsedVoiceEntryImpl implements _ParsedVoiceEntry {
  const _$ParsedVoiceEntryImpl(
      {this.kind = 'entry',
      this.transcript,
      this.contactName,
      this.entryType = 'receivable',
      this.flow,
      this.categoryKey,
      required this.amount,
      required this.currency,
      required this.rate,
      this.date,
      this.note,
      this.confidence = 0.0});

  /// What the user described: a ledger entry (receivable/payable tied to a
  /// contact) or a standalone expense. Defaults to 'entry' so older backend
  /// responses that omit the field keep mapping to receivable/payable.
  @override
  @JsonKey()
  final String kind;
// 'entry' | 'expense'
  /// The raw words the AI heard/read, echoed back so the user can verify what
  /// was understood. Null for older backend responses that omit it.
  @override
  final String? transcript;
  @override
  final String? contactName;
  @override
  @JsonKey()
  final String entryType;
// 'receivable' | 'payable'
  /// Money direction from the user's point of view: 'in' (received/borrowed)
  /// or 'out' (gave/lent/paid). The app combines this with the contact's
  /// current balance to decide whether an entry is a NEW debt or a PAYMENT
  /// that settles an existing one. Null for older backend responses.
  @override
  final String? flow;
// 'in' | 'out'
  /// Preset expense category key (when [kind] == 'expense'); null otherwise.
  @override
  final String? categoryKey;
  @override
  final int amount;
  @override
  final String currency;
  @override
  final double rate;
  @override
  final String? date;
  @override
  final String? note;
  @override
  @JsonKey()
  final double confidence;

  @override
  String toString() {
    return 'ParsedVoiceEntry(kind: $kind, transcript: $transcript, contactName: $contactName, entryType: $entryType, flow: $flow, categoryKey: $categoryKey, amount: $amount, currency: $currency, rate: $rate, date: $date, note: $note, confidence: $confidence)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParsedVoiceEntryImpl &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.transcript, transcript) ||
                other.transcript == transcript) &&
            (identical(other.contactName, contactName) ||
                other.contactName == contactName) &&
            (identical(other.entryType, entryType) ||
                other.entryType == entryType) &&
            (identical(other.flow, flow) || other.flow == flow) &&
            (identical(other.categoryKey, categoryKey) ||
                other.categoryKey == categoryKey) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.rate, rate) || other.rate == rate) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      kind,
      transcript,
      contactName,
      entryType,
      flow,
      categoryKey,
      amount,
      currency,
      rate,
      date,
      note,
      confidence);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ParsedVoiceEntryImplCopyWith<_$ParsedVoiceEntryImpl> get copyWith =>
      __$$ParsedVoiceEntryImplCopyWithImpl<_$ParsedVoiceEntryImpl>(
          this, _$identity);
}

abstract class _ParsedVoiceEntry implements ParsedVoiceEntry {
  const factory _ParsedVoiceEntry(
      {final String kind,
      final String? transcript,
      final String? contactName,
      final String entryType,
      final String? flow,
      final String? categoryKey,
      required final int amount,
      required final String currency,
      required final double rate,
      final String? date,
      final String? note,
      final double confidence}) = _$ParsedVoiceEntryImpl;

  @override

  /// What the user described: a ledger entry (receivable/payable tied to a
  /// contact) or a standalone expense. Defaults to 'entry' so older backend
  /// responses that omit the field keep mapping to receivable/payable.
  String get kind;
  @override // 'entry' | 'expense'
  /// The raw words the AI heard/read, echoed back so the user can verify what
  /// was understood. Null for older backend responses that omit it.
  String? get transcript;
  @override
  String? get contactName;
  @override
  String get entryType;
  @override // 'receivable' | 'payable'
  /// Money direction from the user's point of view: 'in' (received/borrowed)
  /// or 'out' (gave/lent/paid). The app combines this with the contact's
  /// current balance to decide whether an entry is a NEW debt or a PAYMENT
  /// that settles an existing one. Null for older backend responses.
  String? get flow;
  @override // 'in' | 'out'
  /// Preset expense category key (when [kind] == 'expense'); null otherwise.
  String? get categoryKey;
  @override
  int get amount;
  @override
  String get currency;
  @override
  double get rate;
  @override
  String? get date;
  @override
  String? get note;
  @override
  double get confidence;
  @override
  @JsonKey(ignore: true)
  _$$ParsedVoiceEntryImplCopyWith<_$ParsedVoiceEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
