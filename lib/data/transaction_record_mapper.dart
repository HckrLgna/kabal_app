import 'package:kabal/models/transaction_entry.dart';

class TransactionRecordMapper {
  const TransactionRecordMapper._();

  static Map<String, Object?> toRecord(TransactionEntry entry) => {
    'id': entry.id,
    'date': entry.date.millisecondsSinceEpoch,
    'type': entry.type.name,
    'amount': entry.amount,
    'category': entry.category,
    'description': entry.description,
    'qr_image_path': entry.qrImagePath,
    'qr_expiration_date': entry.qrExpirationDate?.millisecondsSinceEpoch,
  };

  static TransactionEntry fromRecord(Map<String, Object?> record) {
    return TransactionEntry(
      id: record['id']! as String,
      date: DateTime.fromMillisecondsSinceEpoch(record['date']! as int),
      type: TransactionType.values.byName(record['type']! as String),
      amount: (record['amount']! as num).toDouble(),
      category: record['category']! as String,
      description: record['description']! as String,
      qrImagePath: record['qr_image_path'] as String?,
      qrExpirationDate: record['qr_expiration_date'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              record['qr_expiration_date']! as int,
            ),
    );
  }
}
