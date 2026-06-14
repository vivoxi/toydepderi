// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContactsTable extends Contacts
    with TableInfo<$ContactsTable, ContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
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
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        phone,
        type,
        note,
        isFavorite,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        localUpdatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(Insertable<ContactRow> instance,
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
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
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
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }
}

class ContactRow extends DataClass implements Insertable<ContactRow> {
  final String id;
  final String name;
  final String? phone;
  final String type;
  final String? note;
  final bool isFavorite;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime localUpdatedAt;
  const ContactRow(
      {required this.id,
      required this.name,
      this.phone,
      required this.type,
      this.note,
      required this.isFavorite,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      required this.localUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      id: Value(id),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      type: Value(type),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isFavorite: Value(isFavorite),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localUpdatedAt: Value(localUpdatedAt),
    );
  }

  factory ContactRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      type: serializer.fromJson<String>(json['type']),
      note: serializer.fromJson<String?>(json['note']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'type': serializer.toJson<String>(type),
      'note': serializer.toJson<String?>(note),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
    };
  }

  ContactRow copyWith(
          {String? id,
          String? name,
          Value<String?> phone = const Value.absent(),
          String? type,
          Value<String?> note = const Value.absent(),
          bool? isFavorite,
          bool? isDeleted,
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          DateTime? localUpdatedAt}) =>
      ContactRow(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        type: type ?? this.type,
        note: note.present ? note.value : this.note,
        isFavorite: isFavorite ?? this.isFavorite,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      );
  ContactRow copyWithCompanion(ContactsCompanion data) {
    return ContactRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      type: data.type.present ? data.type.value : this.type,
      note: data.note.present ? data.note.value : this.note,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, type, note, isFavorite,
      isDeleted, deletedAt, createdAt, updatedAt, localUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.type == this.type &&
          other.note == this.note &&
          other.isFavorite == this.isFavorite &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt);
}

