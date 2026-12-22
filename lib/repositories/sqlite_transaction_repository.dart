import 'package:kabal/data/transaction_database.dart';
import 'package:kabal/data/transaction_record_mapper.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/services/qr_image_storage.dart';

class SqliteTransactionRepository implements TransactionRepository {
  SqliteTransactionRepository({
    TransactionDatabase? database,
    QrImageStorage? qrImageStorage,
  }) : _database = database ?? TransactionDatabase(),
       _qrImageStorage = qrImageStorage ?? AppQrImageStorage();

  final TransactionDatabase _database;
  final QrImageStorage _qrImageStorage;

  @override
  Future<List<TransactionEntry>> getAll() async {
    final records = await _database.getAll();
    return records
        .map(TransactionRecordMapper.fromRecord)
        .toList(growable: false);
  }

  @override
  Future<TransactionEntry> create(TransactionEntry entry) async {
    _validateQr(entry);
    final savedEntry = await _storeQr(entry);

    try {
      await _database.insert(TransactionRecordMapper.toRecord(savedEntry));
      return savedEntry;
    } catch (_) {
      if (savedEntry.qrImagePath != entry.qrImagePath) {
        await _qrImageStorage.delete(savedEntry.qrImagePath);
      }
      rethrow;
    }
  }

  @override
  Future<TransactionUpdateResult> update(TransactionEntry entry) async {
    _validateQr(entry);
    final previousRecord = await _database.getById(entry.id);
    if (previousRecord == null) {
      throw StateError('No se encontró el movimiento ${entry.id}.');
    }

    final previous = TransactionRecordMapper.fromRecord(previousRecord);
    final savedEntry = entry.qrImagePath == previous.qrImagePath
        ? entry
        : await _storeQr(entry);

    try {
      await _database.update(
        entry.id,
        TransactionRecordMapper.toRecord(savedEntry),
      );
    } catch (_) {
      if (savedEntry.qrImagePath != previous.qrImagePath &&
          savedEntry.qrImagePath != entry.qrImagePath) {
        await _qrImageStorage.delete(savedEntry.qrImagePath);
      }
      rethrow;
    }

    final previousQrRemoved =
        previous.qrImagePath == null ||
        previous.qrImagePath == savedEntry.qrImagePath ||
        await _qrImageStorage.delete(previous.qrImagePath);

    return TransactionUpdateResult(
      entry: savedEntry,
      previousQrRemoved: previousQrRemoved,
    );
  }

  @override
  Future<bool> delete(String id) async {
    final record = await _database.getById(id);
    if (record == null) return true;

    final entry = TransactionRecordMapper.fromRecord(record);
    await _database.delete(id);
    return _qrImageStorage.delete(entry.qrImagePath);
  }

  Future<TransactionEntry> _storeQr(TransactionEntry entry) async {
    final sourcePath = entry.qrImagePath;
    if (sourcePath == null) return entry;

    return _copyWithQr(
      entry,
      imagePath: await _qrImageStorage.save(sourcePath, entry.id),
    );
  }

  void _validateQr(TransactionEntry entry) {
    if ((entry.qrImagePath == null) != (entry.qrExpirationDate == null)) {
      throw ArgumentError(
        'La imagen QR y su fecha de vigencia deben definirse juntas.',
      );
    }
  }

  TransactionEntry _copyWithQr(
    TransactionEntry entry, {
    required String? imagePath,
  }) {
    return TransactionEntry(
      id: entry.id,
      date: entry.date,
      type: entry.type,
      amount: entry.amount,
      category: entry.category,
      description: entry.description,
      qrImagePath: imagePath,
      qrExpirationDate: imagePath == null ? null : entry.qrExpirationDate,
    );
  }
}
