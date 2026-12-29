import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_type.dart';

class CategoryRecordMapper {
  const CategoryRecordMapper._();

  static Map<String, Object?> toRecord(Category category) => {
    'id': category.id,
    'name': category.name.trim(),
    'type': category.type.name,
    'emoji': category.emoji,
    'color_value': category.colorValue,
    'uses_envelope': category.usesEnvelope ? 1 : 0,
    'rollover': category.rollover.name,
    'is_predefined': category.isPredefined ? 1 : 0,
    'is_archived': category.isArchived ? 1 : 0,
  };

  static Category fromRecord(Map<String, Object?> record) => Category(
    id: record['id']! as String,
    name: record['name']! as String,
    type: TransactionType.values.byName(record['type']! as String),
    emoji: record['emoji']! as String,
    colorValue: record['color_value']! as int,
    usesEnvelope: record['uses_envelope'] == 1,
    rollover: CategoryRollover.values.byName(record['rollover']! as String),
    isPredefined: record['is_predefined'] == 1,
    isArchived: record['is_archived'] == 1,
  );
}
