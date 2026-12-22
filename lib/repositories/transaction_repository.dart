import 'package:kabal/models/transaction_entry.dart';

abstract interface class TransactionRepository {
  Future<List<TransactionEntry>> getAll();

  Future<TransactionEntry> create(TransactionEntry entry);

  Future<TransactionUpdateResult> update(TransactionEntry entry);

  Future<bool> delete(String id);
}

class TransactionUpdateResult {
  const TransactionUpdateResult({
    required this.entry,
    required this.previousQrRemoved,
  });

  final TransactionEntry entry;
  final bool previousQrRemoved;
}
