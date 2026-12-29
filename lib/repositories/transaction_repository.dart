import 'package:kabal/models/transaction_entry.dart';

abstract interface class TransactionRepository {
  Future<List<TransactionEntry>> getAll();

  Future<TransactionEntry> create(TransactionEntry entry);

  Future<TransactionEntry> update(TransactionEntry entry);

  Future<void> delete(String id);
}
