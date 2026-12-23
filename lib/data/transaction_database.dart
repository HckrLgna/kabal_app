import 'dart:io';

import 'package:kabal/data/category_record_mapper.dart';
import 'package:kabal/models/category.dart';
import 'package:sqflite/sqflite.dart';

class TransactionDatabase {
  static Future<Database>? _database;

  Future<Database> get _connection async {
    _database ??= _openDatabase();
    try {
      return await _database!;
    } on Exception {
      _database = null;
      rethrow;
    }
  }

  Future<Database> get connection => _connection;

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final database = await openDatabase(
      '$databasePath${Platform.pathSeparator}kabal.db',
      version: 3,
      onCreate: _createSchema,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE transactions ADD COLUMN category_id TEXT',
          );
          await db.execute(
            "ALTER TABLE transactions ADD COLUMN allocations_json TEXT NOT NULL DEFAULT '[]'",
          );
          await _createPlanningTables(db);
        }
        if (oldVersion < 3) {
          await _seedCategories(db);
          await _linkLegacyTransactions(db);
          await _createCategoryQrTable(db);
          await _migrateLegacyQrs(db);
          await _rebuildTransactionsWithoutQr(db);
        }
      },
    );
    await _seedCategories(database);
    await _linkLegacyTransactions(database);
    return database;
  }

  Future<void> _createSchema(Database db, int version) async {
    await _createTransactionsTable(db);
    await _createPlanningTables(db);
    await _createCategoryQrTable(db);
  }

  Future<void> _createTransactionsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        date INTEGER NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount REAL NOT NULL CHECK (amount > 0),
        category TEXT NOT NULL,
        category_id TEXT,
        description TEXT NOT NULL DEFAULT '',
        allocations_json TEXT NOT NULL DEFAULT '[]'
      )
    ''');
  }

  Future<void> _createPlanningTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        emoji TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        uses_envelope INTEGER NOT NULL DEFAULT 0,
        rollover TEXT NOT NULL DEFAULT 'reset',
        is_predefined INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        UNIQUE(name, type)
      )
    ''');
    await db.execute('''
      CREATE TABLE budget_templates (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL COLLATE NOCASE UNIQUE
      )
    ''');
    await db.execute('''
      CREATE TABLE budget_template_categories (
        template_id TEXT NOT NULL
          REFERENCES budget_templates(id) ON DELETE CASCADE,
        category_id TEXT NOT NULL
          REFERENCES categories(id) ON DELETE RESTRICT,
        percentage REAL NOT NULL CHECK (percentage > 0 AND percentage <= 100),
        PRIMARY KEY (template_id, category_id)
      )
    ''');
  }

  Future<void> _createCategoryQrTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE category_qrs (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL
          REFERENCES categories(id) ON DELETE RESTRICT,
        alias TEXT NOT NULL,
        bank TEXT,
        image_path TEXT NOT NULL,
        expiration_date INTEGER
      )
    ''');
  }

  Future<void> _migrateLegacyQrs(DatabaseExecutor db) async {
    await db.execute('''
      INSERT INTO category_qrs (
        id, category_id, alias, bank, image_path, expiration_date
      )
      SELECT
        'legacy-qr-' || transactions.id,
        COALESCE(
          (
            SELECT categories.id FROM categories
            WHERE categories.id = transactions.category_id
            LIMIT 1
          ),
          (
            SELECT categories.id FROM categories
            WHERE categories.name = transactions.category COLLATE NOCASE
              AND categories.type = transactions.type
            LIMIT 1
          )
        ),
        CASE
          WHEN trim(transactions.description) = '' THEN transactions.category
          ELSE transactions.description
        END,
        NULL,
        transactions.qr_image_path,
        transactions.qr_expiration_date
      FROM transactions
      WHERE transactions.qr_image_path IS NOT NULL
    ''');
  }

  Future<void> _rebuildTransactionsWithoutQr(DatabaseExecutor db) async {
    await db.execute('ALTER TABLE transactions RENAME TO transactions_v2');
    await _createTransactionsTable(db);
    await db.execute('''
      INSERT INTO transactions (
        id, date, type, amount, category, category_id, description,
        allocations_json
      )
      SELECT
        id, date, type, amount, category, category_id, description,
        allocations_json
      FROM transactions_v2
    ''');
    await db.execute('DROP TABLE transactions_v2');
  }

  Future<void> _seedCategories(Database db) async {
    final batch = db.batch();
    for (final category in defaultCategories) {
      batch.insert(
        'categories',
        CategoryRecordMapper.toRecord(category),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> _linkLegacyTransactions(Database db) async {
    final categories = await db.query('categories');
    for (final record in categories) {
      await db.update(
        'transactions',
        {'category_id': record['id']},
        where: 'category_id IS NULL AND category = ? AND type = ?',
        whereArgs: [record['name'], record['type']],
      );
    }
  }

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _connection;
    return db.query('transactions', orderBy: 'date DESC');
  }

  Future<Map<String, Object?>?> getCategoryById(String id) async {
    final db = await _connection;
    final rows = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<List<Map<String, Object?>>> getCategoryQrs() async {
    final db = await _connection;
    return db.query('category_qrs', orderBy: 'alias COLLATE NOCASE');
  }

  Future<Map<String, Object?>?> getCategoryQrById(String id) async {
    final db = await _connection;
    final rows = await db.query(
      'category_qrs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> insert(Map<String, Object?> record) async {
    final db = await _connection;
    await db.insert('transactions', record);
  }

  Future<void> insertCategoryQr(Map<String, Object?> record) async {
    final db = await _connection;
    await db.insert('category_qrs', record);
  }

  Future<void> updateCategoryQr(String id, Map<String, Object?> record) async {
    final db = await _connection;
    final count = await db.update(
      'category_qrs',
      record,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) {
      throw StateError('No se encontró el QR $id para actualizar.');
    }
  }

  Future<void> deleteCategoryQr(String id) async {
    final db = await _connection;
    await db.delete('category_qrs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> update(String id, Map<String, Object?> record) async {
    final db = await _connection;
    final count = await db.update(
      'transactions',
      record,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) {
      throw StateError('No se encontró el movimiento $id para actualizar.');
    }
  }

  Future<void> delete(String id) async {
    final db = await _connection;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
