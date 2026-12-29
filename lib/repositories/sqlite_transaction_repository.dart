import 'package:kabal/data/transaction_database.dart';
import 'package:kabal/data/transaction_record_mapper.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/transaction_repository.dart';

class SqliteTransactionRepository implements TransactionRepository {
  SqliteTransactionRepository({TransactionDatabase? database})
    : _database = database ?? TransactionDatabase();

  final TransactionDatabase _database;

  @override
  Future<List<TransactionEntry>> getAll() async {
    final records = await _database.getAll();
    return records
        .map(TransactionRecordMapper.fromRecord)
        .toList(growable: false);
  }

  @override
  Future<TransactionEntry> create(TransactionEntry entry) async {
    await _database.insert(TransactionRecordMapper.toRecord(entry));
    return entry;
  }

  @override
  Future<TransactionEntry> update(TransactionEntry entry) async {
    await _database.update(entry.id, TransactionRecordMapper.toRecord(entry));
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _database.delete(id);
  }
}
