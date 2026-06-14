import 'package:freezed_annotation/freezed_annotation.dart';
import 'contact_type.dart';

part 'contact.freezed.dart';

@freezed
class Contact with _$Contact {
  const factory Contact({
    required String id,
    required String name,
    String? phone,
    required ContactType type,
    String? note,
    @Default(false) bool isFavorite,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Contact;
}
