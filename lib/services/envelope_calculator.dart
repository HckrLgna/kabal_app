import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_entry.dart';

List<EnvelopeSummary> calculateEnvelopeSummaries({
  required List<Category> categories,
  required List<TransactionEntry> transactions,
  required DateTime month,
}) {
  final monthStart = DateTime(month.year, month.month);
  final nextMonth = DateTime(month.year, month.month + 1);
  final summaries = <EnvelopeSummary>[];
  final monthlyIncome = transactions
      .where(
        (transaction) =>
            transaction.type == TransactionType.income &&
            !transaction.date.isBefore(monthStart) &&
            transaction.date.isBefore(nextMonth),
      )
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);

  for (final category in categories.where(
    (item) => item.type == TransactionType.expense && item.usesEnvelope,
  )) {
    var assigned = 0.0;
    var carried = 0.0;
    var spent = 0.0;

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        for (final allocation in transaction.allocations.where(
          (item) => item.categoryId == category.id,
        )) {
          final amount = transaction.amount * allocation.percentage / 100;
          if (!transaction.date.isBefore(monthStart) &&
              transaction.date.isBefore(nextMonth)) {
            assigned += amount;
          } else if (transaction.date.isBefore(monthStart) &&
              category.rollover == CategoryRollover.carry) {
            carried += amount;
          }
        }
      } else if (_belongsToCategory(transaction, category)) {
        if (!transaction.date.isBefore(monthStart) &&
            transaction.date.isBefore(nextMonth)) {
          spent += transaction.amount;
        } else if (transaction.date.isBefore(monthStart) &&
            category.rollover == CategoryRollover.carry) {
          carried -= transaction.amount;
        }
      }
    }

    final available = carried + assigned - spent;
    if (assigned != 0 || carried != 0 || spent != 0) {
      summaries.add(
        EnvelopeSummary(
          category: category,
          assigned: assigned,
          percentageOfIncome: monthlyIncome == 0
              ? 0
              : assigned / monthlyIncome * 100,
          carried: carried,
          spent: spent,
          available: available,
        ),
      );
    }
  }

  summaries.sort((a, b) => a.category.name.compareTo(b.category.name));
  return summaries;
}

bool _belongsToCategory(TransactionEntry transaction, Category category) =>
    transaction.categoryId == category.id ||
    (transaction.categoryId == null && transaction.category == category.name);
