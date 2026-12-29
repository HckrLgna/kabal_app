import 'dart:convert';

import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/transaction_entry.dart';

class TransactionRecordMapper {
  const TransactionRecordMapper._();

  static Map<String, Object?> toRecord(TransactionEntry entry) => {
    'id': entry.id,
    'date': entry.date.millisecondsSinceEpoch,
    'type': entry.type.name,
    'amount': entry.amount,
    'category': entry.category,
    'category_id': entry.categoryId,
    'description': entry.description,
    'allocations_json': jsonEncode(
      entry.allocations
          .map(
            (allocation) => {
              'category_id': allocation.categoryId,
              'percentage': allocation.percentage,
            },
          )
          .toList(growable: false),
    ),
  };

  static TransactionEntry fromRecord(Map<String, Object?> record) {
    return TransactionEntry(
      id: record['id']! as String,
      date: DateTime.fromMillisecondsSinceEpoch(record['date']! as int),
      type: TransactionType.values.byName(record['type']! as String),
      amount: (record['amount']! as num).toDouble(),
      category: record['category']! as String,
      categoryId: record['category_id'] as String?,
      description: record['description']! as String,
      allocations: _decodeAllocations(record['allocations_json']),
    );
  }

  static List<IncomeAllocation> _decodeAllocations(Object? value) {
    if (value == null) return const [];
    final records = jsonDecode(value as String) as List<dynamic>;
    return records
        .map((record) {
          final allocation = record as Map<String, dynamic>;
          return IncomeAllocation(
            categoryId: allocation['category_id'] as String,
            percentage: (allocation['percentage'] as num).toDouble(),
          );
        })
        .toList(growable: false);
  }
}
