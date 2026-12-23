import 'package:kabal/models/category_qr.dart';

abstract interface class CategoryQrRepository {
  Future<List<CategoryQr>> getAll();

  Future<CategoryQrSaveResult> save(CategoryQr qr);

  Future<bool> delete(String id);
}

class CategoryQrSaveResult {
  const CategoryQrSaveResult({
    required this.qr,
    required this.previousImageRemoved,
  });

  final CategoryQr qr;
  final bool previousImageRemoved;
}
