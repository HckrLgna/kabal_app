import 'package:kabal/models/category.dart';

class IncomeAllocation {
  const IncomeAllocation({required this.categoryId, required this.percentage});

  final String categoryId;
  final double percentage;
}

class BudgetTemplate {
  const BudgetTemplate({
    required this.id,
    required this.name,
    required this.allocations,
  });

  final String id;
  final String name;
  final List<IncomeAllocation> allocations;

  double get totalPercentage =>
      allocations.fold(0, (sum, item) => sum + item.percentage);

  void validate() {
    if (name.trim().isEmpty) {
      throw ArgumentError('El nombre de la plantilla es obligatorio.');
    }
    if (allocations.isEmpty ||
        allocations.any(
          (allocation) =>
              allocation.percentage <= 0 || !allocation.percentage.isFinite,
        )) {
      throw ArgumentError('Asigna un porcentaje positivo a una categoría.');
    }
    if (totalPercentage > 100.000001) {
      throw ArgumentError('La distribución no puede superar el 100%.');
    }
  }
}

class EnvelopeSummary {
  const EnvelopeSummary({
    required this.category,
    required this.assigned,
    required this.percentageOfIncome,
    required this.carried,
    required this.spent,
    required this.available,
  });

  final Category category;
  final double assigned;
  final double percentageOfIncome;
  final double carried;
  final double spent;
  final double available;
}