class ContactsCompanion extends UpdateCompanion<ContactRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String> type;
  final Value<String?> note;
  final Value<bool> isFavorite;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<int> rowid;
  const ContactsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.type = const Value.absent(),
    this.note = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    required String type,
    this.note = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        type = Value(type),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        localUpdatedAt = Value(localUpdatedAt);
  static Insertable<ContactRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? type,
    Expression<String>? note,
    Expression<bool>? isFavorite,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (type != null) 'type': type,
      if (note != null) 'note': note,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? phone,
      Value<String>? type,
      Value<String?>? note,
      Value<bool>? isFavorite,
      Value<bool>? isDeleted,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime>? localUpdatedAt,
      Value<int>? rowid}) {
    return ContactsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('type: $type, ')
          ..write('note: $note, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts (id)'));
  static const VerificationMeta _entryTypeMeta =
      const VerificationMeta('entryType');
  @override
  late final GeneratedColumn<String> entryType = GeneratedColumn<String>(
      'entry_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _amountTmtMeta =
      const VerificationMeta('amountTmt');
  @override
  late final GeneratedColumn<int> amountTmt = GeneratedColumn<int>(
      'amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountUsdMeta =
      const VerificationMeta('amountUsd');
  @override
  late final GeneratedColumn<int> amountUsd = GeneratedColumn<int>(
      'amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _settlementTypeMeta =
      const VerificationMeta('settlementType');
  @override
  late final GeneratedColumn<String> settlementType = GeneratedColumn<String>(
      'settlement_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<DateTime> entryDate = GeneratedColumn<DateTime>(
      'entry_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
      'due_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cascadeDeletedMeta =
      const VerificationMeta('cascadeDeleted');
  @override
  late final GeneratedColumn<bool> cascadeDeleted = GeneratedColumn<bool>(
      'cascade_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("cascade_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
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
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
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
        note,
        status,
        isDeleted,
        deletedAt,
        cascadeDeleted,
        createdAt,
        updatedAt,
        localUpdatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(Insertable<EntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    }
    if (data.containsKey('entry_type')) {
      context.handle(_entryTypeMeta,
          entryType.isAcceptableOrUnknown(data['entry_type']!, _entryTypeMeta));
    } else if (isInserting) {
      context.missing(_entryTypeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('amount_tmt')) {
      context.handle(_amountTmtMeta,
          amountTmt.isAcceptableOrUnknown(data['amount_tmt']!, _amountTmtMeta));
    } else if (isInserting) {
      context.missing(_amountTmtMeta);
    }
    if (data.containsKey('amount_usd')) {
      context.handle(_amountUsdMeta,
          amountUsd.isAcceptableOrUnknown(data['amount_usd']!, _amountUsdMeta));
    } else if (isInserting) {
      context.missing(_amountUsdMeta);
    }
    if (data.containsKey('settlement_type')) {
      context.handle(
          _settlementTypeMeta,
          settlementType.isAcceptableOrUnknown(
              data['settlement_type']!, _settlementTypeMeta));
    } else if (isInserting) {
      context.missing(_settlementTypeMeta);
    }
    if (data.containsKey('entry_date')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('cascade_deleted')) {
      context.handle(
          _cascadeDeletedMeta,
          cascadeDeleted.isAcceptableOrUnknown(
              data['cascade_deleted']!, _cascadeDeletedMeta));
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
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id']),
      entryType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      amountTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_tmt'])!,
      amountUsd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_usd'])!,
      settlementType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}settlement_type'])!,
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}entry_date'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_date']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      cascadeDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cascade_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final String id;
  final String? contactId;
  final String entryType;
  final int amount;
  final String currency;
  final double rate;
  final int amountTmt;
  final int amountUsd;
  final String settlementType;
  final DateTime entryDate;
  final DateTime? dueDate;
  final String? note;
  final String status;
  final bool isDeleted;
  final DateTime? deletedAt;
  final bool cascadeDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime localUpdatedAt;
  const EntryRow(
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
      this.note,
      required this.status,
      required this.isDeleted,
      this.deletedAt,
      required this.cascadeDeleted,
      required this.createdAt,
      required this.updatedAt,
      required this.localUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || contactId != null) {
      map['contact_id'] = Variable<String>(contactId);
    }
    map['entry_type'] = Variable<String>(entryType);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    map['rate'] = Variable<double>(rate);
    map['amount_tmt'] = Variable<int>(amountTmt);
    map['amount_usd'] = Variable<int>(amountUsd);
    map['settlement_type'] = Variable<String>(settlementType);
    map['entry_date'] = Variable<DateTime>(entryDate);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['status'] = Variable<String>(status);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cascade_deleted'] = Variable<bool>(cascadeDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      contactId: contactId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactId),
      entryType: Value(entryType),
      amount: Value(amount),
      currency: Value(currency),
      rate: Value(rate),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      settlementType: Value(settlementType),
      entryDate: Value(entryDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      status: Value(status),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cascadeDeleted: Value(cascadeDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localUpdatedAt: Value(localUpdatedAt),
    );
  }

  factory EntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<String>(json['id']),
      contactId: serializer.fromJson<String?>(json['contactId']),
      entryType: serializer.fromJson<String>(json['entryType']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      rate: serializer.fromJson<double>(json['rate']),
      amountTmt: serializer.fromJson<int>(json['amountTmt']),
      amountUsd: serializer.fromJson<int>(json['amountUsd']),
      settlementType: serializer.fromJson<String>(json['settlementType']),
      entryDate: serializer.fromJson<DateTime>(json['entryDate']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      note: serializer.fromJson<String?>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cascadeDeleted: serializer.fromJson<bool>(json['cascadeDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contactId': serializer.toJson<String?>(contactId),
      'entryType': serializer.toJson<String>(entryType),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'rate': serializer.toJson<double>(rate),
      'amountTmt': serializer.toJson<int>(amountTmt),
      'amountUsd': serializer.toJson<int>(amountUsd),
      'settlementType': serializer.toJson<String>(settlementType),
      'entryDate': serializer.toJson<DateTime>(entryDate),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'note': serializer.toJson<String?>(note),
      'status': serializer.toJson<String>(status),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cascadeDeleted': serializer.toJson<bool>(cascadeDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
    };
  }

  EntryRow copyWith(
          {String? id,
          Value<String?> contactId = const Value.absent(),
          String? entryType,
          int? amount,
          String? currency,
          double? rate,
          int? amountTmt,
          int? amountUsd,
          String? settlementType,
          DateTime? entryDate,
          Value<DateTime?> dueDate = const Value.absent(),
          Value<String?> note = const Value.absent(),
          String? status,
          bool? isDeleted,
          Value<DateTime?> deletedAt = const Value.absent(),
          bool? cascadeDeleted,
          DateTime? createdAt,
          DateTime? updatedAt,
          DateTime? localUpdatedAt}) =>
      EntryRow(
        id: id ?? this.id,
        contactId: contactId.present ? contactId.value : this.contactId,
        entryType: entryType ?? this.entryType,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        rate: rate ?? this.rate,
        amountTmt: amountTmt ?? this.amountTmt,
        amountUsd: amountUsd ?? this.amountUsd,
        settlementType: settlementType ?? this.settlementType,
        entryDate: entryDate ?? this.entryDate,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        note: note.present ? note.value : this.note,
        status: status ?? this.status,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      );
  EntryRow copyWithCompanion(EntriesCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      entryType: data.entryType.present ? data.entryType.value : this.entryType,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      rate: data.rate.present ? data.rate.value : this.rate,
      amountTmt: data.amountTmt.present ? data.amountTmt.value : this.amountTmt,
      amountUsd: data.amountUsd.present ? data.amountUsd.value : this.amountUsd,
      settlementType: data.settlementType.present
          ? data.settlementType.value
          : this.settlementType,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cascadeDeleted: data.cascadeDeleted.present
          ? data.cascadeDeleted.value
          : this.cascadeDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('entryType: $entryType, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('settlementType: $settlementType, ')
          ..write('entryDate: $entryDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
      note,
      status,
      isDeleted,
      deletedAt,
      cascadeDeleted,
      createdAt,
      updatedAt,
      localUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.contactId == this.contactId &&
          other.entryType == this.entryType &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.rate == this.rate &&
          other.amountTmt == this.amountTmt &&
          other.amountUsd == this.amountUsd &&
          other.settlementType == this.settlementType &&
          other.entryDate == this.entryDate &&
          other.dueDate == this.dueDate &&
          other.note == this.note &&
          other.status == this.status &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.cascadeDeleted == this.cascadeDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt);
}

class EntriesCompanion extends UpdateCompanion<EntryRow> {
  final Value<String> id;
  final Value<String?> contactId;
  final Value<String> entryType;
  final Value<int> amount;
  final Value<String> currency;
  final Value<double> rate;
  final Value<int> amountTmt;
  final Value<int> amountUsd;
  final Value<String> settlementType;
  final Value<DateTime> entryDate;
  final Value<DateTime?> dueDate;
  final Value<String?> note;
  final Value<String> status;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<bool> cascadeDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.contactId = const Value.absent(),
    this.entryType = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.rate = const Value.absent(),
    this.amountTmt = const Value.absent(),
    this.amountUsd = const Value.absent(),
    this.settlementType = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    this.contactId = const Value.absent(),
    required String entryType,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required String settlementType,
    required DateTime entryDate,
    this.dueDate = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        entryType = Value(entryType),
        amount = Value(amount),
        currency = Value(currency),
        rate = Value(rate),
        amountTmt = Value(amountTmt),
        amountUsd = Value(amountUsd),
        settlementType = Value(settlementType),
        entryDate = Value(entryDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        localUpdatedAt = Value(localUpdatedAt);
  static Insertable<EntryRow> custom({
    Expression<String>? id,
    Expression<String>? contactId,
    Expression<String>? entryType,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<double>? rate,
    Expression<int>? amountTmt,
    Expression<int>? amountUsd,
    Expression<String>? settlementType,
    Expression<DateTime>? entryDate,
    Expression<DateTime>? dueDate,
    Expression<String>? note,
    Expression<String>? status,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<bool>? cascadeDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contactId != null) 'contact_id': contactId,
      if (entryType != null) 'entry_type': entryType,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (rate != null) 'rate': rate,
      if (amountTmt != null) 'amount_tmt': amountTmt,
      if (amountUsd != null) 'amount_usd': amountUsd,
      if (settlementType != null) 'settlement_type': settlementType,
      if (entryDate != null) 'entry_date': entryDate,
      if (dueDate != null) 'due_date': dueDate,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cascadeDeleted != null) 'cascade_deleted': cascadeDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith(
      {Value<String>? id,
      Value<String?>? contactId,
      Value<String>? entryType,
      Value<int>? amount,
      Value<String>? currency,
      Value<double>? rate,
      Value<int>? amountTmt,
      Value<int>? amountUsd,
      Value<String>? settlementType,
      Value<DateTime>? entryDate,
      Value<DateTime?>? dueDate,
      Value<String?>? note,
      Value<String>? status,
      Value<bool>? isDeleted,
      Value<DateTime?>? deletedAt,
      Value<bool>? cascadeDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime>? localUpdatedAt,
      Value<int>? rowid}) {
    return EntriesCompanion(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      entryType: entryType ?? this.entryType,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      amountTmt: amountTmt ?? this.amountTmt,
      amountUsd: amountUsd ?? this.amountUsd,
      settlementType: settlementType ?? this.settlementType,
      entryDate: entryDate ?? this.entryDate,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      status: status ?? this.status,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (entryType.present) {
      map['entry_type'] = Variable<String>(entryType.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (amountTmt.present) {
      map['amount_tmt'] = Variable<int>(amountTmt.value);
    }
    if (amountUsd.present) {
      map['amount_usd'] = Variable<int>(amountUsd.value);
    }
    if (settlementType.present) {
      map['settlement_type'] = Variable<String>(settlementType.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<DateTime>(entryDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cascadeDeleted.present) {
      map['cascade_deleted'] = Variable<bool>(cascadeDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('entryType: $entryType, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('settlementType: $settlementType, ')
          ..write('entryDate: $entryDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts (id)'));
  static const VerificationMeta _paymentDirectionMeta =
      const VerificationMeta('paymentDirection');
  @override
  late final GeneratedColumn<String> paymentDirection = GeneratedColumn<String>(
      'payment_direction', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _amountTmtMeta =
      const VerificationMeta('amountTmt');
  @override
  late final GeneratedColumn<int> amountTmt = GeneratedColumn<int>(
      'amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountUsdMeta =
      const VerificationMeta('amountUsd');
  @override
  late final GeneratedColumn<int> amountUsd = GeneratedColumn<int>(
      'amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _paymentDateMeta =
      const VerificationMeta('paymentDate');
  @override
  late final GeneratedColumn<DateTime> paymentDate = GeneratedColumn<DateTime>(
      'payment_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cascadeDeletedMeta =
      const VerificationMeta('cascadeDeleted');
  @override
  late final GeneratedColumn<bool> cascadeDeleted = GeneratedColumn<bool>(
      'cascade_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("cascade_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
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
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        contactId,
        paymentDirection,
        amount,
        currency,
        rate,
        amountTmt,
        amountUsd,
        method,
        paymentDate,
        note,
        isDeleted,
        deletedAt,
        cascadeDeleted,
        createdAt,
        updatedAt,
        localUpdatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    } else if (isInserting) {
      context.missing(_contactIdMeta);
    }
    if (data.containsKey('payment_direction')) {
      context.handle(
          _paymentDirectionMeta,
          paymentDirection.isAcceptableOrUnknown(
              data['payment_direction']!, _paymentDirectionMeta));
    } else if (isInserting) {
      context.missing(_paymentDirectionMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('amount_tmt')) {
      context.handle(_amountTmtMeta,
          amountTmt.isAcceptableOrUnknown(data['amount_tmt']!, _amountTmtMeta));
    } else if (isInserting) {
      context.missing(_amountTmtMeta);
    }
    if (data.containsKey('amount_usd')) {
      context.handle(_amountUsdMeta,
          amountUsd.isAcceptableOrUnknown(data['amount_usd']!, _amountUsdMeta));
    } else if (isInserting) {
      context.missing(_amountUsdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('payment_date')) {
      context.handle(
          _paymentDateMeta,
          paymentDate.isAcceptableOrUnknown(
              data['payment_date']!, _paymentDateMeta));
    } else if (isInserting) {
      context.missing(_paymentDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('cascade_deleted')) {
      context.handle(
          _cascadeDeletedMeta,
          cascadeDeleted.isAcceptableOrUnknown(
              data['cascade_deleted']!, _cascadeDeletedMeta));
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
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id'])!,
      paymentDirection: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}payment_direction'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      amountTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_tmt'])!,
      amountUsd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_usd'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      paymentDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}payment_date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      cascadeDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cascade_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final String contactId;
  final String paymentDirection;
  final int amount;
  final String currency;
  final double rate;
  final int amountTmt;
  final int amountUsd;
  final String method;
  final DateTime paymentDate;
  final String? note;
  final bool isDeleted;
  final DateTime? deletedAt;
  final bool cascadeDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime localUpdatedAt;
  const PaymentRow(
      {required this.id,
      required this.contactId,
      required this.paymentDirection,
      required this.amount,
      required this.currency,
      required this.rate,
      required this.amountTmt,
      required this.amountUsd,
      required this.method,
      required this.paymentDate,
      this.note,
      required this.isDeleted,
      this.deletedAt,
      required this.cascadeDeleted,
      required this.createdAt,
      required this.updatedAt,
      required this.localUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contact_id'] = Variable<String>(contactId);
    map['payment_direction'] = Variable<String>(paymentDirection);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    map['rate'] = Variable<double>(rate);
    map['amount_tmt'] = Variable<int>(amountTmt);
    map['amount_usd'] = Variable<int>(amountUsd);
    map['method'] = Variable<String>(method);
    map['payment_date'] = Variable<DateTime>(paymentDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cascade_deleted'] = Variable<bool>(cascadeDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      contactId: Value(contactId),
      paymentDirection: Value(paymentDirection),
      amount: Value(amount),
      currency: Value(currency),
      rate: Value(rate),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      method: Value(method),
      paymentDate: Value(paymentDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cascadeDeleted: Value(cascadeDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localUpdatedAt: Value(localUpdatedAt),
    );
  }

  factory PaymentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      contactId: serializer.fromJson<String>(json['contactId']),
      paymentDirection: serializer.fromJson<String>(json['paymentDirection']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      rate: serializer.fromJson<double>(json['rate']),
      amountTmt: serializer.fromJson<int>(json['amountTmt']),
      amountUsd: serializer.fromJson<int>(json['amountUsd']),
      method: serializer.fromJson<String>(json['method']),
      paymentDate: serializer.fromJson<DateTime>(json['paymentDate']),
      note: serializer.fromJson<String?>(json['note']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cascadeDeleted: serializer.fromJson<bool>(json['cascadeDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contactId': serializer.toJson<String>(contactId),
      'paymentDirection': serializer.toJson<String>(paymentDirection),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'rate': serializer.toJson<double>(rate),
      'amountTmt': serializer.toJson<int>(amountTmt),
      'amountUsd': serializer.toJson<int>(amountUsd),
      'method': serializer.toJson<String>(method),
      'paymentDate': serializer.toJson<DateTime>(paymentDate),
      'note': serializer.toJson<String?>(note),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cascadeDeleted': serializer.toJson<bool>(cascadeDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
    };
  }

  PaymentRow copyWith(
          {String? id,
          String? contactId,
          String? paymentDirection,
          int? amount,
          String? currency,
          double? rate,
          int? amountTmt,
          int? amountUsd,
          String? method,
          DateTime? paymentDate,
          Value<String?> note = const Value.absent(),
          bool? isDeleted,
          Value<DateTime?> deletedAt = const Value.absent(),
          bool? cascadeDeleted,
          DateTime? createdAt,
          DateTime? updatedAt,
          DateTime? localUpdatedAt}) =>
      PaymentRow(
        id: id ?? this.id,
        contactId: contactId ?? this.contactId,
        paymentDirection: paymentDirection ?? this.paymentDirection,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        rate: rate ?? this.rate,
        amountTmt: amountTmt ?? this.amountTmt,
        amountUsd: amountUsd ?? this.amountUsd,
        method: method ?? this.method,
        paymentDate: paymentDate ?? this.paymentDate,
        note: note.present ? note.value : this.note,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      paymentDirection: data.paymentDirection.present
          ? data.paymentDirection.value
          : this.paymentDirection,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      rate: data.rate.present ? data.rate.value : this.rate,
      amountTmt: data.amountTmt.present ? data.amountTmt.value : this.amountTmt,
      amountUsd: data.amountUsd.present ? data.amountUsd.value : this.amountUsd,
      method: data.method.present ? data.method.value : this.method,
      paymentDate:
          data.paymentDate.present ? data.paymentDate.value : this.paymentDate,
      note: data.note.present ? data.note.value : this.note,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cascadeDeleted: data.cascadeDeleted.present
          ? data.cascadeDeleted.value
          : this.cascadeDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('paymentDirection: $paymentDirection, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('method: $method, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      contactId,
      paymentDirection,
      amount,
      currency,
      rate,
      amountTmt,
      amountUsd,
      method,
      paymentDate,
      note,
      isDeleted,
      deletedAt,
      cascadeDeleted,
      createdAt,
      updatedAt,
      localUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.contactId == this.contactId &&
          other.paymentDirection == this.paymentDirection &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.rate == this.rate &&
          other.amountTmt == this.amountTmt &&
          other.amountUsd == this.amountUsd &&
          other.method == this.method &&
          other.paymentDate == this.paymentDate &&
          other.note == this.note &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.cascadeDeleted == this.cascadeDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<String> contactId;
  final Value<String> paymentDirection;
  final Value<int> amount;
  final Value<String> currency;
  final Value<double> rate;
  final Value<int> amountTmt;
  final Value<int> amountUsd;
  final Value<String> method;
  final Value<DateTime> paymentDate;
  final Value<String?> note;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<bool> cascadeDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.contactId = const Value.absent(),
    this.paymentDirection = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.rate = const Value.absent(),
    this.amountTmt = const Value.absent(),
    this.amountUsd = const Value.absent(),
    this.method = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String contactId,
    required String paymentDirection,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required String method,
    required DateTime paymentDate,
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        contactId = Value(contactId),
        paymentDirection = Value(paymentDirection),
        amount = Value(amount),
        currency = Value(currency),
        rate = Value(rate),
        amountTmt = Value(amountTmt),
        amountUsd = Value(amountUsd),
        method = Value(method),
        paymentDate = Value(paymentDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        localUpdatedAt = Value(localUpdatedAt);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<String>? contactId,
    Expression<String>? paymentDirection,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<double>? rate,
    Expression<int>? amountTmt,
    Expression<int>? amountUsd,
    Expression<String>? method,
    Expression<DateTime>? paymentDate,
    Expression<String>? note,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<bool>? cascadeDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contactId != null) 'contact_id': contactId,
      if (paymentDirection != null) 'payment_direction': paymentDirection,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (rate != null) 'rate': rate,
      if (amountTmt != null) 'amount_tmt': amountTmt,
      if (amountUsd != null) 'amount_usd': amountUsd,
      if (method != null) 'method': method,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (note != null) 'note': note,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cascadeDeleted != null) 'cascade_deleted': cascadeDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? contactId,
      Value<String>? paymentDirection,
      Value<int>? amount,
      Value<String>? currency,
      Value<double>? rate,
      Value<int>? amountTmt,
      Value<int>? amountUsd,
      Value<String>? method,
      Value<DateTime>? paymentDate,
      Value<String?>? note,
      Value<bool>? isDeleted,
      Value<DateTime?>? deletedAt,
      Value<bool>? cascadeDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime>? localUpdatedAt,
      Value<int>? rowid}) {
    return PaymentsCompanion(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      paymentDirection: paymentDirection ?? this.paymentDirection,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      amountTmt: amountTmt ?? this.amountTmt,
      amountUsd: amountUsd ?? this.amountUsd,
      method: method ?? this.method,
      paymentDate: paymentDate ?? this.paymentDate,
      note: note ?? this.note,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (paymentDirection.present) {
      map['payment_direction'] = Variable<String>(paymentDirection.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (amountTmt.present) {
      map['amount_tmt'] = Variable<int>(amountTmt.value);
    }
    if (amountUsd.present) {
      map['amount_usd'] = Variable<int>(amountUsd.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<DateTime>(paymentDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cascadeDeleted.present) {
      map['cascade_deleted'] = Variable<bool>(cascadeDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('paymentDirection: $paymentDirection, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('method: $method, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentAllocationsTable extends PaymentAllocations
    with TableInfo<$PaymentAllocationsTable, PaymentAllocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentAllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _paymentIdMeta =
      const VerificationMeta('paymentId');
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
      'payment_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES payments (id)'));
  static const VerificationMeta _entryIdMeta =
      const VerificationMeta('entryId');
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
      'entry_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES entries (id)'));
  static const VerificationMeta _appliedAmountEntryCurrencyMeta =
      const VerificationMeta('appliedAmountEntryCurrency');
  @override
  late final GeneratedColumn<int> appliedAmountEntryCurrency =
      GeneratedColumn<int>('applied_amount_entry_currency', aliasedName, false,
          type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _appliedAmountTmtMeta =
      const VerificationMeta('appliedAmountTmt');
  @override
  late final GeneratedColumn<int> appliedAmountTmt = GeneratedColumn<int>(
      'applied_amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _appliedAmountUsdMeta =
      const VerificationMeta('appliedAmountUsd');
  @override
  late final GeneratedColumn<int> appliedAmountUsd = GeneratedColumn<int>(
      'applied_amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _appliedRateMeta =
      const VerificationMeta('appliedRate');
  @override
  late final GeneratedColumn<double> appliedRate = GeneratedColumn<double>(
      'applied_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        paymentId,
        entryId,
        appliedAmountEntryCurrency,
        appliedAmountTmt,
        appliedAmountUsd,
        appliedRate,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_allocations';
  @override
  VerificationContext validateIntegrity(
      Insertable<PaymentAllocationRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(_paymentIdMeta,
          paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta));
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(_entryIdMeta,
          entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta));
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('applied_amount_entry_currency')) {
      context.handle(
          _appliedAmountEntryCurrencyMeta,
          appliedAmountEntryCurrency.isAcceptableOrUnknown(
              data['applied_amount_entry_currency']!,
              _appliedAmountEntryCurrencyMeta));
    } else if (isInserting) {
      context.missing(_appliedAmountEntryCurrencyMeta);
    }
    if (data.containsKey('applied_amount_tmt')) {
      context.handle(
          _appliedAmountTmtMeta,
          appliedAmountTmt.isAcceptableOrUnknown(
              data['applied_amount_tmt']!, _appliedAmountTmtMeta));
    } else if (isInserting) {
      context.missing(_appliedAmountTmtMeta);
    }
    if (data.containsKey('applied_amount_usd')) {
      context.handle(
          _appliedAmountUsdMeta,
          appliedAmountUsd.isAcceptableOrUnknown(
              data['applied_amount_usd']!, _appliedAmountUsdMeta));
    } else if (isInserting) {
      context.missing(_appliedAmountUsdMeta);
    }
    if (data.containsKey('applied_rate')) {
      context.handle(
          _appliedRateMeta,
          appliedRate.isAcceptableOrUnknown(
              data['applied_rate']!, _appliedRateMeta));
    } else if (isInserting) {
      context.missing(_appliedRateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentAllocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentAllocationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      paymentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_id'])!,
      entryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_id'])!,
      appliedAmountEntryCurrency: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}applied_amount_entry_currency'])!,
      appliedAmountTmt: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}applied_amount_tmt'])!,
      appliedAmountUsd: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}applied_amount_usd'])!,
      appliedRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}applied_rate'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PaymentAllocationsTable createAlias(String alias) {
    return $PaymentAllocationsTable(attachedDatabase, alias);
  }
}

class PaymentAllocationRow extends DataClass
    implements Insertable<PaymentAllocationRow> {
  final String id;
  final String paymentId;
  final String entryId;
  final int appliedAmountEntryCurrency;
  final int appliedAmountTmt;
  final int appliedAmountUsd;
  final double appliedRate;
  final DateTime createdAt;
  const PaymentAllocationRow(
      {required this.id,
      required this.paymentId,
      required this.entryId,
      required this.appliedAmountEntryCurrency,
      required this.appliedAmountTmt,
      required this.appliedAmountUsd,
      required this.appliedRate,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payment_id'] = Variable<String>(paymentId);
    map['entry_id'] = Variable<String>(entryId);
    map['applied_amount_entry_currency'] =
        Variable<int>(appliedAmountEntryCurrency);
    map['applied_amount_tmt'] = Variable<int>(appliedAmountTmt);
    map['applied_amount_usd'] = Variable<int>(appliedAmountUsd);
    map['applied_rate'] = Variable<double>(appliedRate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PaymentAllocationsCompanion toCompanion(bool nullToAbsent) {
    return PaymentAllocationsCompanion(
      id: Value(id),
      paymentId: Value(paymentId),
      entryId: Value(entryId),
      appliedAmountEntryCurrency: Value(appliedAmountEntryCurrency),
      appliedAmountTmt: Value(appliedAmountTmt),
      appliedAmountUsd: Value(appliedAmountUsd),
      appliedRate: Value(appliedRate),
      createdAt: Value(createdAt),
    );
  }

  factory PaymentAllocationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentAllocationRow(
      id: serializer.fromJson<String>(json['id']),
      paymentId: serializer.fromJson<String>(json['paymentId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      appliedAmountEntryCurrency:
          serializer.fromJson<int>(json['appliedAmountEntryCurrency']),
      appliedAmountTmt: serializer.fromJson<int>(json['appliedAmountTmt']),
      appliedAmountUsd: serializer.fromJson<int>(json['appliedAmountUsd']),
      appliedRate: serializer.fromJson<double>(json['appliedRate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'paymentId': serializer.toJson<String>(paymentId),
      'entryId': serializer.toJson<String>(entryId),
      'appliedAmountEntryCurrency':
          serializer.toJson<int>(appliedAmountEntryCurrency),
      'appliedAmountTmt': serializer.toJson<int>(appliedAmountTmt),
      'appliedAmountUsd': serializer.toJson<int>(appliedAmountUsd),
      'appliedRate': serializer.toJson<double>(appliedRate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PaymentAllocationRow copyWith(
          {String? id,
          String? paymentId,
          String? entryId,
          int? appliedAmountEntryCurrency,
          int? appliedAmountTmt,
          int? appliedAmountUsd,
          double? appliedRate,
          DateTime? createdAt}) =>
      PaymentAllocationRow(
        id: id ?? this.id,
        paymentId: paymentId ?? this.paymentId,
        entryId: entryId ?? this.entryId,
        appliedAmountEntryCurrency:
            appliedAmountEntryCurrency ?? this.appliedAmountEntryCurrency,
        appliedAmountTmt: appliedAmountTmt ?? this.appliedAmountTmt,
        appliedAmountUsd: appliedAmountUsd ?? this.appliedAmountUsd,
        appliedRate: appliedRate ?? this.appliedRate,
        createdAt: createdAt ?? this.createdAt,
      );
  PaymentAllocationRow copyWithCompanion(PaymentAllocationsCompanion data) {
    return PaymentAllocationRow(
      id: data.id.present ? data.id.value : this.id,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      appliedAmountEntryCurrency: data.appliedAmountEntryCurrency.present
          ? data.appliedAmountEntryCurrency.value
          : this.appliedAmountEntryCurrency,
      appliedAmountTmt: data.appliedAmountTmt.present
          ? data.appliedAmountTmt.value
          : this.appliedAmountTmt,
      appliedAmountUsd: data.appliedAmountUsd.present
          ? data.appliedAmountUsd.value
          : this.appliedAmountUsd,
      appliedRate:
          data.appliedRate.present ? data.appliedRate.value : this.appliedRate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentAllocationRow(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('entryId: $entryId, ')
          ..write('appliedAmountEntryCurrency: $appliedAmountEntryCurrency, ')
          ..write('appliedAmountTmt: $appliedAmountTmt, ')
          ..write('appliedAmountUsd: $appliedAmountUsd, ')
          ..write('appliedRate: $appliedRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      paymentId,
      entryId,
      appliedAmountEntryCurrency,
      appliedAmountTmt,
      appliedAmountUsd,
      appliedRate,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentAllocationRow &&
          other.id == this.id &&
          other.paymentId == this.paymentId &&
          other.entryId == this.entryId &&
          other.appliedAmountEntryCurrency == this.appliedAmountEntryCurrency &&
          other.appliedAmountTmt == this.appliedAmountTmt &&
          other.appliedAmountUsd == this.appliedAmountUsd &&
          other.appliedRate == this.appliedRate &&
          other.createdAt == this.createdAt);
}

class PaymentAllocationsCompanion
    extends UpdateCompanion<PaymentAllocationRow> {
  final Value<String> id;
  final Value<String> paymentId;
  final Value<String> entryId;
  final Value<int> appliedAmountEntryCurrency;
  final Value<int> appliedAmountTmt;
  final Value<int> appliedAmountUsd;
  final Value<double> appliedRate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PaymentAllocationsCompanion({
    this.id = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.appliedAmountEntryCurrency = const Value.absent(),
    this.appliedAmountTmt = const Value.absent(),
    this.appliedAmountUsd = const Value.absent(),
    this.appliedRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentAllocationsCompanion.insert({
    required String id,
    required String paymentId,
    required String entryId,
    required int appliedAmountEntryCurrency,
    required int appliedAmountTmt,
    required int appliedAmountUsd,
    required double appliedRate,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        paymentId = Value(paymentId),
        entryId = Value(entryId),
        appliedAmountEntryCurrency = Value(appliedAmountEntryCurrency),
        appliedAmountTmt = Value(appliedAmountTmt),
        appliedAmountUsd = Value(appliedAmountUsd),
        appliedRate = Value(appliedRate),
        createdAt = Value(createdAt);
  static Insertable<PaymentAllocationRow> custom({
    Expression<String>? id,
    Expression<String>? paymentId,
    Expression<String>? entryId,
    Expression<int>? appliedAmountEntryCurrency,
    Expression<int>? appliedAmountTmt,
    Expression<int>? appliedAmountUsd,
    Expression<double>? appliedRate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paymentId != null) 'payment_id': paymentId,
      if (entryId != null) 'entry_id': entryId,
      if (appliedAmountEntryCurrency != null)
        'applied_amount_entry_currency': appliedAmountEntryCurrency,
      if (appliedAmountTmt != null) 'applied_amount_tmt': appliedAmountTmt,
      if (appliedAmountUsd != null) 'applied_amount_usd': appliedAmountUsd,
      if (appliedRate != null) 'applied_rate': appliedRate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentAllocationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? paymentId,
      Value<String>? entryId,
      Value<int>? appliedAmountEntryCurrency,
      Value<int>? appliedAmountTmt,
      Value<int>? appliedAmountUsd,
      Value<double>? appliedRate,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PaymentAllocationsCompanion(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      entryId: entryId ?? this.entryId,
      appliedAmountEntryCurrency:
          appliedAmountEntryCurrency ?? this.appliedAmountEntryCurrency,
      appliedAmountTmt: appliedAmountTmt ?? this.appliedAmountTmt,
      appliedAmountUsd: appliedAmountUsd ?? this.appliedAmountUsd,
      appliedRate: appliedRate ?? this.appliedRate,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (appliedAmountEntryCurrency.present) {
      map['applied_amount_entry_currency'] =
          Variable<int>(appliedAmountEntryCurrency.value);
    }
    if (appliedAmountTmt.present) {
      map['applied_amount_tmt'] = Variable<int>(appliedAmountTmt.value);
    }
    if (appliedAmountUsd.present) {
      map['applied_amount_usd'] = Variable<int>(appliedAmountUsd.value);
    }
    if (appliedRate.present) {
      map['applied_rate'] = Variable<double>(appliedRate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentAllocationsCompanion(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('entryId: $entryId, ')
          ..write('appliedAmountEntryCurrency: $appliedAmountEntryCurrency, ')
          ..write('appliedAmountTmt: $appliedAmountTmt, ')
          ..write('appliedAmountUsd: $appliedAmountUsd, ')
          ..write('appliedRate: $appliedRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CreditBalancesTable extends CreditBalances
    with TableInfo<$CreditBalancesTable, CreditBalanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts (id)'));
  static const VerificationMeta _sourcePaymentIdMeta =
      const VerificationMeta('sourcePaymentId');
  @override
  late final GeneratedColumn<String> sourcePaymentId = GeneratedColumn<String>(
      'source_payment_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES payments (id)'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _originalAmountMeta =
      const VerificationMeta('originalAmount');
  @override
  late final GeneratedColumn<int> originalAmount = GeneratedColumn<int>(
      'original_amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _remainingAmountMeta =
      const VerificationMeta('remainingAmount');
  @override
  late final GeneratedColumn<int> remainingAmount = GeneratedColumn<int>(
      'remaining_amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountTmtMeta =
      const VerificationMeta('amountTmt');
  @override
  late final GeneratedColumn<int> amountTmt = GeneratedColumn<int>(
      'amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountUsdMeta =
      const VerificationMeta('amountUsd');
  @override
  late final GeneratedColumn<int> amountUsd = GeneratedColumn<int>(
      'amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _creditTypeMeta =
      const VerificationMeta('creditType');
  @override
  late final GeneratedColumn<String> creditType = GeneratedColumn<String>(
      'credit_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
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
        contactId,
        sourcePaymentId,
        currency,
        rate,
        originalAmount,
        remainingAmount,
        amountTmt,
        amountUsd,
        creditType,
        status,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_balances';
  @override
  VerificationContext validateIntegrity(Insertable<CreditBalanceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    } else if (isInserting) {
      context.missing(_contactIdMeta);
    }
    if (data.containsKey('source_payment_id')) {
      context.handle(
          _sourcePaymentIdMeta,
          sourcePaymentId.isAcceptableOrUnknown(
              data['source_payment_id']!, _sourcePaymentIdMeta));
    } else if (isInserting) {
      context.missing(_sourcePaymentIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('original_amount')) {
      context.handle(
          _originalAmountMeta,
          originalAmount.isAcceptableOrUnknown(
              data['original_amount']!, _originalAmountMeta));
    } else if (isInserting) {
      context.missing(_originalAmountMeta);
    }
    if (data.containsKey('remaining_amount')) {
      context.handle(
          _remainingAmountMeta,
          remainingAmount.isAcceptableOrUnknown(
              data['remaining_amount']!, _remainingAmountMeta));
    } else if (isInserting) {
      context.missing(_remainingAmountMeta);
    }
    if (data.containsKey('amount_tmt')) {
      context.handle(_amountTmtMeta,
          amountTmt.isAcceptableOrUnknown(data['amount_tmt']!, _amountTmtMeta));
    } else if (isInserting) {
      context.missing(_amountTmtMeta);
    }
    if (data.containsKey('amount_usd')) {
      context.handle(_amountUsdMeta,
          amountUsd.isAcceptableOrUnknown(data['amount_usd']!, _amountUsdMeta));
    } else if (isInserting) {
      context.missing(_amountUsdMeta);
    }
    if (data.containsKey('credit_type')) {
      context.handle(
          _creditTypeMeta,
          creditType.isAcceptableOrUnknown(
              data['credit_type']!, _creditTypeMeta));
    } else if (isInserting) {
      context.missing(_creditTypeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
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
  CreditBalanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditBalanceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id'])!,
      sourcePaymentId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}source_payment_id'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      originalAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}original_amount'])!,
      remainingAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}remaining_amount'])!,
      amountTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_tmt'])!,
      amountUsd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_usd'])!,
      creditType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}credit_type'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CreditBalancesTable createAlias(String alias) {
    return $CreditBalancesTable(attachedDatabase, alias);
  }
}

class CreditBalanceRow extends DataClass
    implements Insertable<CreditBalanceRow> {
  final String id;
  final String contactId;
  final String sourcePaymentId;
  final String currency;
  final double rate;
  final int originalAmount;
  final int remainingAmount;
  final int amountTmt;
  final int amountUsd;
  final String creditType;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CreditBalanceRow(
      {required this.id,
      required this.contactId,
      required this.sourcePaymentId,
      required this.currency,
      required this.rate,
      required this.originalAmount,
      required this.remainingAmount,
      required this.amountTmt,
      required this.amountUsd,
      required this.creditType,
      required this.status,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contact_id'] = Variable<String>(contactId);
    map['source_payment_id'] = Variable<String>(sourcePaymentId);
    map['currency'] = Variable<String>(currency);
    map['rate'] = Variable<double>(rate);
    map['original_amount'] = Variable<int>(originalAmount);
    map['remaining_amount'] = Variable<int>(remainingAmount);
    map['amount_tmt'] = Variable<int>(amountTmt);
    map['amount_usd'] = Variable<int>(amountUsd);
    map['credit_type'] = Variable<String>(creditType);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CreditBalancesCompanion toCompanion(bool nullToAbsent) {
    return CreditBalancesCompanion(
      id: Value(id),
      contactId: Value(contactId),
      sourcePaymentId: Value(sourcePaymentId),
      currency: Value(currency),
      rate: Value(rate),
      originalAmount: Value(originalAmount),
      remainingAmount: Value(remainingAmount),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      creditType: Value(creditType),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CreditBalanceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditBalanceRow(
      id: serializer.fromJson<String>(json['id']),
      contactId: serializer.fromJson<String>(json['contactId']),
      sourcePaymentId: serializer.fromJson<String>(json['sourcePaymentId']),
      currency: serializer.fromJson<String>(json['currency']),
      rate: serializer.fromJson<double>(json['rate']),
      originalAmount: serializer.fromJson<int>(json['originalAmount']),
      remainingAmount: serializer.fromJson<int>(json['remainingAmount']),
      amountTmt: serializer.fromJson<int>(json['amountTmt']),
      amountUsd: serializer.fromJson<int>(json['amountUsd']),
      creditType: serializer.fromJson<String>(json['creditType']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contactId': serializer.toJson<String>(contactId),
      'sourcePaymentId': serializer.toJson<String>(sourcePaymentId),
      'currency': serializer.toJson<String>(currency),
      'rate': serializer.toJson<double>(rate),
      'originalAmount': serializer.toJson<int>(originalAmount),
      'remainingAmount': serializer.toJson<int>(remainingAmount),
      'amountTmt': serializer.toJson<int>(amountTmt),
      'amountUsd': serializer.toJson<int>(amountUsd),
      'creditType': serializer.toJson<String>(creditType),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CreditBalanceRow copyWith(
          {String? id,
          String? contactId,
          String? sourcePaymentId,
          String? currency,
          double? rate,
          int? originalAmount,
          int? remainingAmount,
          int? amountTmt,
          int? amountUsd,
          String? creditType,
          String? status,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      CreditBalanceRow(
        id: id ?? this.id,
        contactId: contactId ?? this.contactId,
        sourcePaymentId: sourcePaymentId ?? this.sourcePaymentId,
        currency: currency ?? this.currency,
        rate: rate ?? this.rate,
        originalAmount: originalAmount ?? this.originalAmount,
        remainingAmount: remainingAmount ?? this.remainingAmount,
        amountTmt: amountTmt ?? this.amountTmt,
        amountUsd: amountUsd ?? this.amountUsd,
        creditType: creditType ?? this.creditType,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CreditBalanceRow copyWithCompanion(CreditBalancesCompanion data) {
    return CreditBalanceRow(
      id: data.id.present ? data.id.value : this.id,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      sourcePaymentId: data.sourcePaymentId.present
          ? data.sourcePaymentId.value
          : this.sourcePaymentId,
      currency: data.currency.present ? data.currency.value : this.currency,
      rate: data.rate.present ? data.rate.value : this.rate,
      originalAmount: data.originalAmount.present
          ? data.originalAmount.value
          : this.originalAmount,
      remainingAmount: data.remainingAmount.present
          ? data.remainingAmount.value
          : this.remainingAmount,
      amountTmt: data.amountTmt.present ? data.amountTmt.value : this.amountTmt,
      amountUsd: data.amountUsd.present ? data.amountUsd.value : this.amountUsd,
      creditType:
          data.creditType.present ? data.creditType.value : this.creditType,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditBalanceRow(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('sourcePaymentId: $sourcePaymentId, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('remainingAmount: $remainingAmount, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('creditType: $creditType, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      contactId,
      sourcePaymentId,
      currency,
      rate,
      originalAmount,
      remainingAmount,
      amountTmt,
      amountUsd,
      creditType,
      status,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditBalanceRow &&
          other.id == this.id &&
          other.contactId == this.contactId &&
          other.sourcePaymentId == this.sourcePaymentId &&
          other.currency == this.currency &&
          other.rate == this.rate &&
          other.originalAmount == this.originalAmount &&
          other.remainingAmount == this.remainingAmount &&
          other.amountTmt == this.amountTmt &&
          other.amountUsd == this.amountUsd &&
          other.creditType == this.creditType &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CreditBalancesCompanion extends UpdateCompanion<CreditBalanceRow> {
  final Value<String> id;
  final Value<String> contactId;
  final Value<String> sourcePaymentId;
  final Value<String> currency;
  final Value<double> rate;
  final Value<int> originalAmount;
  final Value<int> remainingAmount;
  final Value<int> amountTmt;
  final Value<int> amountUsd;
  final Value<String> creditType;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CreditBalancesCompanion({
    this.id = const Value.absent(),
    this.contactId = const Value.absent(),
    this.sourcePaymentId = const Value.absent(),
    this.currency = const Value.absent(),
    this.rate = const Value.absent(),
    this.originalAmount = const Value.absent(),
    this.remainingAmount = const Value.absent(),
    this.amountTmt = const Value.absent(),
    this.amountUsd = const Value.absent(),
    this.creditType = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CreditBalancesCompanion.insert({
    required String id,
    required String contactId,
    required String sourcePaymentId,
    required String currency,
    required double rate,
    required int originalAmount,
    required int remainingAmount,
    required int amountTmt,
    required int amountUsd,
    required String creditType,
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        contactId = Value(contactId),
        sourcePaymentId = Value(sourcePaymentId),
        currency = Value(currency),
        rate = Value(rate),
        originalAmount = Value(originalAmount),
        remainingAmount = Value(remainingAmount),
        amountTmt = Value(amountTmt),
        amountUsd = Value(amountUsd),
        creditType = Value(creditType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CreditBalanceRow> custom({
    Expression<String>? id,
    Expression<String>? contactId,
    Expression<String>? sourcePaymentId,
    Expression<String>? currency,
    Expression<double>? rate,
    Expression<int>? originalAmount,
    Expression<int>? remainingAmount,
    Expression<int>? amountTmt,
    Expression<int>? amountUsd,
    Expression<String>? creditType,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contactId != null) 'contact_id': contactId,
      if (sourcePaymentId != null) 'source_payment_id': sourcePaymentId,
      if (currency != null) 'currency': currency,
      if (rate != null) 'rate': rate,
      if (originalAmount != null) 'original_amount': originalAmount,
      if (remainingAmount != null) 'remaining_amount': remainingAmount,
      if (amountTmt != null) 'amount_tmt': amountTmt,
      if (amountUsd != null) 'amount_usd': amountUsd,
      if (creditType != null) 'credit_type': creditType,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CreditBalancesCompanion copyWith(
      {Value<String>? id,
      Value<String>? contactId,
      Value<String>? sourcePaymentId,
      Value<String>? currency,
      Value<double>? rate,
      Value<int>? originalAmount,
      Value<int>? remainingAmount,
      Value<int>? amountTmt,
      Value<int>? amountUsd,
      Value<String>? creditType,
      Value<String>? status,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return CreditBalancesCompanion(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      sourcePaymentId: sourcePaymentId ?? this.sourcePaymentId,
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      originalAmount: originalAmount ?? this.originalAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      amountTmt: amountTmt ?? this.amountTmt,
      amountUsd: amountUsd ?? this.amountUsd,
      creditType: creditType ?? this.creditType,
      status: status ?? this.status,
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
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (sourcePaymentId.present) {
      map['source_payment_id'] = Variable<String>(sourcePaymentId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (originalAmount.present) {
      map['original_amount'] = Variable<int>(originalAmount.value);
    }
    if (remainingAmount.present) {
      map['remaining_amount'] = Variable<int>(remainingAmount.value);
    }
    if (amountTmt.present) {
      map['amount_tmt'] = Variable<int>(amountTmt.value);
    }
    if (amountUsd.present) {
      map['amount_usd'] = Variable<int>(amountUsd.value);
    }
    if (creditType.present) {
      map['credit_type'] = Variable<String>(creditType.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('CreditBalancesCompanion(')
          ..write('id: $id, ')
          ..write('contactId: $contactId, ')
          ..write('sourcePaymentId: $sourcePaymentId, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('originalAmount: $originalAmount, ')
          ..write('remainingAmount: $remainingAmount, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('creditType: $creditType, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _displayCurrencyMeta =
      const VerificationMeta('displayCurrency');
  @override
  late final GeneratedColumn<String> displayCurrency = GeneratedColumn<String>(
      'display_currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('TMT'));
  static const VerificationMeta _defaultCurrencyMeta =
      const VerificationMeta('defaultCurrency');
  @override
  late final GeneratedColumn<String> defaultCurrency = GeneratedColumn<String>(
      'default_currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('TMT'));
  static const VerificationMeta _defaultRateMeta =
      const VerificationMeta('defaultRate');
  @override
  late final GeneratedColumn<double> defaultRate = GeneratedColumn<double>(
      'default_rate', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(20.0));
  static const VerificationMeta _pinEnabledMeta =
      const VerificationMeta('pinEnabled');
  @override
  late final GeneratedColumn<bool> pinEnabled = GeneratedColumn<bool>(
      'pin_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pin_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _pinHashMeta =
      const VerificationMeta('pinHash');
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
      'pin_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _autoApplyCreditBalanceMeta =
      const VerificationMeta('autoApplyCreditBalance');
  @override
  late final GeneratedColumn<bool> autoApplyCreditBalance =
      GeneratedColumn<bool>('auto_apply_credit_balance', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("auto_apply_credit_balance" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _languageMeta =
      const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
      'language', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('tk'));
  static const VerificationMeta _cloudEnabledMeta =
      const VerificationMeta('cloudEnabled');
  @override
  late final GeneratedColumn<bool> cloudEnabled = GeneratedColumn<bool>(
      'cloud_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("cloud_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _expensesEnabledMeta =
      const VerificationMeta('expensesEnabled');
  @override
  late final GeneratedColumn<bool> expensesEnabled = GeneratedColumn<bool>(
      'expenses_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("expenses_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _userNameMeta =
      const VerificationMeta('userName');
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
      'user_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kassaEnabledMeta =
      const VerificationMeta('kassaEnabled');
  @override
  late final GeneratedColumn<bool> kassaEnabled = GeneratedColumn<bool>(
      'kassa_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("kassa_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _openingCashTmtMeta =
      const VerificationMeta('openingCashTmt');
  @override
  late final GeneratedColumn<int> openingCashTmt = GeneratedColumn<int>(
      'opening_cash_tmt', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        displayCurrency,
        defaultCurrency,
        defaultRate,
        pinEnabled,
        pinHash,
        autoApplyCreditBalance,
        language,
        cloudEnabled,
        expensesEnabled,
        userName,
        kassaEnabled,
        openingCashTmt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSettingsRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_currency')) {
      context.handle(
          _displayCurrencyMeta,
          displayCurrency.isAcceptableOrUnknown(
              data['display_currency']!, _displayCurrencyMeta));
    }
    if (data.containsKey('default_currency')) {
      context.handle(
          _defaultCurrencyMeta,
          defaultCurrency.isAcceptableOrUnknown(
              data['default_currency']!, _defaultCurrencyMeta));
    }
    if (data.containsKey('default_rate')) {
      context.handle(
          _defaultRateMeta,
          defaultRate.isAcceptableOrUnknown(
              data['default_rate']!, _defaultRateMeta));
    }
    if (data.containsKey('pin_enabled')) {
      context.handle(
          _pinEnabledMeta,
          pinEnabled.isAcceptableOrUnknown(
              data['pin_enabled']!, _pinEnabledMeta));
    }
    if (data.containsKey('pin_hash')) {
      context.handle(_pinHashMeta,
          pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta));
    }
    if (data.containsKey('auto_apply_credit_balance')) {
      context.handle(
          _autoApplyCreditBalanceMeta,
          autoApplyCreditBalance.isAcceptableOrUnknown(
              data['auto_apply_credit_balance']!, _autoApplyCreditBalanceMeta));
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta,
          language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    }
    if (data.containsKey('cloud_enabled')) {
      context.handle(
          _cloudEnabledMeta,
          cloudEnabled.isAcceptableOrUnknown(
              data['cloud_enabled']!, _cloudEnabledMeta));
    }
    if (data.containsKey('expenses_enabled')) {
      context.handle(
          _expensesEnabledMeta,
          expensesEnabled.isAcceptableOrUnknown(
              data['expenses_enabled']!, _expensesEnabledMeta));
    }
    if (data.containsKey('user_name')) {
      context.handle(_userNameMeta,
          userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta));
    }
    if (data.containsKey('kassa_enabled')) {
      context.handle(
          _kassaEnabledMeta,
          kassaEnabled.isAcceptableOrUnknown(
              data['kassa_enabled']!, _kassaEnabledMeta));
    }
    if (data.containsKey('opening_cash_tmt')) {
      context.handle(
          _openingCashTmtMeta,
          openingCashTmt.isAcceptableOrUnknown(
              data['opening_cash_tmt']!, _openingCashTmtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      displayCurrency: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}display_currency'])!,
      defaultCurrency: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}default_currency'])!,
      defaultRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}default_rate'])!,
      pinEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pin_enabled'])!,
      pinHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pin_hash']),
      autoApplyCreditBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}auto_apply_credit_balance'])!,
      language: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      cloudEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cloud_enabled'])!,
      expensesEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}expenses_enabled'])!,
      userName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_name']),
      kassaEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}kassa_enabled'])!,
      openingCashTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}opening_cash_tmt'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String displayCurrency;
  final String defaultCurrency;
  final double defaultRate;
  final bool pinEnabled;
  final String? pinHash;
  final bool autoApplyCreditBalance;
  final String language;
  final bool cloudEnabled;
  final bool expensesEnabled;
  final String? userName;
  final bool kassaEnabled;
  final int openingCashTmt;
  const AppSettingsRow(
      {required this.id,
      required this.displayCurrency,
      required this.defaultCurrency,
      required this.defaultRate,
      required this.pinEnabled,
      this.pinHash,
      required this.autoApplyCreditBalance,
      required this.language,
      required this.cloudEnabled,
      required this.expensesEnabled,
      this.userName,
      required this.kassaEnabled,
      required this.openingCashTmt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_currency'] = Variable<String>(displayCurrency);
    map['default_currency'] = Variable<String>(defaultCurrency);
    map['default_rate'] = Variable<double>(defaultRate);
    map['pin_enabled'] = Variable<bool>(pinEnabled);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    map['auto_apply_credit_balance'] = Variable<bool>(autoApplyCreditBalance);
    map['language'] = Variable<String>(language);
    map['cloud_enabled'] = Variable<bool>(cloudEnabled);
    map['expenses_enabled'] = Variable<bool>(expensesEnabled);
    if (!nullToAbsent || userName != null) {
      map['user_name'] = Variable<String>(userName);
    }
    map['kassa_enabled'] = Variable<bool>(kassaEnabled);
    map['opening_cash_tmt'] = Variable<int>(openingCashTmt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      displayCurrency: Value(displayCurrency),
      defaultCurrency: Value(defaultCurrency),
      defaultRate: Value(defaultRate),
      pinEnabled: Value(pinEnabled),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      autoApplyCreditBalance: Value(autoApplyCreditBalance),
      language: Value(language),
      cloudEnabled: Value(cloudEnabled),
      expensesEnabled: Value(expensesEnabled),
      userName: userName == null && nullToAbsent
          ? const Value.absent()
          : Value(userName),
      kassaEnabled: Value(kassaEnabled),
      openingCashTmt: Value(openingCashTmt),
    );
  }

  factory AppSettingsRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      displayCurrency: serializer.fromJson<String>(json['displayCurrency']),
      defaultCurrency: serializer.fromJson<String>(json['defaultCurrency']),
      defaultRate: serializer.fromJson<double>(json['defaultRate']),
      pinEnabled: serializer.fromJson<bool>(json['pinEnabled']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      autoApplyCreditBalance:
          serializer.fromJson<bool>(json['autoApplyCreditBalance']),
      language: serializer.fromJson<String>(json['language']),
      cloudEnabled: serializer.fromJson<bool>(json['cloudEnabled']),
      expensesEnabled: serializer.fromJson<bool>(json['expensesEnabled']),
      userName: serializer.fromJson<String?>(json['userName']),
      kassaEnabled: serializer.fromJson<bool>(json['kassaEnabled']),
      openingCashTmt: serializer.fromJson<int>(json['openingCashTmt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayCurrency': serializer.toJson<String>(displayCurrency),
      'defaultCurrency': serializer.toJson<String>(defaultCurrency),
      'defaultRate': serializer.toJson<double>(defaultRate),
      'pinEnabled': serializer.toJson<bool>(pinEnabled),
      'pinHash': serializer.toJson<String?>(pinHash),
      'autoApplyCreditBalance': serializer.toJson<bool>(autoApplyCreditBalance),
      'language': serializer.toJson<String>(language),
      'cloudEnabled': serializer.toJson<bool>(cloudEnabled),
      'expensesEnabled': serializer.toJson<bool>(expensesEnabled),
      'userName': serializer.toJson<String?>(userName),
      'kassaEnabled': serializer.toJson<bool>(kassaEnabled),
      'openingCashTmt': serializer.toJson<int>(openingCashTmt),
    };
  }

  AppSettingsRow copyWith(
          {int? id,
          String? displayCurrency,
          String? defaultCurrency,
          double? defaultRate,
          bool? pinEnabled,
          Value<String?> pinHash = const Value.absent(),
          bool? autoApplyCreditBalance,
          String? language,
          bool? cloudEnabled,
          bool? expensesEnabled,
          Value<String?> userName = const Value.absent(),
          bool? kassaEnabled,
          int? openingCashTmt}) =>
      AppSettingsRow(
        id: id ?? this.id,
        displayCurrency: displayCurrency ?? this.displayCurrency,
        defaultCurrency: defaultCurrency ?? this.defaultCurrency,
        defaultRate: defaultRate ?? this.defaultRate,
        pinEnabled: pinEnabled ?? this.pinEnabled,
        pinHash: pinHash.present ? pinHash.value : this.pinHash,
        autoApplyCreditBalance:
            autoApplyCreditBalance ?? this.autoApplyCreditBalance,
        language: language ?? this.language,
        cloudEnabled: cloudEnabled ?? this.cloudEnabled,
        expensesEnabled: expensesEnabled ?? this.expensesEnabled,
        userName: userName.present ? userName.value : this.userName,
        kassaEnabled: kassaEnabled ?? this.kassaEnabled,
        openingCashTmt: openingCashTmt ?? this.openingCashTmt,
      );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      displayCurrency: data.displayCurrency.present
          ? data.displayCurrency.value
          : this.displayCurrency,
      defaultCurrency: data.defaultCurrency.present
          ? data.defaultCurrency.value
          : this.defaultCurrency,
      defaultRate:
          data.defaultRate.present ? data.defaultRate.value : this.defaultRate,
      pinEnabled:
          data.pinEnabled.present ? data.pinEnabled.value : this.pinEnabled,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      autoApplyCreditBalance: data.autoApplyCreditBalance.present
          ? data.autoApplyCreditBalance.value
          : this.autoApplyCreditBalance,
      language: data.language.present ? data.language.value : this.language,
      cloudEnabled: data.cloudEnabled.present
          ? data.cloudEnabled.value
          : this.cloudEnabled,
      expensesEnabled: data.expensesEnabled.present
          ? data.expensesEnabled.value
          : this.expensesEnabled,
      userName: data.userName.present ? data.userName.value : this.userName,
      kassaEnabled: data.kassaEnabled.present
          ? data.kassaEnabled.value
          : this.kassaEnabled,
      openingCashTmt: data.openingCashTmt.present
          ? data.openingCashTmt.value
          : this.openingCashTmt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('defaultCurrency: $defaultCurrency, ')
          ..write('defaultRate: $defaultRate, ')
          ..write('pinEnabled: $pinEnabled, ')
          ..write('pinHash: $pinHash, ')
          ..write('autoApplyCreditBalance: $autoApplyCreditBalance, ')
          ..write('language: $language, ')
          ..write('cloudEnabled: $cloudEnabled, ')
          ..write('expensesEnabled: $expensesEnabled, ')
          ..write('userName: $userName, ')
          ..write('kassaEnabled: $kassaEnabled, ')
          ..write('openingCashTmt: $openingCashTmt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      displayCurrency,
      defaultCurrency,
      defaultRate,
      pinEnabled,
      pinHash,
      autoApplyCreditBalance,
      language,
      cloudEnabled,
      expensesEnabled,
      userName,
      kassaEnabled,
      openingCashTmt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.displayCurrency == this.displayCurrency &&
          other.defaultCurrency == this.defaultCurrency &&
          other.defaultRate == this.defaultRate &&
          other.pinEnabled == this.pinEnabled &&
          other.pinHash == this.pinHash &&
          other.autoApplyCreditBalance == this.autoApplyCreditBalance &&
          other.language == this.language &&
          other.cloudEnabled == this.cloudEnabled &&
          other.expensesEnabled == this.expensesEnabled &&
          other.userName == this.userName &&
          other.kassaEnabled == this.kassaEnabled &&
          other.openingCashTmt == this.openingCashTmt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> displayCurrency;
  final Value<String> defaultCurrency;
  final Value<double> defaultRate;
  final Value<bool> pinEnabled;
  final Value<String?> pinHash;
  final Value<bool> autoApplyCreditBalance;
  final Value<String> language;
  final Value<bool> cloudEnabled;
  final Value<bool> expensesEnabled;
  final Value<String?> userName;
  final Value<bool> kassaEnabled;
  final Value<int> openingCashTmt;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.displayCurrency = const Value.absent(),
    this.defaultCurrency = const Value.absent(),
    this.defaultRate = const Value.absent(),
    this.pinEnabled = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.autoApplyCreditBalance = const Value.absent(),
    this.language = const Value.absent(),
    this.cloudEnabled = const Value.absent(),
    this.expensesEnabled = const Value.absent(),
    this.userName = const Value.absent(),
    this.kassaEnabled = const Value.absent(),
    this.openingCashTmt = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.displayCurrency = const Value.absent(),
    this.defaultCurrency = const Value.absent(),
    this.defaultRate = const Value.absent(),
    this.pinEnabled = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.autoApplyCreditBalance = const Value.absent(),
    this.language = const Value.absent(),
    this.cloudEnabled = const Value.absent(),
    this.expensesEnabled = const Value.absent(),
    this.userName = const Value.absent(),
    this.kassaEnabled = const Value.absent(),
    this.openingCashTmt = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? displayCurrency,
    Expression<String>? defaultCurrency,
    Expression<double>? defaultRate,
    Expression<bool>? pinEnabled,
    Expression<String>? pinHash,
    Expression<bool>? autoApplyCreditBalance,
    Expression<String>? language,
    Expression<bool>? cloudEnabled,
    Expression<bool>? expensesEnabled,
    Expression<String>? userName,
    Expression<bool>? kassaEnabled,
    Expression<int>? openingCashTmt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayCurrency != null) 'display_currency': displayCurrency,
      if (defaultCurrency != null) 'default_currency': defaultCurrency,
      if (defaultRate != null) 'default_rate': defaultRate,
      if (pinEnabled != null) 'pin_enabled': pinEnabled,
      if (pinHash != null) 'pin_hash': pinHash,
      if (autoApplyCreditBalance != null)
        'auto_apply_credit_balance': autoApplyCreditBalance,
      if (language != null) 'language': language,
      if (cloudEnabled != null) 'cloud_enabled': cloudEnabled,
      if (expensesEnabled != null) 'expenses_enabled': expensesEnabled,
      if (userName != null) 'user_name': userName,
      if (kassaEnabled != null) 'kassa_enabled': kassaEnabled,
      if (openingCashTmt != null) 'opening_cash_tmt': openingCashTmt,
    });
  }

  AppSettingsCompanion copyWith(
      {Value<int>? id,
      Value<String>? displayCurrency,
      Value<String>? defaultCurrency,
      Value<double>? defaultRate,
      Value<bool>? pinEnabled,
      Value<String?>? pinHash,
      Value<bool>? autoApplyCreditBalance,
      Value<String>? language,
      Value<bool>? cloudEnabled,
      Value<bool>? expensesEnabled,
      Value<String?>? userName,
      Value<bool>? kassaEnabled,
      Value<int>? openingCashTmt}) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      defaultRate: defaultRate ?? this.defaultRate,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinHash: pinHash ?? this.pinHash,
      autoApplyCreditBalance:
          autoApplyCreditBalance ?? this.autoApplyCreditBalance,
      language: language ?? this.language,
      cloudEnabled: cloudEnabled ?? this.cloudEnabled,
      expensesEnabled: expensesEnabled ?? this.expensesEnabled,
      userName: userName ?? this.userName,
      kassaEnabled: kassaEnabled ?? this.kassaEnabled,
      openingCashTmt: openingCashTmt ?? this.openingCashTmt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayCurrency.present) {
      map['display_currency'] = Variable<String>(displayCurrency.value);
    }
    if (defaultCurrency.present) {
      map['default_currency'] = Variable<String>(defaultCurrency.value);
    }
    if (defaultRate.present) {
      map['default_rate'] = Variable<double>(defaultRate.value);
    }
    if (pinEnabled.present) {
      map['pin_enabled'] = Variable<bool>(pinEnabled.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (autoApplyCreditBalance.present) {
      map['auto_apply_credit_balance'] =
          Variable<bool>(autoApplyCreditBalance.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (cloudEnabled.present) {
      map['cloud_enabled'] = Variable<bool>(cloudEnabled.value);
    }
    if (expensesEnabled.present) {
      map['expenses_enabled'] = Variable<bool>(expensesEnabled.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (kassaEnabled.present) {
      map['kassa_enabled'] = Variable<bool>(kassaEnabled.value);
    }
    if (openingCashTmt.present) {
      map['opening_cash_tmt'] = Variable<int>(openingCashTmt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('displayCurrency: $displayCurrency, ')
          ..write('defaultCurrency: $defaultCurrency, ')
          ..write('defaultRate: $defaultRate, ')
          ..write('pinEnabled: $pinEnabled, ')
          ..write('pinHash: $pinHash, ')
          ..write('autoApplyCreditBalance: $autoApplyCreditBalance, ')
          ..write('language: $language, ')
          ..write('cloudEnabled: $cloudEnabled, ')
          ..write('expensesEnabled: $expensesEnabled, ')
          ..write('userName: $userName, ')
          ..write('kassaEnabled: $kassaEnabled, ')
          ..write('openingCashTmt: $openingCashTmt')
          ..write(')'))
        .toString();
  }
}

class $LicenseStateTable extends LicenseState
    with TableInfo<$LicenseStateTable, LicenseStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LicenseStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _manualEnabledMeta =
      const VerificationMeta('manualEnabled');
  @override
  late final GeneratedColumn<bool> manualEnabled = GeneratedColumn<bool>(
      'manual_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("manual_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _voiceEnabledMeta =
      const VerificationMeta('voiceEnabled');
  @override
  late final GeneratedColumn<bool> voiceEnabled = GeneratedColumn<bool>(
      'voice_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("voice_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastVerifiedAtMeta =
      const VerificationMeta('lastVerifiedAt');
  @override
  late final GeneratedColumn<DateTime> lastVerifiedAt =
      GeneratedColumn<DateTime>('last_verified_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tokenHashMeta =
      const VerificationMeta('tokenHash');
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
      'token_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        manualEnabled,
        voiceEnabled,
        expiresAt,
        lastVerifiedAt,
        deviceId,
        tokenHash
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'license_state';
  @override
  VerificationContext validateIntegrity(Insertable<LicenseStateRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('manual_enabled')) {
      context.handle(
          _manualEnabledMeta,
          manualEnabled.isAcceptableOrUnknown(
              data['manual_enabled']!, _manualEnabledMeta));
    }
    if (data.containsKey('voice_enabled')) {
      context.handle(
          _voiceEnabledMeta,
          voiceEnabled.isAcceptableOrUnknown(
              data['voice_enabled']!, _voiceEnabledMeta));
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('last_verified_at')) {
      context.handle(
          _lastVerifiedAtMeta,
          lastVerifiedAt.isAcceptableOrUnknown(
              data['last_verified_at']!, _lastVerifiedAtMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    }
    if (data.containsKey('token_hash')) {
      context.handle(_tokenHashMeta,
          tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LicenseStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LicenseStateRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      manualEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}manual_enabled'])!,
      voiceEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}voice_enabled'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
      lastVerifiedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_verified_at']),
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id']),
      tokenHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}token_hash']),
    );
  }

  @override
  $LicenseStateTable createAlias(String alias) {
    return $LicenseStateTable(attachedDatabase, alias);
  }
}

class LicenseStateRow extends DataClass implements Insertable<LicenseStateRow> {
  final int id;
  final bool manualEnabled;
  final bool voiceEnabled;
  final DateTime? expiresAt;
  final DateTime? lastVerifiedAt;
  final String? deviceId;
  final String? tokenHash;
  const LicenseStateRow(
      {required this.id,
      required this.manualEnabled,
      required this.voiceEnabled,
      this.expiresAt,
      this.lastVerifiedAt,
      this.deviceId,
      this.tokenHash});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['manual_enabled'] = Variable<bool>(manualEnabled);
    map['voice_enabled'] = Variable<bool>(voiceEnabled);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    if (!nullToAbsent || lastVerifiedAt != null) {
      map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt);
    }
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || tokenHash != null) {
      map['token_hash'] = Variable<String>(tokenHash);
    }
    return map;
  }

  LicenseStateCompanion toCompanion(bool nullToAbsent) {
    return LicenseStateCompanion(
      id: Value(id),
      manualEnabled: Value(manualEnabled),
      voiceEnabled: Value(voiceEnabled),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      lastVerifiedAt: lastVerifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastVerifiedAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      tokenHash: tokenHash == null && nullToAbsent
          ? const Value.absent()
          : Value(tokenHash),
    );
  }

  factory LicenseStateRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LicenseStateRow(
      id: serializer.fromJson<int>(json['id']),
      manualEnabled: serializer.fromJson<bool>(json['manualEnabled']),
      voiceEnabled: serializer.fromJson<bool>(json['voiceEnabled']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      lastVerifiedAt: serializer.fromJson<DateTime?>(json['lastVerifiedAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      tokenHash: serializer.fromJson<String?>(json['tokenHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'manualEnabled': serializer.toJson<bool>(manualEnabled),
      'voiceEnabled': serializer.toJson<bool>(voiceEnabled),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'lastVerifiedAt': serializer.toJson<DateTime?>(lastVerifiedAt),
      'deviceId': serializer.toJson<String?>(deviceId),
      'tokenHash': serializer.toJson<String?>(tokenHash),
    };
  }

  LicenseStateRow copyWith(
          {int? id,
          bool? manualEnabled,
          bool? voiceEnabled,
          Value<DateTime?> expiresAt = const Value.absent(),
          Value<DateTime?> lastVerifiedAt = const Value.absent(),
          Value<String?> deviceId = const Value.absent(),
          Value<String?> tokenHash = const Value.absent()}) =>
      LicenseStateRow(
        id: id ?? this.id,
        manualEnabled: manualEnabled ?? this.manualEnabled,
        voiceEnabled: voiceEnabled ?? this.voiceEnabled,
        expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
        lastVerifiedAt:
            lastVerifiedAt.present ? lastVerifiedAt.value : this.lastVerifiedAt,
        deviceId: deviceId.present ? deviceId.value : this.deviceId,
        tokenHash: tokenHash.present ? tokenHash.value : this.tokenHash,
      );
  LicenseStateRow copyWithCompanion(LicenseStateCompanion data) {
    return LicenseStateRow(
      id: data.id.present ? data.id.value : this.id,
      manualEnabled: data.manualEnabled.present
          ? data.manualEnabled.value
          : this.manualEnabled,
      voiceEnabled: data.voiceEnabled.present
          ? data.voiceEnabled.value
          : this.voiceEnabled,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      lastVerifiedAt: data.lastVerifiedAt.present
          ? data.lastVerifiedAt.value
          : this.lastVerifiedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LicenseStateRow(')
          ..write('id: $id, ')
          ..write('manualEnabled: $manualEnabled, ')
          ..write('voiceEnabled: $voiceEnabled, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastVerifiedAt: $lastVerifiedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('tokenHash: $tokenHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, manualEnabled, voiceEnabled, expiresAt,
      lastVerifiedAt, deviceId, tokenHash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LicenseStateRow &&
          other.id == this.id &&
          other.manualEnabled == this.manualEnabled &&
          other.voiceEnabled == this.voiceEnabled &&
          other.expiresAt == this.expiresAt &&
          other.lastVerifiedAt == this.lastVerifiedAt &&
          other.deviceId == this.deviceId &&
          other.tokenHash == this.tokenHash);
}

class LicenseStateCompanion extends UpdateCompanion<LicenseStateRow> {
  final Value<int> id;
  final Value<bool> manualEnabled;
  final Value<bool> voiceEnabled;
  final Value<DateTime?> expiresAt;
  final Value<DateTime?> lastVerifiedAt;
  final Value<String?> deviceId;
  final Value<String?> tokenHash;
  const LicenseStateCompanion({
    this.id = const Value.absent(),
    this.manualEnabled = const Value.absent(),
    this.voiceEnabled = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastVerifiedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.tokenHash = const Value.absent(),
  });
  LicenseStateCompanion.insert({
    this.id = const Value.absent(),
    this.manualEnabled = const Value.absent(),
    this.voiceEnabled = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastVerifiedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.tokenHash = const Value.absent(),
  });
  static Insertable<LicenseStateRow> custom({
    Expression<int>? id,
    Expression<bool>? manualEnabled,
    Expression<bool>? voiceEnabled,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? lastVerifiedAt,
    Expression<String>? deviceId,
    Expression<String>? tokenHash,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (manualEnabled != null) 'manual_enabled': manualEnabled,
      if (voiceEnabled != null) 'voice_enabled': voiceEnabled,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (lastVerifiedAt != null) 'last_verified_at': lastVerifiedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (tokenHash != null) 'token_hash': tokenHash,
    });
  }

  LicenseStateCompanion copyWith(
      {Value<int>? id,
      Value<bool>? manualEnabled,
      Value<bool>? voiceEnabled,
      Value<DateTime?>? expiresAt,
      Value<DateTime?>? lastVerifiedAt,
      Value<String?>? deviceId,
      Value<String?>? tokenHash}) {
    return LicenseStateCompanion(
      id: id ?? this.id,
      manualEnabled: manualEnabled ?? this.manualEnabled,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      expiresAt: expiresAt ?? this.expiresAt,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      deviceId: deviceId ?? this.deviceId,
      tokenHash: tokenHash ?? this.tokenHash,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (manualEnabled.present) {
      map['manual_enabled'] = Variable<bool>(manualEnabled.value);
    }
    if (voiceEnabled.present) {
      map['voice_enabled'] = Variable<bool>(voiceEnabled.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (lastVerifiedAt.present) {
      map['last_verified_at'] = Variable<DateTime>(lastVerifiedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LicenseStateCompanion(')
          ..write('id: $id, ')
          ..write('manualEnabled: $manualEnabled, ')
          ..write('voiceEnabled: $voiceEnabled, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastVerifiedAt: $lastVerifiedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('tokenHash: $tokenHash')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategoriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _presetKeyMeta =
      const VerificationMeta('presetKey');
  @override
  late final GeneratedColumn<String> presetKey = GeneratedColumn<String>(
      'preset_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customNameMeta =
      const VerificationMeta('customName');
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
      'custom_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _iconKeyMeta =
      const VerificationMeta('iconKey');
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
      'icon_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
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
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        presetKey,
        customName,
        iconKey,
        sortOrder,
        isArchived,
        createdAt,
        updatedAt,
        localUpdatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExpenseCategoriesRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('preset_key')) {
      context.handle(_presetKeyMeta,
          presetKey.isAcceptableOrUnknown(data['preset_key']!, _presetKeyMeta));
    }
    if (data.containsKey('custom_name')) {
      context.handle(
          _customNameMeta,
          customName.isAcceptableOrUnknown(
              data['custom_name']!, _customNameMeta));
    }
    if (data.containsKey('icon_key')) {
      context.handle(_iconKeyMeta,
          iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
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
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoriesRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      presetKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}preset_key']),
      customName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}custom_name']),
      iconKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_key']),
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategoriesRow extends DataClass
    implements Insertable<ExpenseCategoriesRow> {
  final String id;
  final String? presetKey;
  final String? customName;
  final String? iconKey;
  final int sortOrder;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime localUpdatedAt;
  const ExpenseCategoriesRow(
      {required this.id,
      this.presetKey,
      this.customName,
      this.iconKey,
      required this.sortOrder,
      required this.isArchived,
      required this.createdAt,
      required this.updatedAt,
      required this.localUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || presetKey != null) {
      map['preset_key'] = Variable<String>(presetKey);
    }
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      presetKey: presetKey == null && nullToAbsent
          ? const Value.absent()
          : Value(presetKey),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localUpdatedAt: Value(localUpdatedAt),
    );
  }

  factory ExpenseCategoriesRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoriesRow(
      id: serializer.fromJson<String>(json['id']),
      presetKey: serializer.fromJson<String?>(json['presetKey']),
      customName: serializer.fromJson<String?>(json['customName']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'presetKey': serializer.toJson<String?>(presetKey),
      'customName': serializer.toJson<String?>(customName),
      'iconKey': serializer.toJson<String?>(iconKey),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
    };
  }

  ExpenseCategoriesRow copyWith(
          {String? id,
          Value<String?> presetKey = const Value.absent(),
          Value<String?> customName = const Value.absent(),
          Value<String?> iconKey = const Value.absent(),
          int? sortOrder,
          bool? isArchived,
          DateTime? createdAt,
          DateTime? updatedAt,
          DateTime? localUpdatedAt}) =>
      ExpenseCategoriesRow(
        id: id ?? this.id,
        presetKey: presetKey.present ? presetKey.value : this.presetKey,
        customName: customName.present ? customName.value : this.customName,
        iconKey: iconKey.present ? iconKey.value : this.iconKey,
        sortOrder: sortOrder ?? this.sortOrder,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      );
  ExpenseCategoriesRow copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategoriesRow(
      id: data.id.present ? data.id.value : this.id,
      presetKey: data.presetKey.present ? data.presetKey.value : this.presetKey,
      customName:
          data.customName.present ? data.customName.value : this.customName,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesRow(')
          ..write('id: $id, ')
          ..write('presetKey: $presetKey, ')
          ..write('customName: $customName, ')
          ..write('iconKey: $iconKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, presetKey, customName, iconKey, sortOrder,
      isArchived, createdAt, updatedAt, localUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoriesRow &&
          other.id == this.id &&
          other.presetKey == this.presetKey &&
          other.customName == this.customName &&
          other.iconKey == this.iconKey &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategoriesRow> {
  final Value<String> id;
  final Value<String?> presetKey;
  final Value<String?> customName;
  final Value<String?> iconKey;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<int> rowid;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.presetKey = const Value.absent(),
    this.customName = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    required String id,
    this.presetKey = const Value.absent(),
    this.customName = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        localUpdatedAt = Value(localUpdatedAt);
  static Insertable<ExpenseCategoriesRow> custom({
    Expression<String>? id,
    Expression<String>? presetKey,
    Expression<String>? customName,
    Expression<String>? iconKey,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (presetKey != null) 'preset_key': presetKey,
      if (customName != null) 'custom_name': customName,
      if (iconKey != null) 'icon_key': iconKey,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseCategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String?>? presetKey,
      Value<String?>? customName,
      Value<String?>? iconKey,
      Value<int>? sortOrder,
      Value<bool>? isArchived,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime>? localUpdatedAt,
      Value<int>? rowid}) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      presetKey: presetKey ?? this.presetKey,
      customName: customName ?? this.customName,
      iconKey: iconKey ?? this.iconKey,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (presetKey.present) {
      map['preset_key'] = Variable<String>(presetKey.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('presetKey: $presetKey, ')
          ..write('customName: $customName, ')
          ..write('iconKey: $iconKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpensesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES expense_categories (id)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _amountTmtMeta =
      const VerificationMeta('amountTmt');
  @override
  late final GeneratedColumn<int> amountTmt = GeneratedColumn<int>(
      'amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountUsdMeta =
      const VerificationMeta('amountUsd');
  @override
  late final GeneratedColumn<int> amountUsd = GeneratedColumn<int>(
      'amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _paidFromCashMeta =
      const VerificationMeta('paidFromCash');
  @override
  late final GeneratedColumn<bool> paidFromCash = GeneratedColumn<bool>(
      'paid_from_cash', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("paid_from_cash" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _expenseDateMeta =
      const VerificationMeta('expenseDate');
  @override
  late final GeneratedColumn<DateTime> expenseDate = GeneratedColumn<DateTime>(
      'expense_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cascadeDeletedMeta =
      const VerificationMeta('cascadeDeleted');
  @override
  late final GeneratedColumn<bool> cascadeDeleted = GeneratedColumn<bool>(
      'cascade_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("cascade_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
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
  static const VerificationMeta _localUpdatedAtMeta =
      const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>('local_updated_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        categoryId,
        amount,
        currency,
        rate,
        amountTmt,
        amountUsd,
        method,
        paidFromCash,
        expenseDate,
        note,
        isDeleted,
        deletedAt,
        cascadeDeleted,
        createdAt,
        updatedAt,
        localUpdatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(Insertable<ExpensesRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('amount_tmt')) {
      context.handle(_amountTmtMeta,
          amountTmt.isAcceptableOrUnknown(data['amount_tmt']!, _amountTmtMeta));
    } else if (isInserting) {
      context.missing(_amountTmtMeta);
    }
    if (data.containsKey('amount_usd')) {
      context.handle(_amountUsdMeta,
          amountUsd.isAcceptableOrUnknown(data['amount_usd']!, _amountUsdMeta));
    } else if (isInserting) {
      context.missing(_amountUsdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    }
    if (data.containsKey('paid_from_cash')) {
      context.handle(
          _paidFromCashMeta,
          paidFromCash.isAcceptableOrUnknown(
              data['paid_from_cash']!, _paidFromCashMeta));
    }
    if (data.containsKey('expense_date')) {
      context.handle(
          _expenseDateMeta,
          expenseDate.isAcceptableOrUnknown(
              data['expense_date']!, _expenseDateMeta));
    } else if (isInserting) {
      context.missing(_expenseDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('cascade_deleted')) {
      context.handle(
          _cascadeDeletedMeta,
          cascadeDeleted.isAcceptableOrUnknown(
              data['cascade_deleted']!, _cascadeDeletedMeta));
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
    if (data.containsKey('local_updated_at')) {
      context.handle(
          _localUpdatedAtMeta,
          localUpdatedAt.isAcceptableOrUnknown(
              data['local_updated_at']!, _localUpdatedAtMeta));
    } else if (isInserting) {
      context.missing(_localUpdatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpensesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpensesRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      amountTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_tmt'])!,
      amountUsd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_usd'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      paidFromCash: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}paid_from_cash'])!,
      expenseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expense_date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      cascadeDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cascade_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}local_updated_at'])!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpensesRow extends DataClass implements Insertable<ExpensesRow> {
  final String id;
  final String categoryId;
  final int amount;
  final String currency;
  final double rate;
  final int amountTmt;
  final int amountUsd;
  final String method;
  final bool paidFromCash;
  final DateTime expenseDate;
  final String? note;
  final bool isDeleted;
  final DateTime? deletedAt;
  final bool cascadeDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime localUpdatedAt;
  const ExpensesRow(
      {required this.id,
      required this.categoryId,
      required this.amount,
      required this.currency,
      required this.rate,
      required this.amountTmt,
      required this.amountUsd,
      required this.method,
      required this.paidFromCash,
      required this.expenseDate,
      this.note,
      required this.isDeleted,
      this.deletedAt,
      required this.cascadeDeleted,
      required this.createdAt,
      required this.updatedAt,
      required this.localUpdatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category_id'] = Variable<String>(categoryId);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    map['rate'] = Variable<double>(rate);
    map['amount_tmt'] = Variable<int>(amountTmt);
    map['amount_usd'] = Variable<int>(amountUsd);
    map['method'] = Variable<String>(method);
    map['paid_from_cash'] = Variable<bool>(paidFromCash);
    map['expense_date'] = Variable<DateTime>(expenseDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['cascade_deleted'] = Variable<bool>(cascadeDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['local_updated_at'] = Variable<DateTime>(localUpdatedAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      amount: Value(amount),
      currency: Value(currency),
      rate: Value(rate),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      method: Value(method),
      paidFromCash: Value(paidFromCash),
      expenseDate: Value(expenseDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      cascadeDeleted: Value(cascadeDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localUpdatedAt: Value(localUpdatedAt),
    );
  }

  factory ExpensesRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpensesRow(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      rate: serializer.fromJson<double>(json['rate']),
      amountTmt: serializer.fromJson<int>(json['amountTmt']),
      amountUsd: serializer.fromJson<int>(json['amountUsd']),
      method: serializer.fromJson<String>(json['method']),
      paidFromCash: serializer.fromJson<bool>(json['paidFromCash']),
      expenseDate: serializer.fromJson<DateTime>(json['expenseDate']),
      note: serializer.fromJson<String?>(json['note']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      cascadeDeleted: serializer.fromJson<bool>(json['cascadeDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime>(json['localUpdatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String>(categoryId),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'rate': serializer.toJson<double>(rate),
      'amountTmt': serializer.toJson<int>(amountTmt),
      'amountUsd': serializer.toJson<int>(amountUsd),
      'method': serializer.toJson<String>(method),
      'paidFromCash': serializer.toJson<bool>(paidFromCash),
      'expenseDate': serializer.toJson<DateTime>(expenseDate),
      'note': serializer.toJson<String?>(note),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'cascadeDeleted': serializer.toJson<bool>(cascadeDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime>(localUpdatedAt),
    };
  }

  ExpensesRow copyWith(
          {String? id,
          String? categoryId,
          int? amount,
          String? currency,
          double? rate,
          int? amountTmt,
          int? amountUsd,
          String? method,
          bool? paidFromCash,
          DateTime? expenseDate,
          Value<String?> note = const Value.absent(),
          bool? isDeleted,
          Value<DateTime?> deletedAt = const Value.absent(),
          bool? cascadeDeleted,
          DateTime? createdAt,
          DateTime? updatedAt,
          DateTime? localUpdatedAt}) =>
      ExpensesRow(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        rate: rate ?? this.rate,
        amountTmt: amountTmt ?? this.amountTmt,
        amountUsd: amountUsd ?? this.amountUsd,
        method: method ?? this.method,
        paidFromCash: paidFromCash ?? this.paidFromCash,
        expenseDate: expenseDate ?? this.expenseDate,
        note: note.present ? note.value : this.note,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      );
  ExpensesRow copyWithCompanion(ExpensesCompanion data) {
    return ExpensesRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      rate: data.rate.present ? data.rate.value : this.rate,
      amountTmt: data.amountTmt.present ? data.amountTmt.value : this.amountTmt,
      amountUsd: data.amountUsd.present ? data.amountUsd.value : this.amountUsd,
      method: data.method.present ? data.method.value : this.method,
      paidFromCash: data.paidFromCash.present
          ? data.paidFromCash.value
          : this.paidFromCash,
      expenseDate:
          data.expenseDate.present ? data.expenseDate.value : this.expenseDate,
      note: data.note.present ? data.note.value : this.note,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      cascadeDeleted: data.cascadeDeleted.present
          ? data.cascadeDeleted.value
          : this.cascadeDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('method: $method, ')
          ..write('paidFromCash: $paidFromCash, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      categoryId,
      amount,
      currency,
      rate,
      amountTmt,
      amountUsd,
      method,
      paidFromCash,
      expenseDate,
      note,
      isDeleted,
      deletedAt,
      cascadeDeleted,
      createdAt,
      updatedAt,
      localUpdatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpensesRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.rate == this.rate &&
          other.amountTmt == this.amountTmt &&
          other.amountUsd == this.amountUsd &&
          other.method == this.method &&
          other.paidFromCash == this.paidFromCash &&
          other.expenseDate == this.expenseDate &&
          other.note == this.note &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.cascadeDeleted == this.cascadeDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt);
}

class ExpensesCompanion extends UpdateCompanion<ExpensesRow> {
  final Value<String> id;
  final Value<String> categoryId;
  final Value<int> amount;
  final Value<String> currency;
  final Value<double> rate;
  final Value<int> amountTmt;
  final Value<int> amountUsd;
  final Value<String> method;
  final Value<bool> paidFromCash;
  final Value<DateTime> expenseDate;
  final Value<String?> note;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<bool> cascadeDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> localUpdatedAt;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.rate = const Value.absent(),
    this.amountTmt = const Value.absent(),
    this.amountUsd = const Value.absent(),
    this.method = const Value.absent(),
    this.paidFromCash = const Value.absent(),
    this.expenseDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required String categoryId,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    this.method = const Value.absent(),
    this.paidFromCash = const Value.absent(),
    required DateTime expenseDate,
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.cascadeDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime localUpdatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        categoryId = Value(categoryId),
        amount = Value(amount),
        currency = Value(currency),
        rate = Value(rate),
        amountTmt = Value(amountTmt),
        amountUsd = Value(amountUsd),
        expenseDate = Value(expenseDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        localUpdatedAt = Value(localUpdatedAt);
  static Insertable<ExpensesRow> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<double>? rate,
    Expression<int>? amountTmt,
    Expression<int>? amountUsd,
    Expression<String>? method,
    Expression<bool>? paidFromCash,
    Expression<DateTime>? expenseDate,
    Expression<String>? note,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<bool>? cascadeDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (rate != null) 'rate': rate,
      if (amountTmt != null) 'amount_tmt': amountTmt,
      if (amountUsd != null) 'amount_usd': amountUsd,
      if (method != null) 'method': method,
      if (paidFromCash != null) 'paid_from_cash': paidFromCash,
      if (expenseDate != null) 'expense_date': expenseDate,
      if (note != null) 'note': note,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (cascadeDeleted != null) 'cascade_deleted': cascadeDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localUpdatedAt != null) 'local_updated_at': localUpdatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith(
      {Value<String>? id,
      Value<String>? categoryId,
      Value<int>? amount,
      Value<String>? currency,
      Value<double>? rate,
      Value<int>? amountTmt,
      Value<int>? amountUsd,
      Value<String>? method,
      Value<bool>? paidFromCash,
      Value<DateTime>? expenseDate,
      Value<String?>? note,
      Value<bool>? isDeleted,
      Value<DateTime?>? deletedAt,
      Value<bool>? cascadeDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime>? localUpdatedAt,
      Value<int>? rowid}) {
    return ExpensesCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      rate: rate ?? this.rate,
      amountTmt: amountTmt ?? this.amountTmt,
      amountUsd: amountUsd ?? this.amountUsd,
      method: method ?? this.method,
      paidFromCash: paidFromCash ?? this.paidFromCash,
      expenseDate: expenseDate ?? this.expenseDate,
      note: note ?? this.note,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      cascadeDeleted: cascadeDeleted ?? this.cascadeDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (amountTmt.present) {
      map['amount_tmt'] = Variable<int>(amountTmt.value);
    }
    if (amountUsd.present) {
      map['amount_usd'] = Variable<int>(amountUsd.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paidFromCash.present) {
      map['paid_from_cash'] = Variable<bool>(paidFromCash.value);
    }
    if (expenseDate.present) {
      map['expense_date'] = Variable<DateTime>(expenseDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (cascadeDeleted.present) {
      map['cascade_deleted'] = Variable<bool>(cascadeDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['local_updated_at'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('method: $method, ')
          ..write('paidFromCash: $paidFromCash, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('cascadeDeleted: $cascadeDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashAdjustmentsTable extends CashAdjustments
    with TableInfo<$CashAdjustmentsTable, CashAdjustmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _directionMeta =
      const VerificationMeta('direction');
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
      'direction', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
      'rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _amountTmtMeta =
      const VerificationMeta('amountTmt');
  @override
  late final GeneratedColumn<int> amountTmt = GeneratedColumn<int>(
      'amount_tmt', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountUsdMeta =
      const VerificationMeta('amountUsd');
  @override
  late final GeneratedColumn<int> amountUsd = GeneratedColumn<int>(
      'amount_usd', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _adjustmentDateMeta =
      const VerificationMeta('adjustmentDate');
  @override
  late final GeneratedColumn<DateTime> adjustmentDate =
      GeneratedColumn<DateTime>('adjustment_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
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
        direction,
        rate,
        amountTmt,
        amountUsd,
        adjustmentDate,
        note,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_adjustments';
  @override
  VerificationContext validateIntegrity(Insertable<CashAdjustmentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(_directionMeta,
          direction.isAcceptableOrUnknown(data['direction']!, _directionMeta));
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
          _rateMeta, rate.isAcceptableOrUnknown(data['rate']!, _rateMeta));
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('amount_tmt')) {
      context.handle(_amountTmtMeta,
          amountTmt.isAcceptableOrUnknown(data['amount_tmt']!, _amountTmtMeta));
    } else if (isInserting) {
      context.missing(_amountTmtMeta);
    }
    if (data.containsKey('amount_usd')) {
      context.handle(_amountUsdMeta,
          amountUsd.isAcceptableOrUnknown(data['amount_usd']!, _amountUsdMeta));
    } else if (isInserting) {
      context.missing(_amountUsdMeta);
    }
    if (data.containsKey('adjustment_date')) {
      context.handle(
          _adjustmentDateMeta,
          adjustmentDate.isAcceptableOrUnknown(
              data['adjustment_date']!, _adjustmentDateMeta));
    } else if (isInserting) {
      context.missing(_adjustmentDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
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
  CashAdjustmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashAdjustmentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      direction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}direction'])!,
      rate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate'])!,
      amountTmt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_tmt'])!,
      amountUsd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_usd'])!,
      adjustmentDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}adjustment_date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CashAdjustmentsTable createAlias(String alias) {
    return $CashAdjustmentsTable(attachedDatabase, alias);
  }
}

class CashAdjustmentRow extends DataClass
    implements Insertable<CashAdjustmentRow> {
  final String id;
  final String direction;
  final double rate;
  final int amountTmt;
  final int amountUsd;
  final DateTime adjustmentDate;
  final String? note;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CashAdjustmentRow(
      {required this.id,
      required this.direction,
      required this.rate,
      required this.amountTmt,
      required this.amountUsd,
      required this.adjustmentDate,
      this.note,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['direction'] = Variable<String>(direction);
    map['rate'] = Variable<double>(rate);
    map['amount_tmt'] = Variable<int>(amountTmt);
    map['amount_usd'] = Variable<int>(amountUsd);
    map['adjustment_date'] = Variable<DateTime>(adjustmentDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CashAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return CashAdjustmentsCompanion(
      id: Value(id),
      direction: Value(direction),
      rate: Value(rate),
      amountTmt: Value(amountTmt),
      amountUsd: Value(amountUsd),
      adjustmentDate: Value(adjustmentDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CashAdjustmentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashAdjustmentRow(
      id: serializer.fromJson<String>(json['id']),
      direction: serializer.fromJson<String>(json['direction']),
      rate: serializer.fromJson<double>(json['rate']),
      amountTmt: serializer.fromJson<int>(json['amountTmt']),
      amountUsd: serializer.fromJson<int>(json['amountUsd']),
      adjustmentDate: serializer.fromJson<DateTime>(json['adjustmentDate']),
      note: serializer.fromJson<String?>(json['note']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'direction': serializer.toJson<String>(direction),
      'rate': serializer.toJson<double>(rate),
      'amountTmt': serializer.toJson<int>(amountTmt),
      'amountUsd': serializer.toJson<int>(amountUsd),
      'adjustmentDate': serializer.toJson<DateTime>(adjustmentDate),
      'note': serializer.toJson<String?>(note),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CashAdjustmentRow copyWith(
          {String? id,
          String? direction,
          double? rate,
          int? amountTmt,
          int? amountUsd,
          DateTime? adjustmentDate,
          Value<String?> note = const Value.absent(),
          bool? isDeleted,
          Value<DateTime?> deletedAt = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      CashAdjustmentRow(
        id: id ?? this.id,
        direction: direction ?? this.direction,
        rate: rate ?? this.rate,
        amountTmt: amountTmt ?? this.amountTmt,
        amountUsd: amountUsd ?? this.amountUsd,
        adjustmentDate: adjustmentDate ?? this.adjustmentDate,
        note: note.present ? note.value : this.note,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CashAdjustmentRow copyWithCompanion(CashAdjustmentsCompanion data) {
    return CashAdjustmentRow(
      id: data.id.present ? data.id.value : this.id,
      direction: data.direction.present ? data.direction.value : this.direction,
      rate: data.rate.present ? data.rate.value : this.rate,
      amountTmt: data.amountTmt.present ? data.amountTmt.value : this.amountTmt,
      amountUsd: data.amountUsd.present ? data.amountUsd.value : this.amountUsd,
      adjustmentDate: data.adjustmentDate.present
          ? data.adjustmentDate.value
          : this.adjustmentDate,
      note: data.note.present ? data.note.value : this.note,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashAdjustmentRow(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('adjustmentDate: $adjustmentDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, direction, rate, amountTmt, amountUsd,
      adjustmentDate, note, isDeleted, deletedAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashAdjustmentRow &&
          other.id == this.id &&
          other.direction == this.direction &&
          other.rate == this.rate &&
          other.amountTmt == this.amountTmt &&
          other.amountUsd == this.amountUsd &&
          other.adjustmentDate == this.adjustmentDate &&
          other.note == this.note &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CashAdjustmentsCompanion extends UpdateCompanion<CashAdjustmentRow> {
  final Value<String> id;
  final Value<String> direction;
  final Value<double> rate;
  final Value<int> amountTmt;
  final Value<int> amountUsd;
  final Value<DateTime> adjustmentDate;
  final Value<String?> note;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CashAdjustmentsCompanion({
    this.id = const Value.absent(),
    this.direction = const Value.absent(),
    this.rate = const Value.absent(),
    this.amountTmt = const Value.absent(),
    this.amountUsd = const Value.absent(),
    this.adjustmentDate = const Value.absent(),
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashAdjustmentsCompanion.insert({
    required String id,
    required String direction,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required DateTime adjustmentDate,
    this.note = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        direction = Value(direction),
        rate = Value(rate),
        amountTmt = Value(amountTmt),
        amountUsd = Value(amountUsd),
        adjustmentDate = Value(adjustmentDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CashAdjustmentRow> custom({
    Expression<String>? id,
    Expression<String>? direction,
    Expression<double>? rate,
    Expression<int>? amountTmt,
    Expression<int>? amountUsd,
    Expression<DateTime>? adjustmentDate,
    Expression<String>? note,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (direction != null) 'direction': direction,
      if (rate != null) 'rate': rate,
      if (amountTmt != null) 'amount_tmt': amountTmt,
      if (amountUsd != null) 'amount_usd': amountUsd,
      if (adjustmentDate != null) 'adjustment_date': adjustmentDate,
      if (note != null) 'note': note,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashAdjustmentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? direction,
      Value<double>? rate,
      Value<int>? amountTmt,
      Value<int>? amountUsd,
      Value<DateTime>? adjustmentDate,
      Value<String?>? note,
      Value<bool>? isDeleted,
      Value<DateTime?>? deletedAt,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return CashAdjustmentsCompanion(
      id: id ?? this.id,
      direction: direction ?? this.direction,
      rate: rate ?? this.rate,
      amountTmt: amountTmt ?? this.amountTmt,
      amountUsd: amountUsd ?? this.amountUsd,
      adjustmentDate: adjustmentDate ?? this.adjustmentDate,
      note: note ?? this.note,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (amountTmt.present) {
      map['amount_tmt'] = Variable<int>(amountTmt.value);
    }
    if (amountUsd.present) {
      map['amount_usd'] = Variable<int>(amountUsd.value);
    }
    if (adjustmentDate.present) {
      map['adjustment_date'] = Variable<DateTime>(adjustmentDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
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
    return (StringBuffer('CashAdjustmentsCompanion(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('rate: $rate, ')
          ..write('amountTmt: $amountTmt, ')
          ..write('amountUsd: $amountUsd, ')
          ..write('adjustmentDate: $adjustmentDate, ')
          ..write('note: $note, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuickCapturesTable extends QuickCaptures
    with TableInfo<$QuickCapturesTable, QuickCaptureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuickCapturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _durationMsMeta =
      const VerificationMeta('durationMs');
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
      'duration_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _linkedRecordIdMeta =
      const VerificationMeta('linkedRecordId');
  @override
  late final GeneratedColumn<String> linkedRecordId = GeneratedColumn<String>(
      'linked_record_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _linkedRecordTypeMeta =
      const VerificationMeta('linkedRecordType');
  @override
  late final GeneratedColumn<String> linkedRecordType = GeneratedColumn<String>(
      'linked_record_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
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
        kind,
        filePath,
        durationMs,
        status,
        note,
        linkedRecordId,
        linkedRecordType,
        isDeleted,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quick_captures';
  @override
  VerificationContext validateIntegrity(Insertable<QuickCaptureRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
          _durationMsMeta,
          durationMs.isAcceptableOrUnknown(
              data['duration_ms']!, _durationMsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('linked_record_id')) {
      context.handle(
          _linkedRecordIdMeta,
          linkedRecordId.isAcceptableOrUnknown(
              data['linked_record_id']!, _linkedRecordIdMeta));
    }
    if (data.containsKey('linked_record_type')) {
      context.handle(
          _linkedRecordTypeMeta,
          linkedRecordType.isAcceptableOrUnknown(
              data['linked_record_type']!, _linkedRecordTypeMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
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
  QuickCaptureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuickCaptureRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      durationMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_ms']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      linkedRecordId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}linked_record_id']),
      linkedRecordType: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}linked_record_type']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $QuickCapturesTable createAlias(String alias) {
    return $QuickCapturesTable(attachedDatabase, alias);
  }
}

class QuickCaptureRow extends DataClass implements Insertable<QuickCaptureRow> {
  final String id;
  final String kind;
  final String filePath;
  final int? durationMs;
  final String status;
  final String? note;
  final String? linkedRecordId;
  final String? linkedRecordType;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const QuickCaptureRow(
      {required this.id,
      required this.kind,
      required this.filePath,
      this.durationMs,
      required this.status,
      this.note,
      this.linkedRecordId,
      this.linkedRecordType,
      required this.isDeleted,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || linkedRecordId != null) {
      map['linked_record_id'] = Variable<String>(linkedRecordId);
    }
    if (!nullToAbsent || linkedRecordType != null) {
      map['linked_record_type'] = Variable<String>(linkedRecordType);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  QuickCapturesCompanion toCompanion(bool nullToAbsent) {
    return QuickCapturesCompanion(
      id: Value(id),
      kind: Value(kind),
      filePath: Value(filePath),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      status: Value(status),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      linkedRecordId: linkedRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedRecordId),
      linkedRecordType: linkedRecordType == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedRecordType),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory QuickCaptureRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuickCaptureRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      filePath: serializer.fromJson<String>(json['filePath']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      status: serializer.fromJson<String>(json['status']),
      note: serializer.fromJson<String?>(json['note']),
      linkedRecordId: serializer.fromJson<String?>(json['linkedRecordId']),
      linkedRecordType: serializer.fromJson<String?>(json['linkedRecordType']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'filePath': serializer.toJson<String>(filePath),
      'durationMs': serializer.toJson<int?>(durationMs),
      'status': serializer.toJson<String>(status),
      'note': serializer.toJson<String?>(note),
      'linkedRecordId': serializer.toJson<String?>(linkedRecordId),
      'linkedRecordType': serializer.toJson<String?>(linkedRecordType),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  QuickCaptureRow copyWith(
          {String? id,
          String? kind,
          String? filePath,
          Value<int?> durationMs = const Value.absent(),
          String? status,
          Value<String?> note = const Value.absent(),
          Value<String?> linkedRecordId = const Value.absent(),
          Value<String?> linkedRecordType = const Value.absent(),
          bool? isDeleted,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      QuickCaptureRow(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        filePath: filePath ?? this.filePath,
        durationMs: durationMs.present ? durationMs.value : this.durationMs,
        status: status ?? this.status,
        note: note.present ? note.value : this.note,
        linkedRecordId:
            linkedRecordId.present ? linkedRecordId.value : this.linkedRecordId,
        linkedRecordType: linkedRecordType.present
            ? linkedRecordType.value
            : this.linkedRecordType,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  QuickCaptureRow copyWithCompanion(QuickCapturesCompanion data) {
    return QuickCaptureRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      durationMs:
          data.durationMs.present ? data.durationMs.value : this.durationMs,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      linkedRecordId: data.linkedRecordId.present
          ? data.linkedRecordId.value
          : this.linkedRecordId,
      linkedRecordType: data.linkedRecordType.present
          ? data.linkedRecordType.value
          : this.linkedRecordType,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuickCaptureRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('linkedRecordId: $linkedRecordId, ')
          ..write('linkedRecordType: $linkedRecordType, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, filePath, durationMs, status, note,
      linkedRecordId, linkedRecordType, isDeleted, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuickCaptureRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.filePath == this.filePath &&
          other.durationMs == this.durationMs &&
          other.status == this.status &&
          other.note == this.note &&
          other.linkedRecordId == this.linkedRecordId &&
          other.linkedRecordType == this.linkedRecordType &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class QuickCapturesCompanion extends UpdateCompanion<QuickCaptureRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> filePath;
  final Value<int?> durationMs;
  final Value<String> status;
  final Value<String?> note;
  final Value<String?> linkedRecordId;
  final Value<String?> linkedRecordType;
  final Value<bool> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const QuickCapturesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.filePath = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.linkedRecordId = const Value.absent(),
    this.linkedRecordType = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuickCapturesCompanion.insert({
    required String id,
    required String kind,
    required String filePath,
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.linkedRecordId = const Value.absent(),
    this.linkedRecordType = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        kind = Value(kind),
        filePath = Value(filePath),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<QuickCaptureRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? filePath,
    Expression<int>? durationMs,
    Expression<String>? status,
    Expression<String>? note,
    Expression<String>? linkedRecordId,
    Expression<String>? linkedRecordType,
    Expression<bool>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (filePath != null) 'file_path': filePath,
      if (durationMs != null) 'duration_ms': durationMs,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (linkedRecordId != null) 'linked_record_id': linkedRecordId,
      if (linkedRecordType != null) 'linked_record_type': linkedRecordType,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuickCapturesCompanion copyWith(
      {Value<String>? id,
      Value<String>? kind,
      Value<String>? filePath,
      Value<int?>? durationMs,
      Value<String>? status,
      Value<String?>? note,
      Value<String?>? linkedRecordId,
      Value<String?>? linkedRecordType,
      Value<bool>? isDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return QuickCapturesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      filePath: filePath ?? this.filePath,
      durationMs: durationMs ?? this.durationMs,
      status: status ?? this.status,
      note: note ?? this.note,
      linkedRecordId: linkedRecordId ?? this.linkedRecordId,
      linkedRecordType: linkedRecordType ?? this.linkedRecordType,
      isDeleted: isDeleted ?? this.isDeleted,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (linkedRecordId.present) {
      map['linked_record_id'] = Variable<String>(linkedRecordId.value);
    }
    if (linkedRecordType.present) {
      map['linked_record_type'] = Variable<String>(linkedRecordType.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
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
    return (StringBuffer('QuickCapturesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('filePath: $filePath, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('linkedRecordId: $linkedRecordId, ')
          ..write('linkedRecordType: $linkedRecordType, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordAttachmentsTable extends RecordAttachments
    with TableInfo<$RecordAttachmentsTable, RecordAttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recordTypeMeta =
      const VerificationMeta('recordType');
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
      'record_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recordIdMeta =
      const VerificationMeta('recordId');
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
      'record_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileNameMeta =
      const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
      'file_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mimeTypeMeta =
      const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
      'mime_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileSizeMeta =
      const VerificationMeta('fileSize');
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
      'file_size', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        recordType,
        recordId,
        kind,
        fileName,
        filePath,
        mimeType,
        fileSize,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'record_attachments';
  @override
  VerificationContext validateIntegrity(
      Insertable<RecordAttachmentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
          _recordTypeMeta,
          recordType.isAcceptableOrUnknown(
              data['record_type']!, _recordTypeMeta));
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(_recordIdMeta,
          recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta));
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta,
          fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta,
          mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    }
    if (data.containsKey('file_size')) {
      context.handle(_fileSizeMeta,
          fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta));
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordAttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordAttachmentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      recordType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_type'])!,
      recordId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      fileName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      mimeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mime_type']),
      fileSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_size'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $RecordAttachmentsTable createAlias(String alias) {
    return $RecordAttachmentsTable(attachedDatabase, alias);
  }
}

class RecordAttachmentRow extends DataClass
    implements Insertable<RecordAttachmentRow> {
  final String id;
  final String recordType;
  final String recordId;
  final String kind;
  final String fileName;
  final String filePath;
  final String? mimeType;
  final int fileSize;
  final DateTime createdAt;
  const RecordAttachmentRow(
      {required this.id,
      required this.recordType,
      required this.recordId,
      required this.kind,
      required this.fileName,
      required this.filePath,
      this.mimeType,
      required this.fileSize,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['record_type'] = Variable<String>(recordType);
    map['record_id'] = Variable<String>(recordId);
    map['kind'] = Variable<String>(kind);
    map['file_name'] = Variable<String>(fileName);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    map['file_size'] = Variable<int>(fileSize);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecordAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return RecordAttachmentsCompanion(
      id: Value(id),
      recordType: Value(recordType),
      recordId: Value(recordId),
      kind: Value(kind),
      fileName: Value(fileName),
      filePath: Value(filePath),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      fileSize: Value(fileSize),
      createdAt: Value(createdAt),
    );
  }

  factory RecordAttachmentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordAttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      recordType: serializer.fromJson<String>(json['recordType']),
      recordId: serializer.fromJson<String>(json['recordId']),
      kind: serializer.fromJson<String>(json['kind']),
      fileName: serializer.fromJson<String>(json['fileName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordType': serializer.toJson<String>(recordType),
      'recordId': serializer.toJson<String>(recordId),
      'kind': serializer.toJson<String>(kind),
      'fileName': serializer.toJson<String>(fileName),
      'filePath': serializer.toJson<String>(filePath),
      'mimeType': serializer.toJson<String?>(mimeType),
      'fileSize': serializer.toJson<int>(fileSize),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecordAttachmentRow copyWith(
          {String? id,
          String? recordType,
          String? recordId,
          String? kind,
          String? fileName,
          String? filePath,
          Value<String?> mimeType = const Value.absent(),
          int? fileSize,
          DateTime? createdAt}) =>
      RecordAttachmentRow(
        id: id ?? this.id,
        recordType: recordType ?? this.recordType,
        recordId: recordId ?? this.recordId,
        kind: kind ?? this.kind,
        fileName: fileName ?? this.fileName,
        filePath: filePath ?? this.filePath,
        mimeType: mimeType.present ? mimeType.value : this.mimeType,
        fileSize: fileSize ?? this.fileSize,
        createdAt: createdAt ?? this.createdAt,
      );
  RecordAttachmentRow copyWithCompanion(RecordAttachmentsCompanion data) {
    return RecordAttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      recordType:
          data.recordType.present ? data.recordType.value : this.recordType,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      kind: data.kind.present ? data.kind.value : this.kind,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordAttachmentRow(')
          ..write('id: $id, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('kind: $kind, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recordType, recordId, kind, fileName,
      filePath, mimeType, fileSize, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordAttachmentRow &&
          other.id == this.id &&
          other.recordType == this.recordType &&
          other.recordId == this.recordId &&
          other.kind == this.kind &&
          other.fileName == this.fileName &&
          other.filePath == this.filePath &&
          other.mimeType == this.mimeType &&
          other.fileSize == this.fileSize &&
          other.createdAt == this.createdAt);
}

class RecordAttachmentsCompanion extends UpdateCompanion<RecordAttachmentRow> {
  final Value<String> id;
  final Value<String> recordType;
  final Value<String> recordId;
  final Value<String> kind;
  final Value<String> fileName;
  final Value<String> filePath;
  final Value<String?> mimeType;
  final Value<int> fileSize;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RecordAttachmentsCompanion({
    this.id = const Value.absent(),
    this.recordType = const Value.absent(),
    this.recordId = const Value.absent(),
    this.kind = const Value.absent(),
    this.fileName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordAttachmentsCompanion.insert({
    required String id,
    required String recordType,
    required String recordId,
    required String kind,
    required String fileName,
    required String filePath,
    this.mimeType = const Value.absent(),
    required int fileSize,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        recordType = Value(recordType),
        recordId = Value(recordId),
        kind = Value(kind),
        fileName = Value(fileName),
        filePath = Value(filePath),
        fileSize = Value(fileSize),
        createdAt = Value(createdAt);
  static Insertable<RecordAttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? recordType,
    Expression<String>? recordId,
    Expression<String>? kind,
    Expression<String>? fileName,
    Expression<String>? filePath,
    Expression<String>? mimeType,
    Expression<int>? fileSize,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordType != null) 'record_type': recordType,
      if (recordId != null) 'record_id': recordId,
      if (kind != null) 'kind': kind,
      if (fileName != null) 'file_name': fileName,
      if (filePath != null) 'file_path': filePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (fileSize != null) 'file_size': fileSize,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordAttachmentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? recordType,
      Value<String>? recordId,
      Value<String>? kind,
      Value<String>? fileName,
      Value<String>? filePath,
      Value<String?>? mimeType,
      Value<int>? fileSize,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return RecordAttachmentsCompanion(
      id: id ?? this.id,
      recordType: recordType ?? this.recordType,
      recordId: recordId ?? this.recordId,
      kind: kind ?? this.kind,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordAttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('recordType: $recordType, ')
          ..write('recordId: $recordId, ')
          ..write('kind: $kind, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $PaymentAllocationsTable paymentAllocations =
      $PaymentAllocationsTable(this);
  late final $CreditBalancesTable creditBalances = $CreditBalancesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $LicenseStateTable licenseState = $LicenseStateTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $CashAdjustmentsTable cashAdjustments =
      $CashAdjustmentsTable(this);
  late final $QuickCapturesTable quickCaptures = $QuickCapturesTable(this);
  late final $RecordAttachmentsTable recordAttachments =
      $RecordAttachmentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        contacts,
        entries,
        payments,
        paymentAllocations,
        creditBalances,
        appSettings,
        licenseState,
        expenseCategories,
        expenses,
        cashAdjustments,
        quickCaptures,
        recordAttachments
      ];
}

typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  required String type,
  Value<String?> note,
  Value<bool> isFavorite,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  required DateTime localUpdatedAt,
  Value<int> rowid,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String> type,
  Value<String?> note,
  Value<bool> isFavorite,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime> localUpdatedAt,
  Value<int> rowid,
});

final class $$ContactsTableReferences
    extends BaseReferences<_$AppDatabase, $ContactsTable, ContactRow> {
  $$ContactsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EntriesTable, List<EntryRow>> _entriesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.entries,
          aliasName:
              $_aliasNameGenerator(db.contacts.id, db.entries.contactId));

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager($_db, $_db.entries)
        .filter((f) => f.contactId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
      _paymentsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.payments,
              aliasName:
                  $_aliasNameGenerator(db.contacts.id, db.payments.contactId));

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager($_db, $_db.payments)
        .filter((f) => f.contactId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CreditBalancesTable, List<CreditBalanceRow>>
      _creditBalancesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.creditBalances,
              aliasName: $_aliasNameGenerator(
                  db.contacts.id, db.creditBalances.contactId));

  $$CreditBalancesTableProcessedTableManager get creditBalancesRefs {
    final manager = $$CreditBalancesTableTableManager($_db, $_db.creditBalances)
        .filter((f) => f.contactId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_creditBalancesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ContactsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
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

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  Expression<bool> entriesRefs(
      Expression<bool> Function($$EntriesTableFilterComposer f) f) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entries,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntriesTableFilterComposer(
              $db: $db,
              $table: $db.entries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> paymentsRefs(
      Expression<bool> Function($$PaymentsTableFilterComposer f) f) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableFilterComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> creditBalancesRefs(
      Expression<bool> Function($$CreditBalancesTableFilterComposer f) f) {
    final $$CreditBalancesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.creditBalances,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CreditBalancesTableFilterComposer(
              $db: $db,
              $table: $db.creditBalances,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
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

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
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

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  Expression<T> entriesRefs<T extends Object>(
      Expression<T> Function($$EntriesTableAnnotationComposer a) f) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.entries,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.entries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
      Expression<T> Function($$PaymentsTableAnnotationComposer a) f) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableAnnotationComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> creditBalancesRefs<T extends Object>(
      Expression<T> Function($$CreditBalancesTableAnnotationComposer a) f) {
    final $$CreditBalancesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.creditBalances,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CreditBalancesTableAnnotationComposer(
              $db: $db,
              $table: $db.creditBalances,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ContactsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactRow,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactRow, $$ContactsTableReferences),
    ContactRow,
    PrefetchHooks Function(
        {bool entriesRefs, bool paymentsRefs, bool creditBalancesRefs})> {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion(
            id: id,
            name: name,
            phone: phone,
            type: type,
            note: note,
            isFavorite: isFavorite,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> phone = const Value.absent(),
            required String type,
            Value<String?> note = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            required DateTime localUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            type: type,
            note: note,
            isFavorite: isFavorite,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ContactsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {entriesRefs = false,
              paymentsRefs = false,
              creditBalancesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (entriesRefs) db.entries,
                if (paymentsRefs) db.payments,
                if (creditBalancesRefs) db.creditBalances
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ContactsTableReferences._entriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ContactsTableReferences(db, table, p0)
                                .entriesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.contactId == item.id),
                        typedResults: items),
                  if (paymentsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ContactsTableReferences._paymentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ContactsTableReferences(db, table, p0)
                                .paymentsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.contactId == item.id),
                        typedResults: items),
                  if (creditBalancesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ContactsTableReferences
                            ._creditBalancesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ContactsTableReferences(db, table, p0)
                                .creditBalancesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.contactId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ContactsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactRow,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactRow, $$ContactsTableReferences),
    ContactRow,
    PrefetchHooks Function(
        {bool entriesRefs, bool paymentsRefs, bool creditBalancesRefs})>;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  required String id,
  Value<String?> contactId,
  required String entryType,
  required int amount,
  required String currency,
  required double rate,
  required int amountTmt,
  required int amountUsd,
  required String settlementType,
  required DateTime entryDate,
  Value<DateTime?> dueDate,
  Value<String?> note,
  Value<String> status,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  required DateTime localUpdatedAt,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<String> id,
  Value<String?> contactId,
  Value<String> entryType,
  Value<int> amount,
  Value<String> currency,
  Value<double> rate,
  Value<int> amountTmt,
  Value<int> amountUsd,
  Value<String> settlementType,
  Value<DateTime> entryDate,
  Value<DateTime?> dueDate,
  Value<String?> note,
  Value<String> status,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime> localUpdatedAt,
  Value<int> rowid,
});

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, EntryRow> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContactsTable _contactIdTable(_$AppDatabase db) => db.contacts
      .createAlias($_aliasNameGenerator(db.entries.contactId, db.contacts.id));

  $$ContactsTableProcessedTableManager? get contactId {
    if ($_item.contactId == null) return null;
    final manager = $$ContactsTableTableManager($_db, $_db.contacts)
        .filter((f) => f.id($_item.contactId!));
    final item = $_typedResult.readTableOrNull(_contactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PaymentAllocationsTable,
      List<PaymentAllocationRow>> _paymentAllocationsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.paymentAllocations,
          aliasName: $_aliasNameGenerator(
              db.entries.id, db.paymentAllocations.entryId));

  $$PaymentAllocationsTableProcessedTableManager get paymentAllocationsRefs {
    final manager =
        $$PaymentAllocationsTableTableManager($_db, $_db.paymentAllocations)
            .filter((f) => f.entryId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_paymentAllocationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entryType => $composableBuilder(
      column: $table.entryType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settlementType => $composableBuilder(
      column: $table.settlementType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  $$ContactsTableFilterComposer get contactId {
    final $$ContactsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableFilterComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> paymentAllocationsRefs(
      Expression<bool> Function($$PaymentAllocationsTableFilterComposer f) f) {
    final $$PaymentAllocationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.paymentAllocations,
        getReferencedColumn: (t) => t.entryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentAllocationsTableFilterComposer(
              $db: $db,
              $table: $db.paymentAllocations,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryType => $composableBuilder(
      column: $table.entryType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settlementType => $composableBuilder(
      column: $table.settlementType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  $$ContactsTableOrderingComposer get contactId {
    final $$ContactsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableOrderingComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryType =>
      $composableBuilder(column: $table.entryType, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get amountTmt =>
      $composableBuilder(column: $table.amountTmt, builder: (column) => column);

  GeneratedColumn<int> get amountUsd =>
      $composableBuilder(column: $table.amountUsd, builder: (column) => column);

  GeneratedColumn<String> get settlementType => $composableBuilder(
      column: $table.settlementType, builder: (column) => column);

  GeneratedColumn<DateTime> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  $$ContactsTableAnnotationComposer get contactId {
    final $$ContactsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableAnnotationComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> paymentAllocationsRefs<T extends Object>(
      Expression<T> Function($$PaymentAllocationsTableAnnotationComposer a) f) {
    final $$PaymentAllocationsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.paymentAllocations,
            getReferencedColumn: (t) => t.entryId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$PaymentAllocationsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.paymentAllocations,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$EntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EntriesTable,
    EntryRow,
    $$EntriesTableFilterComposer,
    $$EntriesTableOrderingComposer,
    $$EntriesTableAnnotationComposer,
    $$EntriesTableCreateCompanionBuilder,
    $$EntriesTableUpdateCompanionBuilder,
    (EntryRow, $$EntriesTableReferences),
    EntryRow,
    PrefetchHooks Function({bool contactId, bool paymentAllocationsRefs})> {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<String> entryType = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<int> amountTmt = const Value.absent(),
            Value<int> amountUsd = const Value.absent(),
            Value<String> settlementType = const Value.absent(),
            Value<DateTime> entryDate = const Value.absent(),
            Value<DateTime?> dueDate = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EntriesCompanion(
            id: id,
            contactId: contactId,
            entryType: entryType,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            settlementType: settlementType,
            entryDate: entryDate,
            dueDate: dueDate,
            note: note,
            status: status,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> contactId = const Value.absent(),
            required String entryType,
            required int amount,
            required String currency,
            required double rate,
            required int amountTmt,
            required int amountUsd,
            required String settlementType,
            required DateTime entryDate,
            Value<DateTime?> dueDate = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            required DateTime localUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              EntriesCompanion.insert(
            id: id,
            contactId: contactId,
            entryType: entryType,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            settlementType: settlementType,
            entryDate: entryDate,
            dueDate: dueDate,
            note: note,
            status: status,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$EntriesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {contactId = false, paymentAllocationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (paymentAllocationsRefs) db.paymentAllocations
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (contactId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.contactId,
                    referencedTable:
                        $$EntriesTableReferences._contactIdTable(db),
                    referencedColumn:
                        $$EntriesTableReferences._contactIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentAllocationsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$EntriesTableReferences
                            ._paymentAllocationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$EntriesTableReferences(db, table, p0)
                                .paymentAllocationsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.entryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$EntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EntriesTable,
    EntryRow,
    $$EntriesTableFilterComposer,
    $$EntriesTableOrderingComposer,
    $$EntriesTableAnnotationComposer,
    $$EntriesTableCreateCompanionBuilder,
    $$EntriesTableUpdateCompanionBuilder,
    (EntryRow, $$EntriesTableReferences),
    EntryRow,
    PrefetchHooks Function({bool contactId, bool paymentAllocationsRefs})>;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  required String id,
  required String contactId,
  required String paymentDirection,
  required int amount,
  required String currency,
  required double rate,
  required int amountTmt,
  required int amountUsd,
  required String method,
  required DateTime paymentDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  required DateTime localUpdatedAt,
  Value<int> rowid,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<String> contactId,
  Value<String> paymentDirection,
  Value<int> amount,
  Value<String> currency,
  Value<double> rate,
  Value<int> amountTmt,
  Value<int> amountUsd,
  Value<String> method,
  Value<DateTime> paymentDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime> localUpdatedAt,
  Value<int> rowid,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentsTable, PaymentRow> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContactsTable _contactIdTable(_$AppDatabase db) => db.contacts
      .createAlias($_aliasNameGenerator(db.payments.contactId, db.contacts.id));

  $$ContactsTableProcessedTableManager? get contactId {
    if ($_item.contactId == null) return null;
    final manager = $$ContactsTableTableManager($_db, $_db.contacts)
        .filter((f) => f.id($_item.contactId!));
    final item = $_typedResult.readTableOrNull(_contactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PaymentAllocationsTable,
      List<PaymentAllocationRow>> _paymentAllocationsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.paymentAllocations,
          aliasName: $_aliasNameGenerator(
              db.payments.id, db.paymentAllocations.paymentId));

  $$PaymentAllocationsTableProcessedTableManager get paymentAllocationsRefs {
    final manager =
        $$PaymentAllocationsTableTableManager($_db, $_db.paymentAllocations)
            .filter((f) => f.paymentId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_paymentAllocationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CreditBalancesTable, List<CreditBalanceRow>>
      _creditBalancesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.creditBalances,
              aliasName: $_aliasNameGenerator(
                  db.payments.id, db.creditBalances.sourcePaymentId));

  $$CreditBalancesTableProcessedTableManager get creditBalancesRefs {
    final manager = $$CreditBalancesTableTableManager($_db, $_db.creditBalances)
        .filter((f) => f.sourcePaymentId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_creditBalancesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentDirection => $composableBuilder(
      column: $table.paymentDirection,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  $$ContactsTableFilterComposer get contactId {
    final $$ContactsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableFilterComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> paymentAllocationsRefs(
      Expression<bool> Function($$PaymentAllocationsTableFilterComposer f) f) {
    final $$PaymentAllocationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.paymentAllocations,
        getReferencedColumn: (t) => t.paymentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentAllocationsTableFilterComposer(
              $db: $db,
              $table: $db.paymentAllocations,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> creditBalancesRefs(
      Expression<bool> Function($$CreditBalancesTableFilterComposer f) f) {
    final $$CreditBalancesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.creditBalances,
        getReferencedColumn: (t) => t.sourcePaymentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CreditBalancesTableFilterComposer(
              $db: $db,
              $table: $db.creditBalances,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentDirection => $composableBuilder(
      column: $table.paymentDirection,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  $$ContactsTableOrderingComposer get contactId {
    final $$ContactsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableOrderingComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get paymentDirection => $composableBuilder(
      column: $table.paymentDirection, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get amountTmt =>
      $composableBuilder(column: $table.amountTmt, builder: (column) => column);

  GeneratedColumn<int> get amountUsd =>
      $composableBuilder(column: $table.amountUsd, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<DateTime> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  $$ContactsTableAnnotationComposer get contactId {
    final $$ContactsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableAnnotationComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> paymentAllocationsRefs<T extends Object>(
      Expression<T> Function($$PaymentAllocationsTableAnnotationComposer a) f) {
    final $$PaymentAllocationsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.paymentAllocations,
            getReferencedColumn: (t) => t.paymentId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$PaymentAllocationsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.paymentAllocations,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> creditBalancesRefs<T extends Object>(
      Expression<T> Function($$CreditBalancesTableAnnotationComposer a) f) {
    final $$CreditBalancesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.creditBalances,
        getReferencedColumn: (t) => t.sourcePaymentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CreditBalancesTableAnnotationComposer(
              $db: $db,
              $table: $db.creditBalances,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PaymentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentsTable,
    PaymentRow,
    $$PaymentsTableFilterComposer,
    $$PaymentsTableOrderingComposer,
    $$PaymentsTableAnnotationComposer,
    $$PaymentsTableCreateCompanionBuilder,
    $$PaymentsTableUpdateCompanionBuilder,
    (PaymentRow, $$PaymentsTableReferences),
    PaymentRow,
    PrefetchHooks Function(
        {bool contactId,
        bool paymentAllocationsRefs,
        bool creditBalancesRefs})> {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contactId = const Value.absent(),
            Value<String> paymentDirection = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<int> amountTmt = const Value.absent(),
            Value<int> amountUsd = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<DateTime> paymentDate = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsCompanion(
            id: id,
            contactId: contactId,
            paymentDirection: paymentDirection,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            method: method,
            paymentDate: paymentDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String contactId,
            required String paymentDirection,
            required int amount,
            required String currency,
            required double rate,
            required int amountTmt,
            required int amountUsd,
            required String method,
            required DateTime paymentDate,
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            required DateTime localUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsCompanion.insert(
            id: id,
            contactId: contactId,
            paymentDirection: paymentDirection,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            method: method,
            paymentDate: paymentDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PaymentsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {contactId = false,
              paymentAllocationsRefs = false,
              creditBalancesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (paymentAllocationsRefs) db.paymentAllocations,
                if (creditBalancesRefs) db.creditBalances
              ],
              addJoins: <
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
                      dynamic>>(state) {
                if (contactId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.contactId,
                    referencedTable:
                        $$PaymentsTableReferences._contactIdTable(db),
                    referencedColumn:
                        $$PaymentsTableReferences._contactIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentAllocationsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$PaymentsTableReferences
                            ._paymentAllocationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PaymentsTableReferences(db, table, p0)
                                .paymentAllocationsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.paymentId == item.id),
                        typedResults: items),
                  if (creditBalancesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$PaymentsTableReferences
                            ._creditBalancesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PaymentsTableReferences(db, table, p0)
                                .creditBalancesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.sourcePaymentId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PaymentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PaymentsTable,
    PaymentRow,
    $$PaymentsTableFilterComposer,
    $$PaymentsTableOrderingComposer,
    $$PaymentsTableAnnotationComposer,
    $$PaymentsTableCreateCompanionBuilder,
    $$PaymentsTableUpdateCompanionBuilder,
    (PaymentRow, $$PaymentsTableReferences),
    PaymentRow,
    PrefetchHooks Function(
        {bool contactId,
        bool paymentAllocationsRefs,
        bool creditBalancesRefs})>;
typedef $$PaymentAllocationsTableCreateCompanionBuilder
    = PaymentAllocationsCompanion Function({
  required String id,
  required String paymentId,
  required String entryId,
  required int appliedAmountEntryCurrency,
  required int appliedAmountTmt,
  required int appliedAmountUsd,
  required double appliedRate,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PaymentAllocationsTableUpdateCompanionBuilder
    = PaymentAllocationsCompanion Function({
  Value<String> id,
  Value<String> paymentId,
  Value<String> entryId,
  Value<int> appliedAmountEntryCurrency,
  Value<int> appliedAmountTmt,
  Value<int> appliedAmountUsd,
  Value<double> appliedRate,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$PaymentAllocationsTableReferences extends BaseReferences<
    _$AppDatabase, $PaymentAllocationsTable, PaymentAllocationRow> {
  $$PaymentAllocationsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $PaymentsTable _paymentIdTable(_$AppDatabase db) =>
      db.payments.createAlias($_aliasNameGenerator(
          db.paymentAllocations.paymentId, db.payments.id));

  $$PaymentsTableProcessedTableManager? get paymentId {
    if ($_item.paymentId == null) return null;
    final manager = $$PaymentsTableTableManager($_db, $_db.payments)
        .filter((f) => f.id($_item.paymentId!));
    final item = $_typedResult.readTableOrNull(_paymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $EntriesTable _entryIdTable(_$AppDatabase db) =>
      db.entries.createAlias(
          $_aliasNameGenerator(db.paymentAllocations.entryId, db.entries.id));

  $$EntriesTableProcessedTableManager? get entryId {
    if ($_item.entryId == null) return null;
    final manager = $$EntriesTableTableManager($_db, $_db.entries)
        .filter((f) => f.id($_item.entryId!));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PaymentAllocationsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTable> {
  $$PaymentAllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get appliedAmountEntryCurrency => $composableBuilder(
      column: $table.appliedAmountEntryCurrency,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get appliedAmountTmt => $composableBuilder(
      column: $table.appliedAmountTmt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get appliedAmountUsd => $composableBuilder(
      column: $table.appliedAmountUsd,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get appliedRate => $composableBuilder(
      column: $table.appliedRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$PaymentsTableFilterComposer get paymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.paymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableFilterComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$EntriesTableFilterComposer get entryId {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.entries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntriesTableFilterComposer(
              $db: $db,
              $table: $db.entries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentAllocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTable> {
  $$PaymentAllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get appliedAmountEntryCurrency => $composableBuilder(
      column: $table.appliedAmountEntryCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get appliedAmountTmt => $composableBuilder(
      column: $table.appliedAmountTmt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get appliedAmountUsd => $composableBuilder(
      column: $table.appliedAmountUsd,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get appliedRate => $composableBuilder(
      column: $table.appliedRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$PaymentsTableOrderingComposer get paymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.paymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableOrderingComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$EntriesTableOrderingComposer get entryId {
    final $$EntriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.entries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntriesTableOrderingComposer(
              $db: $db,
              $table: $db.entries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentAllocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTable> {
  $$PaymentAllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get appliedAmountEntryCurrency => $composableBuilder(
      column: $table.appliedAmountEntryCurrency, builder: (column) => column);

  GeneratedColumn<int> get appliedAmountTmt => $composableBuilder(
      column: $table.appliedAmountTmt, builder: (column) => column);

  GeneratedColumn<int> get appliedAmountUsd => $composableBuilder(
      column: $table.appliedAmountUsd, builder: (column) => column);

  GeneratedColumn<double> get appliedRate => $composableBuilder(
      column: $table.appliedRate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PaymentsTableAnnotationComposer get paymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.paymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableAnnotationComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$EntriesTableAnnotationComposer get entryId {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.entries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.entries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PaymentAllocationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentAllocationsTable,
    PaymentAllocationRow,
    $$PaymentAllocationsTableFilterComposer,
    $$PaymentAllocationsTableOrderingComposer,
    $$PaymentAllocationsTableAnnotationComposer,
    $$PaymentAllocationsTableCreateCompanionBuilder,
    $$PaymentAllocationsTableUpdateCompanionBuilder,
    (PaymentAllocationRow, $$PaymentAllocationsTableReferences),
    PaymentAllocationRow,
    PrefetchHooks Function({bool paymentId, bool entryId})> {
  $$PaymentAllocationsTableTableManager(
      _$AppDatabase db, $PaymentAllocationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentAllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentAllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentAllocationsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> paymentId = const Value.absent(),
            Value<String> entryId = const Value.absent(),
            Value<int> appliedAmountEntryCurrency = const Value.absent(),
            Value<int> appliedAmountTmt = const Value.absent(),
            Value<int> appliedAmountUsd = const Value.absent(),
            Value<double> appliedRate = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentAllocationsCompanion(
            id: id,
            paymentId: paymentId,
            entryId: entryId,
            appliedAmountEntryCurrency: appliedAmountEntryCurrency,
            appliedAmountTmt: appliedAmountTmt,
            appliedAmountUsd: appliedAmountUsd,
            appliedRate: appliedRate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String paymentId,
            required String entryId,
            required int appliedAmountEntryCurrency,
            required int appliedAmountTmt,
            required int appliedAmountUsd,
            required double appliedRate,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentAllocationsCompanion.insert(
            id: id,
            paymentId: paymentId,
            entryId: entryId,
            appliedAmountEntryCurrency: appliedAmountEntryCurrency,
            appliedAmountTmt: appliedAmountTmt,
            appliedAmountUsd: appliedAmountUsd,
            appliedRate: appliedRate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PaymentAllocationsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({paymentId = false, entryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (paymentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.paymentId,
                    referencedTable:
                        $$PaymentAllocationsTableReferences._paymentIdTable(db),
                    referencedColumn: $$PaymentAllocationsTableReferences
                        ._paymentIdTable(db)
                        .id,
                  ) as T;
                }
                if (entryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.entryId,
                    referencedTable:
                        $$PaymentAllocationsTableReferences._entryIdTable(db),
                    referencedColumn: $$PaymentAllocationsTableReferences
                        ._entryIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PaymentAllocationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PaymentAllocationsTable,
    PaymentAllocationRow,
    $$PaymentAllocationsTableFilterComposer,
    $$PaymentAllocationsTableOrderingComposer,
    $$PaymentAllocationsTableAnnotationComposer,
    $$PaymentAllocationsTableCreateCompanionBuilder,
    $$PaymentAllocationsTableUpdateCompanionBuilder,
    (PaymentAllocationRow, $$PaymentAllocationsTableReferences),
    PaymentAllocationRow,
    PrefetchHooks Function({bool paymentId, bool entryId})>;
typedef $$CreditBalancesTableCreateCompanionBuilder = CreditBalancesCompanion
    Function({
  required String id,
  required String contactId,
  required String sourcePaymentId,
  required String currency,
  required double rate,
  required int originalAmount,
  required int remainingAmount,
  required int amountTmt,
  required int amountUsd,
  required String creditType,
  Value<String> status,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CreditBalancesTableUpdateCompanionBuilder = CreditBalancesCompanion
    Function({
  Value<String> id,
  Value<String> contactId,
  Value<String> sourcePaymentId,
  Value<String> currency,
  Value<double> rate,
  Value<int> originalAmount,
  Value<int> remainingAmount,
  Value<int> amountTmt,
  Value<int> amountUsd,
  Value<String> creditType,
  Value<String> status,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CreditBalancesTableReferences extends BaseReferences<
    _$AppDatabase, $CreditBalancesTable, CreditBalanceRow> {
  $$CreditBalancesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ContactsTable _contactIdTable(_$AppDatabase db) =>
      db.contacts.createAlias(
          $_aliasNameGenerator(db.creditBalances.contactId, db.contacts.id));

  $$ContactsTableProcessedTableManager? get contactId {
    if ($_item.contactId == null) return null;
    final manager = $$ContactsTableTableManager($_db, $_db.contacts)
        .filter((f) => f.id($_item.contactId!));
    final item = $_typedResult.readTableOrNull(_contactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PaymentsTable _sourcePaymentIdTable(_$AppDatabase db) =>
      db.payments.createAlias($_aliasNameGenerator(
          db.creditBalances.sourcePaymentId, db.payments.id));

  $$PaymentsTableProcessedTableManager? get sourcePaymentId {
    if ($_item.sourcePaymentId == null) return null;
    final manager = $$PaymentsTableTableManager($_db, $_db.payments)
        .filter((f) => f.id($_item.sourcePaymentId!));
    final item = $_typedResult.readTableOrNull(_sourcePaymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CreditBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $CreditBalancesTable> {
  $$CreditBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get originalAmount => $composableBuilder(
      column: $table.originalAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remainingAmount => $composableBuilder(
      column: $table.remainingAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get creditType => $composableBuilder(
      column: $table.creditType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$ContactsTableFilterComposer get contactId {
    final $$ContactsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableFilterComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PaymentsTableFilterComposer get sourcePaymentId {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sourcePaymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableFilterComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CreditBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditBalancesTable> {
  $$CreditBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get originalAmount => $composableBuilder(
      column: $table.originalAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remainingAmount => $composableBuilder(
      column: $table.remainingAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get creditType => $composableBuilder(
      column: $table.creditType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$ContactsTableOrderingComposer get contactId {
    final $$ContactsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableOrderingComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PaymentsTableOrderingComposer get sourcePaymentId {
    final $$PaymentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sourcePaymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableOrderingComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CreditBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditBalancesTable> {
  $$CreditBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get originalAmount => $composableBuilder(
      column: $table.originalAmount, builder: (column) => column);

  GeneratedColumn<int> get remainingAmount => $composableBuilder(
      column: $table.remainingAmount, builder: (column) => column);

  GeneratedColumn<int> get amountTmt =>
      $composableBuilder(column: $table.amountTmt, builder: (column) => column);

  GeneratedColumn<int> get amountUsd =>
      $composableBuilder(column: $table.amountUsd, builder: (column) => column);

  GeneratedColumn<String> get creditType => $composableBuilder(
      column: $table.creditType, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ContactsTableAnnotationComposer get contactId {
    final $$ContactsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableAnnotationComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PaymentsTableAnnotationComposer get sourcePaymentId {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sourcePaymentId,
        referencedTable: $db.payments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PaymentsTableAnnotationComposer(
              $db: $db,
              $table: $db.payments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CreditBalancesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CreditBalancesTable,
    CreditBalanceRow,
    $$CreditBalancesTableFilterComposer,
    $$CreditBalancesTableOrderingComposer,
    $$CreditBalancesTableAnnotationComposer,
    $$CreditBalancesTableCreateCompanionBuilder,
    $$CreditBalancesTableUpdateCompanionBuilder,
    (CreditBalanceRow, $$CreditBalancesTableReferences),
    CreditBalanceRow,
    PrefetchHooks Function({bool contactId, bool sourcePaymentId})> {
  $$CreditBalancesTableTableManager(
      _$AppDatabase db, $CreditBalancesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditBalancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contactId = const Value.absent(),
            Value<String> sourcePaymentId = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<int> originalAmount = const Value.absent(),
            Value<int> remainingAmount = const Value.absent(),
            Value<int> amountTmt = const Value.absent(),
            Value<int> amountUsd = const Value.absent(),
            Value<String> creditType = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CreditBalancesCompanion(
            id: id,
            contactId: contactId,
            sourcePaymentId: sourcePaymentId,
            currency: currency,
            rate: rate,
            originalAmount: originalAmount,
            remainingAmount: remainingAmount,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            creditType: creditType,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String contactId,
            required String sourcePaymentId,
            required String currency,
            required double rate,
            required int originalAmount,
            required int remainingAmount,
            required int amountTmt,
            required int amountUsd,
            required String creditType,
            Value<String> status = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CreditBalancesCompanion.insert(
            id: id,
            contactId: contactId,
            sourcePaymentId: sourcePaymentId,
            currency: currency,
            rate: rate,
            originalAmount: originalAmount,
            remainingAmount: remainingAmount,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            creditType: creditType,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CreditBalancesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {contactId = false, sourcePaymentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (contactId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.contactId,
                    referencedTable:
                        $$CreditBalancesTableReferences._contactIdTable(db),
                    referencedColumn:
                        $$CreditBalancesTableReferences._contactIdTable(db).id,
                  ) as T;
                }
                if (sourcePaymentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sourcePaymentId,
                    referencedTable: $$CreditBalancesTableReferences
                        ._sourcePaymentIdTable(db),
                    referencedColumn: $$CreditBalancesTableReferences
                        ._sourcePaymentIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CreditBalancesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CreditBalancesTable,
    CreditBalanceRow,
    $$CreditBalancesTableFilterComposer,
    $$CreditBalancesTableOrderingComposer,
    $$CreditBalancesTableAnnotationComposer,
    $$CreditBalancesTableCreateCompanionBuilder,
    $$CreditBalancesTableUpdateCompanionBuilder,
    (CreditBalanceRow, $$CreditBalancesTableReferences),
    CreditBalanceRow,
    PrefetchHooks Function({bool contactId, bool sourcePaymentId})>;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> id,
  Value<String> displayCurrency,
  Value<String> defaultCurrency,
  Value<double> defaultRate,
  Value<bool> pinEnabled,
  Value<String?> pinHash,
  Value<bool> autoApplyCreditBalance,
  Value<String> language,
  Value<bool> cloudEnabled,
  Value<bool> expensesEnabled,
  Value<String?> userName,
  Value<bool> kassaEnabled,
  Value<int> openingCashTmt,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> id,
  Value<String> displayCurrency,
  Value<String> defaultCurrency,
  Value<double> defaultRate,
  Value<bool> pinEnabled,
  Value<String?> pinHash,
  Value<bool> autoApplyCreditBalance,
  Value<String> language,
  Value<bool> cloudEnabled,
  Value<bool> expensesEnabled,
  Value<String?> userName,
  Value<bool> kassaEnabled,
  Value<int> openingCashTmt,
});

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayCurrency => $composableBuilder(
      column: $table.displayCurrency,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultCurrency => $composableBuilder(
      column: $table.defaultCurrency,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get defaultRate => $composableBuilder(
      column: $table.defaultRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinEnabled => $composableBuilder(
      column: $table.pinEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get autoApplyCreditBalance => $composableBuilder(
      column: $table.autoApplyCreditBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cloudEnabled => $composableBuilder(
      column: $table.cloudEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get expensesEnabled => $composableBuilder(
      column: $table.expensesEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userName => $composableBuilder(
      column: $table.userName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get kassaEnabled => $composableBuilder(
      column: $table.kassaEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get openingCashTmt => $composableBuilder(
      column: $table.openingCashTmt,
      builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayCurrency => $composableBuilder(
      column: $table.displayCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultCurrency => $composableBuilder(
      column: $table.defaultCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultRate => $composableBuilder(
      column: $table.defaultRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinEnabled => $composableBuilder(
      column: $table.pinEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get autoApplyCreditBalance => $composableBuilder(
      column: $table.autoApplyCreditBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language => $composableBuilder(
      column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cloudEnabled => $composableBuilder(
      column: $table.cloudEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get expensesEnabled => $composableBuilder(
      column: $table.expensesEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userName => $composableBuilder(
      column: $table.userName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get kassaEnabled => $composableBuilder(
      column: $table.kassaEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get openingCashTmt => $composableBuilder(
      column: $table.openingCashTmt,
      builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayCurrency => $composableBuilder(
      column: $table.displayCurrency, builder: (column) => column);

  GeneratedColumn<String> get defaultCurrency => $composableBuilder(
      column: $table.defaultCurrency, builder: (column) => column);

  GeneratedColumn<double> get defaultRate => $composableBuilder(
      column: $table.defaultRate, builder: (column) => column);

  GeneratedColumn<bool> get pinEnabled => $composableBuilder(
      column: $table.pinEnabled, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<bool> get autoApplyCreditBalance => $composableBuilder(
      column: $table.autoApplyCreditBalance, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get cloudEnabled => $composableBuilder(
      column: $table.cloudEnabled, builder: (column) => column);

  GeneratedColumn<bool> get expensesEnabled => $composableBuilder(
      column: $table.expensesEnabled, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<bool> get kassaEnabled => $composableBuilder(
      column: $table.kassaEnabled, builder: (column) => column);

  GeneratedColumn<int> get openingCashTmt => $composableBuilder(
      column: $table.openingCashTmt, builder: (column) => column);
}

class $$AppSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSettingsRow,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSettingsRow,
      BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>
    ),
    AppSettingsRow,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> displayCurrency = const Value.absent(),
            Value<String> defaultCurrency = const Value.absent(),
            Value<double> defaultRate = const Value.absent(),
            Value<bool> pinEnabled = const Value.absent(),
            Value<String?> pinHash = const Value.absent(),
            Value<bool> autoApplyCreditBalance = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<bool> cloudEnabled = const Value.absent(),
            Value<bool> expensesEnabled = const Value.absent(),
            Value<String?> userName = const Value.absent(),
            Value<bool> kassaEnabled = const Value.absent(),
            Value<int> openingCashTmt = const Value.absent(),
          }) =>
              AppSettingsCompanion(
            id: id,
            displayCurrency: displayCurrency,
            defaultCurrency: defaultCurrency,
            defaultRate: defaultRate,
            pinEnabled: pinEnabled,
            pinHash: pinHash,
            autoApplyCreditBalance: autoApplyCreditBalance,
            language: language,
            cloudEnabled: cloudEnabled,
            expensesEnabled: expensesEnabled,
            userName: userName,
            kassaEnabled: kassaEnabled,
            openingCashTmt: openingCashTmt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> displayCurrency = const Value.absent(),
            Value<String> defaultCurrency = const Value.absent(),
            Value<double> defaultRate = const Value.absent(),
            Value<bool> pinEnabled = const Value.absent(),
            Value<String?> pinHash = const Value.absent(),
            Value<bool> autoApplyCreditBalance = const Value.absent(),
            Value<String> language = const Value.absent(),
            Value<bool> cloudEnabled = const Value.absent(),
            Value<bool> expensesEnabled = const Value.absent(),
            Value<String?> userName = const Value.absent(),
            Value<bool> kassaEnabled = const Value.absent(),
            Value<int> openingCashTmt = const Value.absent(),
          }) =>
              AppSettingsCompanion.insert(
            id: id,
            displayCurrency: displayCurrency,
            defaultCurrency: defaultCurrency,
            defaultRate: defaultRate,
            pinEnabled: pinEnabled,
            pinHash: pinHash,
            autoApplyCreditBalance: autoApplyCreditBalance,
            language: language,
            cloudEnabled: cloudEnabled,
            expensesEnabled: expensesEnabled,
            userName: userName,
            kassaEnabled: kassaEnabled,
            openingCashTmt: openingCashTmt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSettingsRow,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSettingsRow,
      BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>
    ),
    AppSettingsRow,
    PrefetchHooks Function()>;
typedef $$LicenseStateTableCreateCompanionBuilder = LicenseStateCompanion
    Function({
  Value<int> id,
  Value<bool> manualEnabled,
  Value<bool> voiceEnabled,
  Value<DateTime?> expiresAt,
  Value<DateTime?> lastVerifiedAt,
  Value<String?> deviceId,
  Value<String?> tokenHash,
});
typedef $$LicenseStateTableUpdateCompanionBuilder = LicenseStateCompanion
    Function({
  Value<int> id,
  Value<bool> manualEnabled,
  Value<bool> voiceEnabled,
  Value<DateTime?> expiresAt,
  Value<DateTime?> lastVerifiedAt,
  Value<String?> deviceId,
  Value<String?> tokenHash,
});

class $$LicenseStateTableFilterComposer
    extends Composer<_$AppDatabase, $LicenseStateTable> {
  $$LicenseStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get manualEnabled => $composableBuilder(
      column: $table.manualEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get voiceEnabled => $composableBuilder(
      column: $table.voiceEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastVerifiedAt => $composableBuilder(
      column: $table.lastVerifiedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tokenHash => $composableBuilder(
      column: $table.tokenHash, builder: (column) => ColumnFilters(column));
}

class $$LicenseStateTableOrderingComposer
    extends Composer<_$AppDatabase, $LicenseStateTable> {
  $$LicenseStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get manualEnabled => $composableBuilder(
      column: $table.manualEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get voiceEnabled => $composableBuilder(
      column: $table.voiceEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastVerifiedAt => $composableBuilder(
      column: $table.lastVerifiedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tokenHash => $composableBuilder(
      column: $table.tokenHash, builder: (column) => ColumnOrderings(column));
}

class $$LicenseStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $LicenseStateTable> {
  $$LicenseStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get manualEnabled => $composableBuilder(
      column: $table.manualEnabled, builder: (column) => column);

  GeneratedColumn<bool> get voiceEnabled => $composableBuilder(
      column: $table.voiceEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastVerifiedAt => $composableBuilder(
      column: $table.lastVerifiedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);
}

class $$LicenseStateTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LicenseStateTable,
    LicenseStateRow,
    $$LicenseStateTableFilterComposer,
    $$LicenseStateTableOrderingComposer,
    $$LicenseStateTableAnnotationComposer,
    $$LicenseStateTableCreateCompanionBuilder,
    $$LicenseStateTableUpdateCompanionBuilder,
    (
      LicenseStateRow,
      BaseReferences<_$AppDatabase, $LicenseStateTable, LicenseStateRow>
    ),
    LicenseStateRow,
    PrefetchHooks Function()> {
  $$LicenseStateTableTableManager(_$AppDatabase db, $LicenseStateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LicenseStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LicenseStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LicenseStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<bool> manualEnabled = const Value.absent(),
            Value<bool> voiceEnabled = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime?> lastVerifiedAt = const Value.absent(),
            Value<String?> deviceId = const Value.absent(),
            Value<String?> tokenHash = const Value.absent(),
          }) =>
              LicenseStateCompanion(
            id: id,
            manualEnabled: manualEnabled,
            voiceEnabled: voiceEnabled,
            expiresAt: expiresAt,
            lastVerifiedAt: lastVerifiedAt,
            deviceId: deviceId,
            tokenHash: tokenHash,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<bool> manualEnabled = const Value.absent(),
            Value<bool> voiceEnabled = const Value.absent(),
            Value<DateTime?> expiresAt = const Value.absent(),
            Value<DateTime?> lastVerifiedAt = const Value.absent(),
            Value<String?> deviceId = const Value.absent(),
            Value<String?> tokenHash = const Value.absent(),
          }) =>
              LicenseStateCompanion.insert(
            id: id,
            manualEnabled: manualEnabled,
            voiceEnabled: voiceEnabled,
            expiresAt: expiresAt,
            lastVerifiedAt: lastVerifiedAt,
            deviceId: deviceId,
            tokenHash: tokenHash,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LicenseStateTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LicenseStateTable,
    LicenseStateRow,
    $$LicenseStateTableFilterComposer,
    $$LicenseStateTableOrderingComposer,
    $$LicenseStateTableAnnotationComposer,
    $$LicenseStateTableCreateCompanionBuilder,
    $$LicenseStateTableUpdateCompanionBuilder,
    (
      LicenseStateRow,
      BaseReferences<_$AppDatabase, $LicenseStateTable, LicenseStateRow>
    ),
    LicenseStateRow,
    PrefetchHooks Function()>;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  required String id,
  Value<String?> presetKey,
  Value<String?> customName,
  Value<String?> iconKey,
  Value<int> sortOrder,
  Value<bool> isArchived,
  required DateTime createdAt,
  required DateTime updatedAt,
  required DateTime localUpdatedAt,
  Value<int> rowid,
});
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  Value<String> id,
  Value<String?> presetKey,
  Value<String?> customName,
  Value<String?> iconKey,
  Value<int> sortOrder,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime> localUpdatedAt,
  Value<int> rowid,
});

final class $$ExpenseCategoriesTableReferences extends BaseReferences<
    _$AppDatabase, $ExpenseCategoriesTable, ExpenseCategoriesRow> {
  $$ExpenseCategoriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExpensesTable, List<ExpensesRow>>
      _expensesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.expenses,
              aliasName: $_aliasNameGenerator(
                  db.expenseCategories.id, db.expenses.categoryId));

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager($_db, $_db.expenses)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get presetKey => $composableBuilder(
      column: $table.presetKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  Expression<bool> expensesRefs(
      Expression<bool> Function($$ExpensesTableFilterComposer f) f) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.expenses,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExpensesTableFilterComposer(
              $db: $db,
              $table: $db.expenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get presetKey => $composableBuilder(
      column: $table.presetKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get presetKey =>
      $composableBuilder(column: $table.presetKey, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
      column: $table.customName, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  Expression<T> expensesRefs<T extends Object>(
      Expression<T> Function($$ExpensesTableAnnotationComposer a) f) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.expenses,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExpensesTableAnnotationComposer(
              $db: $db,
              $table: $db.expenses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategoriesRow,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (ExpenseCategoriesRow, $$ExpenseCategoriesTableReferences),
    ExpenseCategoriesRow,
    PrefetchHooks Function({bool expensesRefs})> {
  $$ExpenseCategoriesTableTableManager(
      _$AppDatabase db, $ExpenseCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> presetKey = const Value.absent(),
            Value<String?> customName = const Value.absent(),
            Value<String?> iconKey = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion(
            id: id,
            presetKey: presetKey,
            customName: customName,
            iconKey: iconKey,
            sortOrder: sortOrder,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> presetKey = const Value.absent(),
            Value<String?> customName = const Value.absent(),
            Value<String?> iconKey = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            required DateTime localUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion.insert(
            id: id,
            presetKey: presetKey,
            customName: customName,
            iconKey: iconKey,
            sortOrder: sortOrder,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ExpenseCategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({expensesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (expensesRefs) db.expenses],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (expensesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$ExpenseCategoriesTableReferences
                            ._expensesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ExpenseCategoriesTableReferences(db, table, p0)
                                .expensesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ExpenseCategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategoriesRow,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (ExpenseCategoriesRow, $$ExpenseCategoriesTableReferences),
    ExpenseCategoriesRow,
    PrefetchHooks Function({bool expensesRefs})>;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required String categoryId,
  required int amount,
  required String currency,
  required double rate,
  required int amountTmt,
  required int amountUsd,
  Value<String> method,
  Value<bool> paidFromCash,
  required DateTime expenseDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  required DateTime localUpdatedAt,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<String> categoryId,
  Value<int> amount,
  Value<String> currency,
  Value<double> rate,
  Value<int> amountTmt,
  Value<int> amountUsd,
  Value<String> method,
  Value<bool> paidFromCash,
  Value<DateTime> expenseDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<bool> cascadeDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime> localUpdatedAt,
  Value<int> rowid,
});

final class $$ExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensesTable, ExpensesRow> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.expenseCategories.createAlias($_aliasNameGenerator(
          db.expenses.categoryId, db.expenseCategories.id));

  $$ExpenseCategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager =
        $$ExpenseCategoriesTableTableManager($_db, $_db.expenseCategories)
            .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get paidFromCash => $composableBuilder(
      column: $table.paidFromCash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnFilters(column));

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.expenseCategories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExpenseCategoriesTableFilterComposer(
              $db: $db,
              $table: $db.expenseCategories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get paidFromCash => $composableBuilder(
      column: $table.paidFromCash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt,
      builder: (column) => ColumnOrderings(column));

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.expenseCategories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExpenseCategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.expenseCategories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get amountTmt =>
      $composableBuilder(column: $table.amountTmt, builder: (column) => column);

  GeneratedColumn<int> get amountUsd =>
      $composableBuilder(column: $table.amountUsd, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<bool> get paidFromCash => $composableBuilder(
      column: $table.paidFromCash, builder: (column) => column);

  GeneratedColumn<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get cascadeDeleted => $composableBuilder(
      column: $table.cascadeDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
      column: $table.localUpdatedAt, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.categoryId,
            referencedTable: $db.expenseCategories,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ExpenseCategoriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.expenseCategories,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$ExpensesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpensesTable,
    ExpensesRow,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (ExpensesRow, $$ExpensesTableReferences),
    ExpensesRow,
    PrefetchHooks Function({bool categoryId})> {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<int> amountTmt = const Value.absent(),
            Value<int> amountUsd = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<bool> paidFromCash = const Value.absent(),
            Value<DateTime> expenseDate = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime> localUpdatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ExpensesCompanion(
            id: id,
            categoryId: categoryId,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            method: method,
            paidFromCash: paidFromCash,
            expenseDate: expenseDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String categoryId,
            required int amount,
            required String currency,
            required double rate,
            required int amountTmt,
            required int amountUsd,
            Value<String> method = const Value.absent(),
            Value<bool> paidFromCash = const Value.absent(),
            required DateTime expenseDate,
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<bool> cascadeDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            required DateTime localUpdatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ExpensesCompanion.insert(
            id: id,
            categoryId: categoryId,
            amount: amount,
            currency: currency,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            method: method,
            paidFromCash: paidFromCash,
            expenseDate: expenseDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            cascadeDeleted: cascadeDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            localUpdatedAt: localUpdatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ExpensesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$ExpensesTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$ExpensesTableReferences._categoryIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ExpensesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpensesTable,
    ExpensesRow,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (ExpensesRow, $$ExpensesTableReferences),
    ExpensesRow,
    PrefetchHooks Function({bool categoryId})>;
typedef $$CashAdjustmentsTableCreateCompanionBuilder = CashAdjustmentsCompanion
    Function({
  required String id,
  required String direction,
  required double rate,
  required int amountTmt,
  required int amountUsd,
  required DateTime adjustmentDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CashAdjustmentsTableUpdateCompanionBuilder = CashAdjustmentsCompanion
    Function({
  Value<String> id,
  Value<String> direction,
  Value<double> rate,
  Value<int> amountTmt,
  Value<int> amountUsd,
  Value<DateTime> adjustmentDate,
  Value<String?> note,
  Value<bool> isDeleted,
  Value<DateTime?> deletedAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CashAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $CashAdjustmentsTable> {
  $$CashAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get direction => $composableBuilder(
      column: $table.direction, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get adjustmentDate => $composableBuilder(
      column: $table.adjustmentDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CashAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashAdjustmentsTable> {
  $$CashAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get direction => $composableBuilder(
      column: $table.direction, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountTmt => $composableBuilder(
      column: $table.amountTmt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountUsd => $composableBuilder(
      column: $table.amountUsd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get adjustmentDate => $composableBuilder(
      column: $table.adjustmentDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CashAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashAdjustmentsTable> {
  $$CashAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<int> get amountTmt =>
      $composableBuilder(column: $table.amountTmt, builder: (column) => column);

  GeneratedColumn<int> get amountUsd =>
      $composableBuilder(column: $table.amountUsd, builder: (column) => column);

  GeneratedColumn<DateTime> get adjustmentDate => $composableBuilder(
      column: $table.adjustmentDate, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CashAdjustmentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CashAdjustmentsTable,
    CashAdjustmentRow,
    $$CashAdjustmentsTableFilterComposer,
    $$CashAdjustmentsTableOrderingComposer,
    $$CashAdjustmentsTableAnnotationComposer,
    $$CashAdjustmentsTableCreateCompanionBuilder,
    $$CashAdjustmentsTableUpdateCompanionBuilder,
    (
      CashAdjustmentRow,
      BaseReferences<_$AppDatabase, $CashAdjustmentsTable, CashAdjustmentRow>
    ),
    CashAdjustmentRow,
    PrefetchHooks Function()> {
  $$CashAdjustmentsTableTableManager(
      _$AppDatabase db, $CashAdjustmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashAdjustmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> direction = const Value.absent(),
            Value<double> rate = const Value.absent(),
            Value<int> amountTmt = const Value.absent(),
            Value<int> amountUsd = const Value.absent(),
            Value<DateTime> adjustmentDate = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CashAdjustmentsCompanion(
            id: id,
            direction: direction,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            adjustmentDate: adjustmentDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String direction,
            required double rate,
            required int amountTmt,
            required int amountUsd,
            required DateTime adjustmentDate,
            Value<String?> note = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CashAdjustmentsCompanion.insert(
            id: id,
            direction: direction,
            rate: rate,
            amountTmt: amountTmt,
            amountUsd: amountUsd,
            adjustmentDate: adjustmentDate,
            note: note,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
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

typedef $$CashAdjustmentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CashAdjustmentsTable,
    CashAdjustmentRow,
    $$CashAdjustmentsTableFilterComposer,
    $$CashAdjustmentsTableOrderingComposer,
    $$CashAdjustmentsTableAnnotationComposer,
    $$CashAdjustmentsTableCreateCompanionBuilder,
    $$CashAdjustmentsTableUpdateCompanionBuilder,
    (
      CashAdjustmentRow,
      BaseReferences<_$AppDatabase, $CashAdjustmentsTable, CashAdjustmentRow>
    ),
    CashAdjustmentRow,
    PrefetchHooks Function()>;
typedef $$QuickCapturesTableCreateCompanionBuilder = QuickCapturesCompanion
    Function({
  required String id,
  required String kind,
  required String filePath,
  Value<int?> durationMs,
  Value<String> status,
  Value<String?> note,
  Value<String?> linkedRecordId,
  Value<String?> linkedRecordType,
  Value<bool> isDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$QuickCapturesTableUpdateCompanionBuilder = QuickCapturesCompanion
    Function({
  Value<String> id,
  Value<String> kind,
  Value<String> filePath,
  Value<int?> durationMs,
  Value<String> status,
  Value<String?> note,
  Value<String?> linkedRecordId,
  Value<String?> linkedRecordType,
  Value<bool> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$QuickCapturesTableFilterComposer
    extends Composer<_$AppDatabase, $QuickCapturesTable> {
  $$QuickCapturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedRecordId => $composableBuilder(
      column: $table.linkedRecordId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedRecordType => $composableBuilder(
      column: $table.linkedRecordType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$QuickCapturesTableOrderingComposer
    extends Composer<_$AppDatabase, $QuickCapturesTable> {
  $$QuickCapturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedRecordId => $composableBuilder(
      column: $table.linkedRecordId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedRecordType => $composableBuilder(
      column: $table.linkedRecordType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$QuickCapturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuickCapturesTable> {
  $$QuickCapturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get linkedRecordId => $composableBuilder(
      column: $table.linkedRecordId, builder: (column) => column);

  GeneratedColumn<String> get linkedRecordType => $composableBuilder(
      column: $table.linkedRecordType, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$QuickCapturesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuickCapturesTable,
    QuickCaptureRow,
    $$QuickCapturesTableFilterComposer,
    $$QuickCapturesTableOrderingComposer,
    $$QuickCapturesTableAnnotationComposer,
    $$QuickCapturesTableCreateCompanionBuilder,
    $$QuickCapturesTableUpdateCompanionBuilder,
    (
      QuickCaptureRow,
      BaseReferences<_$AppDatabase, $QuickCapturesTable, QuickCaptureRow>
    ),
    QuickCaptureRow,
    PrefetchHooks Function()> {
  $$QuickCapturesTableTableManager(_$AppDatabase db, $QuickCapturesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuickCapturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuickCapturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuickCapturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<int?> durationMs = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> linkedRecordId = const Value.absent(),
            Value<String?> linkedRecordType = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QuickCapturesCompanion(
            id: id,
            kind: kind,
            filePath: filePath,
            durationMs: durationMs,
            status: status,
            note: note,
            linkedRecordId: linkedRecordId,
            linkedRecordType: linkedRecordType,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String kind,
            required String filePath,
            Value<int?> durationMs = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> linkedRecordId = const Value.absent(),
            Value<String?> linkedRecordType = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              QuickCapturesCompanion.insert(
            id: id,
            kind: kind,
            filePath: filePath,
            durationMs: durationMs,
            status: status,
            note: note,
            linkedRecordId: linkedRecordId,
            linkedRecordType: linkedRecordType,
            isDeleted: isDeleted,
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

typedef $$QuickCapturesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuickCapturesTable,
    QuickCaptureRow,
    $$QuickCapturesTableFilterComposer,
    $$QuickCapturesTableOrderingComposer,
    $$QuickCapturesTableAnnotationComposer,
    $$QuickCapturesTableCreateCompanionBuilder,
    $$QuickCapturesTableUpdateCompanionBuilder,
    (
      QuickCaptureRow,
      BaseReferences<_$AppDatabase, $QuickCapturesTable, QuickCaptureRow>
    ),
    QuickCaptureRow,
    PrefetchHooks Function()>;
typedef $$RecordAttachmentsTableCreateCompanionBuilder
    = RecordAttachmentsCompanion Function({
  required String id,
  required String recordType,
  required String recordId,
  required String kind,
  required String fileName,
  required String filePath,
  Value<String?> mimeType,
  required int fileSize,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$RecordAttachmentsTableUpdateCompanionBuilder
    = RecordAttachmentsCompanion Function({
  Value<String> id,
  Value<String> recordType,
  Value<String> recordId,
  Value<String> kind,
  Value<String> fileName,
  Value<String> filePath,
  Value<String?> mimeType,
  Value<int> fileSize,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$RecordAttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordAttachmentsTable> {
  $$RecordAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$RecordAttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordAttachmentsTable> {
  $$RecordAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$RecordAttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordAttachmentsTable> {
  $$RecordAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recordType => $composableBuilder(
      column: $table.recordType, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecordAttachmentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecordAttachmentsTable,
    RecordAttachmentRow,
    $$RecordAttachmentsTableFilterComposer,
    $$RecordAttachmentsTableOrderingComposer,
    $$RecordAttachmentsTableAnnotationComposer,
    $$RecordAttachmentsTableCreateCompanionBuilder,
    $$RecordAttachmentsTableUpdateCompanionBuilder,
    (
      RecordAttachmentRow,
      BaseReferences<_$AppDatabase, $RecordAttachmentsTable,
          RecordAttachmentRow>
    ),
    RecordAttachmentRow,
    PrefetchHooks Function()> {
  $$RecordAttachmentsTableTableManager(
      _$AppDatabase db, $RecordAttachmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordAttachmentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> recordType = const Value.absent(),
            Value<String> recordId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> fileName = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<String?> mimeType = const Value.absent(),
            Value<int> fileSize = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecordAttachmentsCompanion(
            id: id,
            recordType: recordType,
            recordId: recordId,
            kind: kind,
            fileName: fileName,
            filePath: filePath,
            mimeType: mimeType,
            fileSize: fileSize,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String recordType,
            required String recordId,
            required String kind,
            required String fileName,
            required String filePath,
            Value<String?> mimeType = const Value.absent(),
            required int fileSize,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              RecordAttachmentsCompanion.insert(
            id: id,
            recordType: recordType,
            recordId: recordId,
            kind: kind,
            fileName: fileName,
            filePath: filePath,
            mimeType: mimeType,
            fileSize: fileSize,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RecordAttachmentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RecordAttachmentsTable,
    RecordAttachmentRow,
    $$RecordAttachmentsTableFilterComposer,
    $$RecordAttachmentsTableOrderingComposer,
    $$RecordAttachmentsTableAnnotationComposer,
    $$RecordAttachmentsTableCreateCompanionBuilder,
    $$RecordAttachmentsTableUpdateCompanionBuilder,
    (
      RecordAttachmentRow,
      BaseReferences<_$AppDatabase, $RecordAttachmentsTable,
          RecordAttachmentRow>
    ),
    RecordAttachmentRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$PaymentAllocationsTableTableManager get paymentAllocations =>
      $$PaymentAllocationsTableTableManager(_db, _db.paymentAllocations);
  $$CreditBalancesTableTableManager get creditBalances =>
      $$CreditBalancesTableTableManager(_db, _db.creditBalances);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$LicenseStateTableTableManager get licenseState =>
      $$LicenseStateTableTableManager(_db, _db.licenseState);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$CashAdjustmentsTableTableManager get cashAdjustments =>
      $$CashAdjustmentsTableTableManager(_db, _db.cashAdjustments);
  $$QuickCapturesTableTableManager get quickCaptures =>
      $$QuickCapturesTableTableManager(_db, _db.quickCaptures);
  $$RecordAttachmentsTableTableManager get recordAttachments =>
      $$RecordAttachmentsTableTableManager(_db, _db.recordAttachments);
}
