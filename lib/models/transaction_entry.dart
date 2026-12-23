import 'package:intl/intl.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/transaction_type.dart';

export 'package:kabal/models/transaction_type.dart';

class TransactionEntry {
  const TransactionEntry({
    required this.id,
    required this.date,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    this.categoryId,
    this.allocations = const [],
  });

  final String id;
  final DateTime date;
  final TransactionType type;
  final double amount;
  final String category;
  final String? categoryId;
  final String description;
  final List<IncomeAllocation> allocations;

  TransactionEntry copyWith({String? category, String? categoryId}) =>
      TransactionEntry(
        id: id,
        date: date,
        type: type,
        amount: amount,
        category: category ?? this.category,
        categoryId: categoryId ?? this.categoryId,
        description: description,
        allocations: allocations,
      );
}

const categoryEmoji = <String, String>{
  'Salario': '💼',
  'Freelance': '💻',
  'Inversiones': '📈',
  'Arriendo recibido': '🏠',
  'Ventas': '🛍️',
  'Bonus': '🎁',
  'Otros ingresos': '💰',
  'Alimentación': '🛒',
  'Transporte': '🚇',
  'Vivienda': '🏠',
  'Salud': '💊',
  'Educación': '📚',
  'Entretenimiento': '🎬',
  'Ropa': '👕',
  'Servicios': '⚡',
  'Suscripciones': '📱',
  'Restaurantes': '🍽️',
  'Otros gastos': '📦',
  'Ahorro': '🐷',
  'Diversión': '🎉',
  'Viajes': '✈️',
  'Emergencias': '🧯',
  'Caja chica': '🪙',
};

final moneyFormatter = NumberFormat.currency(
  locale: 'es_BO',
  symbol: 'Bs ',
  decimalDigits: 2,
);

String formatBs(num amount) => moneyFormatter.format(amount);

String formatBsCompact(num amount) {
  final negative = amount < 0;
  final value = amount.abs();

  String raw;
  if (value >= 1000000) {
    raw = '${(value / 1000000).toStringAsFixed(1)}M';
  } else if (value >= 1000) {
    raw = '${(value / 1000).round()}K';
  } else {
    raw = value.round().toString();
  }

  return '${negative ? '-' : ''}Bs $raw';
}

String monthLabel(DateTime date) => DateFormat('MMMM yyyy', 'es').format(date);

String dayLabel(DateTime date) => DateFormat('d MMM', 'es').format(date);

String longDayLabel(DateTime date) =>
    DateFormat('d MMM yyyy', 'es').format(date);

final seedTransactions = <TransactionEntry>[
  TransactionEntry(
    id: '1',
    date: DateTime(2026, 8, 1),
    type: TransactionType.income,
    amount: 4200000,
    category: 'Salario',
    description: 'Sueldo agosto',
  ),
  TransactionEntry(
    id: '2',
    date: DateTime(2026, 8, 2),
    type: TransactionType.expense,
    amount: 950000,
    category: 'Vivienda',
    description: 'Arriendo',
  ),
  TransactionEntry(
    id: '3',
    date: DateTime(2026, 8, 4),
    type: TransactionType.expense,
    amount: 185000,
    category: 'Alimentación',
    description: 'Mercado semanal',
  ),
  TransactionEntry(
    id: '4',
    date: DateTime(2026, 8, 5),
    type: TransactionType.income,
    amount: 620000,
    category: 'Freelance',
    description: 'Proyecto UI/UX',
  ),
  TransactionEntry(
    id: '5',
    date: DateTime(2026, 8, 6),
    type: TransactionType.expense,
    amount: 58000,
    category: 'Transporte',
    description: 'Recarga tarjeta metro',
  ),
  TransactionEntry(
    id: '6',
    date: DateTime(2026, 8, 7),
    type: TransactionType.expense,
    amount: 125000,
    category: 'Restaurantes',
    description: 'Almuerzo con clientes',
  ),
  TransactionEntry(
    id: '7',
    date: DateTime(2026, 8, 8),
    type: TransactionType.expense,
    amount: 42000,
    category: 'Suscripciones',
    description: 'Netflix, Spotify, Claude',
  ),
  TransactionEntry(
    id: '8',
    date: DateTime(2026, 8, 9),
    type: TransactionType.expense,
    amount: 240000,
    category: 'Salud',
    description: 'Consulta + exámenes',
  ),
  TransactionEntry(
    id: '9',
    date: DateTime(2026, 8, 9),
    type: TransactionType.expense,
    amount: 89000,
    category: 'Entretenimiento',
    description: 'Cine + bar',
  ),
  TransactionEntry(
    id: '10',
    date: DateTime(2026, 8, 7),
    type: TransactionType.income,
    amount: 180000,
    category: 'Inversiones',
    description: 'Dividendos ETF',
  ),
];

List<String> buildInsights(
  List<TransactionEntry> txs,
  double income,
  double expense,
) {
  final insights = <String>[];
  final net = income - expense;
  final rate = income > 0 ? (net / income) * 100 : 0;

  if (income > 0) {
    insights.add(
      net >= 0
          ? 'Ahorras el ${rate.toStringAsFixed(0)}% de tus ingresos. ${rate >= 20 ? '¡Superaste la meta del 20%!' : 'Meta: llegar al 20%.'}'
          : 'Déficit de ${formatBsCompact(net.abs())}. Gastos superan ingresos.',
    );
  }

  final byCategory = <String, double>{};
  for (final tx in txs.where((t) => t.type == TransactionType.expense)) {
    byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amount;
  }

  final sorted = byCategory.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  if (sorted.isNotEmpty) {
    final top = sorted.first;
    final pct = expense > 0
        ? ((top.value / expense) * 100).toStringAsFixed(0)
        : '0';
    insights.add(
      '"${top.key}" es tu mayor gasto: ${formatBsCompact(top.value)} ($pct% del total).',
    );
  }

  final sources = txs
      .where((t) => t.type == TransactionType.income)
      .map((t) => t.category)
      .toSet()
      .length;

  if (sources > 1) {
    insights.add(
      '$sources fuentes de ingreso activas. ¡Buena diversificación!',
    );
  } else if (sources == 1) {
    insights.add('Solo una fuente de ingreso. Considera diversificar.');
  }

  return insights.take(3).toList();
}
