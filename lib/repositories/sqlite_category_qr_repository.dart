import 'package:kabal/data/category_qr_record_mapper.dart';
import 'package:kabal/data/transaction_database.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/repositories/category_qr_repository.dart';
import 'package:kabal/services/qr_image_storage.dart';

class SqliteCategoryQrRepository implements CategoryQrRepository {
  SqliteCategoryQrRepository({
    TransactionDatabase? database,
    QrImageStorage? imageStorage,
  }) : _database = database ?? TransactionDatabase(),
       _imageStorage = imageStorage ?? AppQrImageStorage();

  final TransactionDatabase _database;
  final QrImageStorage _imageStorage;

  @override
  Future<List<CategoryQr>> getAll() async {
    final records = await _database.getCategoryQrs();
    return records
        .map(CategoryQrRecordMapper.fromRecord)
        .toList(growable: false);
  }

  @override
  Future<CategoryQrSaveResult> save(CategoryQr qr) async {
    final alias = qr.alias.trim();
    if (alias.isEmpty) {
      throw const FormatException('El alias del QR es obligatorio.');
    }
    if (qr.imagePath.trim().isEmpty) {
      throw const FormatException('Selecciona una imagen para el QR.');
    }

    final category = await _database.getCategoryById(qr.categoryId);
    if (category == null) {
      throw StateError('No se encontró la categoría ${qr.categoryId}.');
    }

    final previousRecord = await _database.getCategoryQrById(qr.id);
    final previous = previousRecord == null
        ? null
        : CategoryQrRecordMapper.fromRecord(previousRecord);
    final shouldCopyImage =
        previous == null || previous.imagePath != qr.imagePath;
    final imagePath = shouldCopyImage
        ? await _imageStorage.save(qr.imagePath, qr.id)
        : previous.imagePath;
    final saved = CategoryQr(
      id: qr.id,
      categoryId: qr.categoryId,
      alias: alias,
      bank: qr.bank?.trim().isEmpty == true ? null : qr.bank?.trim(),
      imagePath: imagePath,
      expirationDate: qr.expirationDate,
    );

    try {
      if (previous == null) {
        await _database.insertCategoryQr(
          CategoryQrRecordMapper.toRecord(saved),
        );
      } else {
        await _database.updateCategoryQr(
          qr.id,
          CategoryQrRecordMapper.toRecord(saved),
        );
      }
    } on Exception {
      if (shouldCopyImage) await _imageStorage.delete(imagePath);
      rethrow;
    }

    final previousImageRemoved =
        previous == null ||
        !shouldCopyImage ||
        await _imageStorage.delete(previous.imagePath);
    return CategoryQrSaveResult(
      qr: saved,
      previousImageRemoved: previousImageRemoved,
    );
  }

  @override
  Future<bool> delete(String id) async {
    final record = await _database.getCategoryQrById(id);
    if (record == null) return true;
    await _database.deleteCategoryQr(id);
    final qr = CategoryQrRecordMapper.fromRecord(record);
    return _imageStorage.delete(qr.imagePath);
  }
}
