import 'dart:io';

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

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      '$databasePath${Platform.pathSeparator}kabal.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            date INTEGER NOT NULL,
            type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
            amount REAL NOT NULL CHECK (amount > 0),
            category TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            qr_image_path TEXT,
            qr_expiration_date INTEGER,
            CHECK ((qr_image_path IS NULL) = (qr_expiration_date IS NULL))
          )
        ''');
      },
    );
  }

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _connection;
    return db.query('transactions', orderBy: 'date DESC');
  }

  Future<Map<String, Object?>?> getById(String id) async {
    final db = await _connection;
    final rows = await db.query(
      'transactions',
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
