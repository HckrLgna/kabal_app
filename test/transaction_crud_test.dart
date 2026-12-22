import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kabal/main.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/transaction_repository.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es', null));

  testWidgets('creates a transaction from the movements list', (tester) async {
    final repository = _MemoryTransactionRepository([]);
    await tester.pumpWidget(KabalBootstrap(transactionRepository: repository));
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await tester.tap(find.text('Ingreso').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '1200');
    await _scrollFormTo(tester, find.text('Seleccionar...'));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('💼 Salario').last);
    await tester.pumpAndSettle();
    await _scrollFormTo(tester, find.text('Agregar ingreso'));
    await tester.tap(find.text('Agregar ingreso'));
    await tester.pumpAndSettle();

    expect(repository.entries, hasLength(1));
    expect(repository.entries.single.amount, 1200);
    expect(repository.entries.single.type, TransactionType.income);
  });

  testWidgets('edits a saved transaction from the movements list', (
    tester,
  ) async {
    final repository = _MemoryTransactionRepository([_transaction()]);
    await tester.pumpWidget(KabalBootstrap(transactionRepository: repository));
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await tester.tap(find.byTooltip('Acciones del movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    expect(find.text('Editar movimiento'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '2500');
    await _scrollFormTo(tester, find.text('Guardar cambios'));
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();

    expect(repository.entries.single.amount, 2500);
    expect(repository.entries.single.description, 'Arriendo');
  });

  testWidgets('opens transaction details from the movements list', (
    tester,
  ) async {
    final repository = _MemoryTransactionRepository([_transaction()]);
    await tester.pumpWidget(KabalBootstrap(transactionRepository: repository));
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await tester.tap(find.text('Arriendo').first);
    await tester.pumpAndSettle();

    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Vivienda'), findsOneWidget);
    expect(find.text('Fecha'), findsOneWidget);
  });

  testWidgets('confirms deletion of a saved transaction', (tester) async {
    final repository = _MemoryTransactionRepository([_transaction()]);
    await tester.pumpWidget(KabalBootstrap(transactionRepository: repository));
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await tester.tap(find.byTooltip('Acciones del movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(repository.entries, isEmpty);
    expect(find.text('Sin movimientos'), findsOneWidget);
  });
}

Future<void> _openMovements(WidgetTester tester) async {
  await tester.tap(find.text('Movimientos').first);
  await tester.pumpAndSettle();
}

Future<void> _scrollFormTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
}

TransactionEntry _transaction() => TransactionEntry(
  id: 'rent-1',
  date: DateTime.now(),
  type: TransactionType.expense,
  amount: 1000,
  category: 'Vivienda',
  description: 'Arriendo',
);

class _MemoryTransactionRepository implements TransactionRepository {
  _MemoryTransactionRepository(Iterable<TransactionEntry> entries)
    : entries = entries.toList();

  final List<TransactionEntry> entries;

  @override
  Future<List<TransactionEntry>> getAll() async => List.of(entries);

  @override
  Future<TransactionEntry> create(TransactionEntry entry) async {
    entries.add(entry);
    return entry;
  }

  @override
  Future<TransactionUpdateResult> update(TransactionEntry entry) async {
    final index = entries.indexWhere((saved) => saved.id == entry.id);
    entries[index] = entry;
    return TransactionUpdateResult(entry: entry, previousQrRemoved: true);
  }

  @override
  Future<bool> delete(String id) async {
    entries.removeWhere((entry) => entry.id == id);
    return true;
  }
}
