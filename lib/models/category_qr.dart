class CategoryQr {
  const CategoryQr({
    required this.id,
    required this.categoryId,
    required this.alias,
    required this.imagePath,
    this.bank,
    this.expirationDate,
  });

  final String id;
  final String categoryId;
  final String alias;
  final String imagePath;
  final String? bank;
  final DateTime? expirationDate;
}
