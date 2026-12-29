import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';

class PlanningException implements Exception {
  const PlanningException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class PlanningRepository {
  Future<List<Category>> getCategories();

  Future<Category> saveCategory(Category category);

  Future<bool> deleteCategory(String categoryId);

  Future<List<BudgetTemplate>> getTemplates();

  Future<BudgetTemplate> saveTemplate(BudgetTemplate template);

  Future<void> deleteTemplate(String templateId);
}
