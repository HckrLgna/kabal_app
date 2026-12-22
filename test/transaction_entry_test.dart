import 'package:flutter_test/flutter_test.dart';
import 'package:kabal/data/transaction_record_mapper.dart';
import 'package:kabal/models/transaction_entry.dart';

void main() {
  test('transaction database row preserves QR path and expiration', () {
    final entry = TransactionEntry(
      id: 'rent-1',
      date: DateTime(2026, 8, 9),
      type: TransactionType.expense,
      amount: 950000,
      category: 'Vivienda',
      description: 'Arriendo',
      qrImagePath: '/app/qrs/rent-1.png',
      qrExpirationDate: DateTime(2026, 9, 1),
    );

    final restored = TransactionRecordMapper.fromRecord(
      TransactionRecordMapper.toRecord(entry),
    );

    expect(restored.id, entry.id);
    expect(restored.type, entry.type);
    expect(restored.amount, entry.amount);
    expect(restored.qrImagePath, entry.qrImagePath);
    expect(restored.qrExpirationDate, entry.qrExpirationDate);
  });

  test('transaction without QR keeps QR fields empty', () {
    final entry = TransactionEntry(
      id: 'one-off',
      date: DateTime(2026, 8, 9),
      type: TransactionType.income,
      amount: 100000,
      category: 'Ventas',
      description: '',
    );

    final restored = TransactionRecordMapper.fromRecord(
      TransactionRecordMapper.toRecord(entry),
    );

    expect(restored.qrImagePath, isNull);
    expect(restored.qrExpirationDate, isNull);
  });
}
