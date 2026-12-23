import 'package:flutter_test/flutter_test.dart';
import 'package:kabal/data/category_qr_record_mapper.dart';
import 'package:kabal/data/transaction_record_mapper.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_entry.dart';

void main() {
  test('money formatting displays Bolivianos', () {
    expect(formatBs(12.5), contains('Bs'));
  });

  test('transaction database row preserves category and allocations', () {
    final entry = TransactionEntry(
      id: 'rent-1',
      date: DateTime(2026, 8, 9),
      type: TransactionType.expense,
      amount: 950000,
      category: 'Vivienda',
      categoryId: 'expense-housing',
      description: 'Arriendo',
      allocations: const [
        IncomeAllocation(categoryId: 'expense-savings', percentage: 20),
      ],
    );

    final restored = TransactionRecordMapper.fromRecord(
      TransactionRecordMapper.toRecord(entry),
    );

    expect(restored.id, entry.id);
    expect(restored.type, entry.type);
    expect(restored.amount, entry.amount);
    expect(restored.categoryId, entry.categoryId);
    expect(restored.allocations.single.categoryId, 'expense-savings');
    expect(restored.allocations.single.percentage, 20);
    expect(
      TransactionRecordMapper.toRecord(entry).keys,
      isNot(contains('qr_image_path')),
    );
  });

  test('category QR database row preserves optional bank and expiration', () {
    final qr = CategoryQr(
      id: 'qr-1',
      categoryId: 'expense-housing',
      alias: 'Alquiler',
      imagePath: '/app/qrs/qr-1.png',
      bank: 'Banco Unión',
      expirationDate: DateTime(2026, 9, 1),
    );
    final restored = CategoryQrRecordMapper.fromRecord(
      CategoryQrRecordMapper.toRecord(qr),
    );
    expect(restored.id, qr.id);
    expect(restored.categoryId, qr.categoryId);
    expect(restored.alias, qr.alias);
    expect(restored.imagePath, qr.imagePath);
    expect(restored.bank, qr.bank);
    expect(restored.expirationDate, qr.expirationDate);
  });

  test('category QR can have no bank and no expiration date', () {
    final qr = CategoryQr(
      id: 'qr-2',
      categoryId: 'income-sales',
      alias: 'Cobros',
      imagePath: '/app/qrs/qr-2.png',
    );
    final restored = CategoryQrRecordMapper.fromRecord(
      CategoryQrRecordMapper.toRecord(qr),
    );
    expect(restored.bank, isNull);
    expect(restored.expirationDate, isNull);
  });
}
