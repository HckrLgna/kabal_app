import 'package:flutter_test/flutter_test.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/services/envelope_calculator.dart';

void main() {
  test('template permits an unassigned remainder but never exceeds 100%', () {
    const partial = BudgetTemplate(
      id: 'partial',
      name: 'Base',
      allocations: [
        IncomeAllocation(categoryId: 'expense-savings', percentage: 35),
        IncomeAllocation(categoryId: 'expense-travel', percentage: 25),
      ],
    );
    const overallocated = BudgetTemplate(
      id: 'overallocated',
      name: 'Inválida',
      allocations: [
        IncomeAllocation(categoryId: 'expense-savings', percentage: 60),
        IncomeAllocation(categoryId: 'expense-travel', percentage: 45),
      ],
    );

    expect(() => partial.validate(), returnsNormally);
    expect(partial.totalPercentage, 60);
    expect(() => overallocated.validate(), throwsArgumentError);
  });

  test(
    'envelopes apply monthly allocations, carryover, spending, and share',
    () {
      final incomeLastMonth = TransactionEntry(
        id: 'income-previous',
        date: DateTime(2026, 4, 10),
        type: TransactionType.income,
        amount: 1000,
        category: 'Salario',
        description: '',
        allocations: const [
          IncomeAllocation(categoryId: 'expense-savings', percentage: 20),
        ],
      );
      final incomeThisMonth = TransactionEntry(
        id: 'income-current',
        date: DateTime(2026, 5, 10),
        type: TransactionType.income,
        amount: 2000,
        category: 'Salario',
        description: '',
        allocations: const [
          IncomeAllocation(categoryId: 'expense-savings', percentage: 10),
        ],
      );
      final previousExpense = TransactionEntry(
        id: 'expense-previous',
        date: DateTime(2026, 4, 15),
        type: TransactionType.expense,
        amount: 50,
        category: 'Ahorro',
        categoryId: 'expense-savings',
        description: '',
      );
      final currentExpense = TransactionEntry(
        id: 'expense-current',
        date: DateTime(2026, 5, 15),
        type: TransactionType.expense,
        amount: 100,
        category: 'Ahorro',
        categoryId: 'expense-savings',
        description: '',
      );

      final summaries = calculateEnvelopeSummaries(
        categories: [
          defaultCategories
              .firstWhere((item) => item.id == 'expense-savings')
              .copyWith(isArchived: true),
        ],
        transactions: [
          incomeLastMonth,
          incomeThisMonth,
          previousExpense,
          currentExpense,
        ],
        month: DateTime(2026, 5, 1),
      );

      expect(summaries, hasLength(1));
      expect(summaries.single.assigned, 200);
      expect(summaries.single.carried, 150);
      expect(summaries.single.spent, 100);
      expect(summaries.single.available, 250);
      expect(summaries.single.percentageOfIncome, 10);
    },
  );
}
