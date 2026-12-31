import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kabal/main.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/repositories/category_qr_repository.dart';
import 'package:kabal/repositories/planning_repository.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/widgets/home_bottom_navigation.dart';
import 'package:kabal/widgets/budget_template_editor_dialog.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es', null));

  testWidgets(
    'register action is available from the center navigation button',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        KabalBootstrap(
          transactionRepository: _MemoryTransactionRepository([]),
          planningRepository: _MemoryPlanningRepository(),
          categoryQrRepository: _MemoryCategoryQrRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Registrar'), findsNothing);
      await tester.tap(find.byTooltip('Agregar movimiento'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo movimiento'), findsOneWidget);
    },
  );

  testWidgets('creates a transaction from the movements list', (tester) async {
    final repository = _MemoryTransactionRepository([]);
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: repository,
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await tester.tap(find.byTooltip('Agregar movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ingreso').last);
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

  testWidgets('opens the category and template tabs in Plan', (tester) async {
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<HomeBottomNavigation>(find.byType(HomeBottomNavigation))
          .selectedDestination,
      HomeDestination.plan,
    );
    expect(find.text('Plan'), findsNWidgets(2));
    expect(find.text('Sobres'), findsOneWidget);
    expect(find.text('Categorías'), findsOneWidget);
    expect(find.text('Plantillas'), findsOneWidget);
    expect(find.text('Bancos'), findsOneWidget);
    await tester.tap(find.text('Categorías'));
    await tester.pumpAndSettle();
    expect(find.text('Agregar categoría'), findsOneWidget);
    await tester.tap(find.text('Plantillas'));
    await tester.pumpAndSettle();
    expect(find.text('Plantilla'), findsOneWidget);
    await tester.tap(find.text('Bancos'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('TODO: implementar el catálogo'),
      findsOneWidget,
    );
  });

  testWidgets('shows a saved distribution template', (tester) async {
    final template = _sampleTemplate();
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: _MemoryPlanningRepository(
          initialTemplates: [template],
        ),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantillas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más acciones de ${template.name}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver plantilla'));
    await tester.pumpAndSettle();

    expect(find.text('Mi distribución mensual'), findsNWidgets(2));
    expect(find.text('80% asignado · 2 sobres'), findsNWidgets(2));
    expect(find.text('45%'), findsOneWidget);
    expect(find.text('35%'), findsOneWidget);
    expect(find.text('20.0% sin asignar'), findsOneWidget);
  });

  testWidgets('undo restores a template deleted by swiping', (tester) async {
    final template = _sampleTemplate();
    final repository = _MemoryPlanningRepository(initialTemplates: [template]);
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: repository,
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantillas'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(ValueKey('template-${template.id}')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(repository.templates, isEmpty);
    expect(find.text('Deshacer'), findsOneWidget);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();

    expect(repository.templates, [template]);
    expect(find.text(template.name), findsOneWidget);
  });

  testWidgets('hides future insights and shows QRs under their category', (
    tester,
  ) async {
    final qrRepository = _MemoryCategoryQrRepository([
      CategoryQr(
        id: 'qr-rent',
        categoryId: 'income-salary',
        alias: 'QR alquiler',
        bank: 'Banco Unión',
        imagePath: '/missing/qr.png',
        expirationDate: DateTime.now().add(const Duration(days: 3)),
      ),
    ]);
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: qrRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('QRs por vencer'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Insights del mes'), findsNothing);
    expect(find.text('Análisis'), findsNothing);
    expect(find.text('QRs por vencer'), findsOneWidget);
    expect(find.text('QR alquiler'), findsOneWidget);

    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categorías'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Acciones de Salario'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrar QRs (1)'));
    await tester.pumpAndSettle();
    expect(find.text('QRs · Salario'), findsOneWidget);
    expect(find.text('QR alquiler'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('QR').last);
    await tester.pumpAndSettle();
    expect(find.text('QR alquiler'), findsOneWidget);
    expect(find.textContaining('Banco Unión'), findsOneWidget);
  });

  testWidgets('gallery QR creation starts by selecting a category', (
    tester,
  ) async {
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('QR').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar QR').first);
    await tester.pumpAndSettle();
    expect(find.text('Selecciona una categoría'), findsOneWidget);

    await tester.tap(find.text('Salud'));
    await tester.pumpAndSettle();
    expect(find.text('QRs · Salud'), findsOneWidget);
    expect(find.text('Agregar QR'), findsAtLeastNWidgets(1));
  });

  testWidgets(
    'movements show a static calendar and list without quick actions',
    (tester) async {
      await tester.pumpWidget(
        KabalBootstrap(
          transactionRepository: _MemoryTransactionRepository([_transaction()]),
          planningRepository: _MemoryPlanningRepository(),
          categoryQrRepository: _MemoryCategoryQrRepository(),
        ),
      );
      await tester.pumpAndSettle();
      await _openMovements(tester);

      expect(
        find.text(
          'Calendario de consulta · Próximamente podrás filtrar por día.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Lista'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Calendario de consulta · Próximamente podrás filtrar por día.',
        ),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.text('Todos los días'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Arriendo'), findsOneWidget);
    },
  );

  testWidgets('creates a category from Plan', (tester) async {
    final planningRepository = _MemoryPlanningRepository();
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: planningRepository,
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categorías'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar categoría'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Mascotas');
    await tester.tap(find.text('Guardar').last);
    await tester.pumpAndSettle();

    expect(
      planningRepository.categories.any(
        (category) => category.name == 'Mascotas',
      ),
      isTrue,
    );
  });

  testWidgets('creates a percentage template from Plan', (tester) async {
    final planningRepository = _MemoryPlanningRepository();
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: _MemoryTransactionRepository([]),
        planningRepository: planningRepository,
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantillas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantilla'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Ahorro mensual');
    final savings = find.text('🐷 Ahorro');
    await tester.scrollUntilVisible(
      savings,
      200,
      scrollable: find
          .descendant(
            of: find.descendant(
              of: find.byType(BudgetTemplateEditorDialog),
              matching: find.byType(ListView),
            ),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(savings);
    await tester.pumpAndSettle();
    final savingsRow = find
        .ancestor(of: savings, matching: find.byType(Row))
        .first;
    await tester.enterText(
      find.descendant(of: savingsRow, matching: find.byType(TextField)),
      '25',
    );
    await tester.tap(find.text('Guardar').last);
    await tester.pumpAndSettle();

    expect(planningRepository.templates, hasLength(1));
    expect(planningRepository.templates.single.totalPercentage, 25);
  });

  testWidgets('edits a saved transaction from the movements list', (
    tester,
  ) async {
    final repository = _MemoryTransactionRepository([_transaction()]);
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: repository,
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await _openMovementList(tester, find.byTooltip('Acciones del movimiento'));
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
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: repository,
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await _openMovementList(tester, find.text('Arriendo'));
    await tester.tap(find.text('Arriendo').first);
    await tester.pumpAndSettle();

    expect(find.text('Detalle del movimiento'), findsOneWidget);
    expect(find.text('Vivienda'), findsOneWidget);
    expect(find.text('Fecha'), findsOneWidget);
  });

  testWidgets('confirms deletion of a saved transaction', (tester) async {
    final repository = _MemoryTransactionRepository([_transaction()]);
    await tester.pumpWidget(
      KabalBootstrap(
        transactionRepository: repository,
        planningRepository: _MemoryPlanningRepository(),
        categoryQrRepository: _MemoryCategoryQrRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await _openMovements(tester);
    await _openMovementList(tester, find.byTooltip('Acciones del movimiento'));
    await tester.tap(find.byTooltip('Acciones del movimiento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(repository.entries, isEmpty);
    expect(find.text('No hay movimientos para mostrar.'), findsOneWidget);
  });
}

Future<void> _openMovements(WidgetTester tester) async {
  await tester.tap(find.text('Movimientos').last);
  await tester.pumpAndSettle();
}

Future<void> _openMovementList(WidgetTester tester, Finder target) async {
  await tester.tap(find.text('Lista'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    target,
    300,
    scrollable: find.byType(Scrollable).first,
  );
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
  Future<TransactionEntry> update(TransactionEntry entry) async {
    final index = entries.indexWhere((saved) => saved.id == entry.id);
    entries[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    entries.removeWhere((entry) => entry.id == id);
  }
}

class _MemoryPlanningRepository implements PlanningRepository {
  _MemoryPlanningRepository({
    Iterable<BudgetTemplate> initialTemplates = const [],
  }) : templates = initialTemplates.toList();

  final List<Category> categories = [...defaultCategories];
  final List<BudgetTemplate> templates;

  @override
  Future<List<Category>> getCategories() async => List.of(categories);

  @override
  Future<Category> saveCategory(Category category) async {
    final index = categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
    return category;
  }

  @override
  Future<bool> deleteCategory(String categoryId) async {
    final index = categories.indexWhere((item) => item.id == categoryId);
    if (index == -1) return true;
    if (categories[index].isPredefined) {
      categories[index] = categories[index].copyWith(isArchived: true);
      return false;
    }
    categories.removeAt(index);
    return true;
  }

  @override
  Future<List<BudgetTemplate>> getTemplates() async => List.of(templates);

  @override
  Future<BudgetTemplate> saveTemplate(BudgetTemplate template) async {
    final index = templates.indexWhere((item) => item.id == template.id);
    if (index == -1) {
      templates.add(template);
    } else {
      templates[index] = template;
    }
    return template;
  }

  @override
  Future<void> deleteTemplate(String templateId) async {
    templates.removeWhere((item) => item.id == templateId);
  }
}

BudgetTemplate _sampleTemplate() => const BudgetTemplate(
  id: 'template-monthly',
  name: 'Mi distribución mensual',
  allocations: [
    IncomeAllocation(categoryId: 'expense-savings', percentage: 45),
    IncomeAllocation(categoryId: 'expense-health', percentage: 35),
  ],
);

class _MemoryCategoryQrRepository implements CategoryQrRepository {
  _MemoryCategoryQrRepository([Iterable<CategoryQr> initialQrs = const []])
    : qrs = initialQrs.toList();

  final List<CategoryQr> qrs;

  @override
  Future<List<CategoryQr>> getAll() async => List.of(qrs);

  @override
  Future<CategoryQrSaveResult> save(CategoryQr qr) async {
    final index = qrs.indexWhere((saved) => saved.id == qr.id);
    if (index == -1) {
      qrs.add(qr);
    } else {
      qrs[index] = qr;
    }
    return CategoryQrSaveResult(qr: qr, previousImageRemoved: true);
  }

  @override
  Future<bool> delete(String id) async {
    qrs.removeWhere((qr) => qr.id == id);
    return true;
  }
}
