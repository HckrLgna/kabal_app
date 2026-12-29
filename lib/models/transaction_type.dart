enum TransactionType { income, expense }

enum TransactionFilter { all, income, expense }

extension TransactionTypeX on TransactionType {
  String get label => this == TransactionType.income ? 'Ingreso' : 'Egreso';
}
