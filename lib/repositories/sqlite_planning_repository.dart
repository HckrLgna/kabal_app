import 'dart:convert';

import 'package:kabal/data/category_record_mapper.dart';
import 'package:kabal/data/transaction_database.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/transaction_type.dart';
import 'package:kabal/repositories/planning_repository.dart';
import 'package:sqflite/sqflite.dart';

class SqlitePlanningRepository implements PlanningRepository {
  SqlitePlanningRepository({TransactionDatabase? database})
    : _database = database ?? TransactionDatabase();

  final TransactionDatabase _database;

  @override
  Future<List<Category>> getCategories() async {
    final db = await _database.connection;
    final records = await db.query(
      'categories',
      orderBy: 'type, is_archived, name COLLATE NOCASE',
    );
    return records.map(CategoryRecordMapper.fromRecord).toList(growable: false);
  }

  @override
  Future<Category> saveCategory(Category category) async {
    final name = category.name.trim();
    if (name.isEmpty) {
      throw const PlanningException('El nombre es obligatorio.');
    }
    if (category.usesEnvelope && category.type != TransactionType.expense) {
      throw const PlanningException('Solo los egresos pueden tener sobres.');
    }
    if (category.type == TransactionType.income &&
        category.rollover != CategoryRollover.reset) {
      throw const PlanningException(
        'El arrastre solo aplica a sobres de egreso.',
      );
    }

    final db = await _database.connection;
    final saved = category.copyWith(name: name);
    await db.transaction((transaction) async {
      final duplicates = await transaction.query(
        'categories',
        columns: ['id'],
        where: 'name = ? AND type = ? AND id != ?',
        whereArgs: [name, category.type.name, category.id],
        limit: 1,
      );
      if (duplicates.isNotEmpty) {
        throw const PlanningException(
          'Ya existe una categoría con ese nombre y tipo.',
        );
      }

      final existing = await transaction.query(
        'categories',
        where: 'id = ?',
        whereArgs: [category.id],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        final previous = CategoryRecordMapper.fromRecord(existing.single);
        if (previous.type != saved.type) {
          final transactionsUsingCategory = await transaction.query(
            'transactions',
            columns: ['id'],
            where: 'category_id = ?',
            whereArgs: [category.id],
            limit: 1,
          );
          if (transactionsUsingCategory.isNotEmpty ||
              await _hasAllocationReferences(transaction, category.id)) {
            throw const PlanningException(
              'No se puede cambiar el tipo de una categoría con movimientos o distribuciones guardadas.',
            );
          }
        }
        if (previous.usesEnvelope && !saved.usesEnvelope) {
          if (await _hasTemplateReferences(transaction, category.id) ||
              await _hasAllocationReferences(transaction, category.id)) {
            throw const PlanningException(
              'Quita esta categoría de sus plantillas y distribuciones guardadas antes de desactivar su sobre.',
            );
          }
        }
      }
      final record = CategoryRecordMapper.toRecord(saved);
      if (existing.isEmpty) {
        await transaction.insert('categories', record);
      } else {
        await transaction.update(
          'categories',
          record,
          where: 'id = ?',
          whereArgs: [category.id],
        );
      }
      await transaction.update(
        'transactions',
        {'category': name, 'category_id': category.id},
        where: 'category_id = ?',
        whereArgs: [category.id],
      );
    });
    return saved;
  }

  @override
  Future<bool> deleteCategory(String categoryId) async {
    final db = await _database.connection;
    return db.transaction((transaction) async {
      final records = await transaction.query(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
        limit: 1,
      );
      if (records.isEmpty) return true;
      final category = CategoryRecordMapper.fromRecord(records.single);
      final templateReferences = await transaction.query(
        'budget_template_categories',
        columns: ['template_id'],
        where: 'category_id = ?',
        whereArgs: [categoryId],
        limit: 1,
      );
      if (templateReferences.isNotEmpty) {
        throw const PlanningException(
          'Quita esta categoría de sus plantillas antes de archivarla.',
        );
      }

      final transactionReferences = await transaction.query(
        'transactions',
        columns: ['id'],
        where:
            'category_id = ? OR (category_id IS NULL AND category = ? AND type = ?)',
        whereArgs: [categoryId, category.name, category.type.name],
      );
      final usedByAllocation = await _hasAllocationReferences(
        transaction,
        categoryId,
      );
      final qrReferences = await transaction.query(
        'category_qrs',
        columns: ['id'],
        where: 'category_id = ?',
        whereArgs: [categoryId],
        limit: 1,
      );
      if (category.isPredefined ||
          transactionReferences.isNotEmpty ||
          usedByAllocation ||
          qrReferences.isNotEmpty) {
        await transaction.update(
          'categories',
          {'is_archived': 1},
          where: 'id = ?',
          whereArgs: [categoryId],
        );
        return false;
      }

      await transaction.delete(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );
      return true;
    });
  }

