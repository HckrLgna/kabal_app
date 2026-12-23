import 'package:kabal/models/category_qr.dart';

class CategoryQrRecordMapper {
  const CategoryQrRecordMapper._();

  static Map<String, Object?> toRecord(CategoryQr qr) => {
    'id': qr.id,
    'category_id': qr.categoryId,
    'alias': qr.alias.trim(),
    'bank': qr.bank,
    'image_path': qr.imagePath,
    'expiration_date': qr.expirationDate?.millisecondsSinceEpoch,
  };

  static CategoryQr fromRecord(Map<String, Object?> record) => CategoryQr(
    id: record['id']! as String,
    categoryId: record['category_id']! as String,
    alias: record['alias']! as String,
    bank: record['bank'] as String?,
    imagePath: record['image_path']! as String,
    expirationDate: record['expiration_date'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            record['expiration_date']! as int,
          ),
  );
}