  @override
  Future<List<BudgetTemplate>> getTemplates() async {
    final db = await _database.connection;
    final templates = await db.query(
      'budget_templates',
      orderBy: 'name COLLATE NOCASE',
    );
    final result = <BudgetTemplate>[];
    for (final template in templates) {
      final rows = await db.query(
        'budget_template_categories',
        where: 'template_id = ?',
        whereArgs: [template['id']],
        orderBy: 'category_id',
      );
      result.add(
        BudgetTemplate(
          id: template['id']! as String,
          name: template['name']! as String,
          allocations: rows
              .map(
                (row) => IncomeAllocation(
                  categoryId: row['category_id']! as String,
                  percentage: (row['percentage']! as num).toDouble(),
                ),
              )
              .toList(growable: false),
        ),
      );
    }
    return result;
  }

  @override
  Future<BudgetTemplate> saveTemplate(BudgetTemplate template) async {
    try {
      template.validate();
    } on ArgumentError catch (error) {
      throw PlanningException(error.message.toString());
    }
    final categoryIds = template.allocations
        .map((allocation) => allocation.categoryId)
        .toSet();
    if (categoryIds.length != template.allocations.length) {
      throw const PlanningException(
        'Una categoría solo puede aparecer una vez.',
      );
    }

    final db = await _database.connection;
    await db.transaction((transaction) async {
      final nameConflicts = await transaction.query(
        'budget_templates',
        columns: ['id'],
        where: 'name = ? AND id != ?',
        whereArgs: [template.name.trim(), template.id],
        limit: 1,
      );
      if (nameConflicts.isNotEmpty) {
        throw const PlanningException(
          'Ya existe una plantilla con ese nombre.',
        );
      }

      for (final allocation in template.allocations) {
        final categories = await transaction.query(
          'categories',
          where:
              'id = ? AND type = ? AND uses_envelope = 1 AND is_archived = 0',
          whereArgs: [allocation.categoryId, TransactionType.expense.name],
          limit: 1,
        );
        if (categories.isEmpty) {
          throw const PlanningException(
            'Las plantillas solo pueden incluir categorías activas de egreso con sobre.',
          );
        }
      }

      final existing = await transaction.query(
        'budget_templates',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [template.id],
        limit: 1,
      );
      if (existing.isEmpty) {
        await transaction.insert('budget_templates', {
          'id': template.id,
          'name': template.name.trim(),
        });
      } else {
        await transaction.update(
          'budget_templates',
          {'name': template.name.trim()},
          where: 'id = ?',
          whereArgs: [template.id],
        );
      }
      await transaction.delete(
        'budget_template_categories',
        where: 'template_id = ?',
        whereArgs: [template.id],
      );
      final batch = transaction.batch();
      for (final allocation in template.allocations) {
        batch.insert('budget_template_categories', {
          'template_id': template.id,
          'category_id': allocation.categoryId,
          'percentage': allocation.percentage,
        });
      }
      await batch.commit(noResult: true);
    });
    return template;
  }

  @override
  Future<void> deleteTemplate(String templateId) async {
    final db = await _database.connection;
    await db.delete(
      'budget_templates',
      where: 'id = ?',
      whereArgs: [templateId],
    );
  }

  Future<bool> _hasTemplateReferences(
    Transaction transaction,
    String categoryId,
  ) async {
    final references = await transaction.query(
      'budget_template_categories',
      columns: ['template_id'],
      where: 'category_id = ?',
      whereArgs: [categoryId],
      limit: 1,
    );
    return references.isNotEmpty;
  }

  Future<bool> _hasAllocationReferences(
    Transaction transaction,
    String categoryId,
  ) async {
    final records = await transaction.query(
      'transactions',
      columns: ['allocations_json'],
      where: "type = 'income' AND allocations_json != '[]'",
    );
    for (final record in records) {
      final allocations =
          jsonDecode(record['allocations_json']! as String) as List<dynamic>;
      if (allocations.any(
        (allocation) =>
            (allocation as Map<String, dynamic>)['category_id'] == categoryId,
      )) {
        return true;
      }
    }
    return false;
  }
}
