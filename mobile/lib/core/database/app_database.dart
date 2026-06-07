import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'finora.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  // --- abertura do banco ---
  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        // Habilita foreign keys no SQLite
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // --- cria o banco ---
  Future<void> _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      await _createCategories(txn);
      await _createTransactions(txn);
      await _createSettings(txn);
      await _seedCategories(txn);
      await _seedSettings(txn);
      if (kDebugMode) {
        await _seedTransactionsDebug(txn);
      }
    });
  }

  // --- tabelas (categorias) ---
  Future<void> _createCategories(DatabaseExecutor db) => db.execute('''
    CREATE TABLE ${DbTables.categories} (
      ${CategoryColumns.id}    TEXT PRIMARY KEY,
      ${CategoryColumns.name}  TEXT NOT NULL,
      ${CategoryColumns.icon}  TEXT NOT NULL,
      ${CategoryColumns.color} TEXT NOT NULL,
      ${CategoryColumns.type}  TEXT NOT NULL DEFAULT 'both'
    )
  ''');

  // --- tabelas (transações) ---
  Future<void> _createTransactions(DatabaseExecutor db) => db.execute('''
    CREATE TABLE ${DbTables.transactions} (
      ${TransactionColumns.id}            TEXT PRIMARY KEY,
      ${TransactionColumns.title}         TEXT NOT NULL,
      ${TransactionColumns.amount}        REAL NOT NULL,
      ${TransactionColumns.type}          TEXT NOT NULL,
      ${TransactionColumns.categoryId}    TEXT NOT NULL
        REFERENCES ${DbTables.categories}(${CategoryColumns.id}),
      ${TransactionColumns.date}          TEXT NOT NULL,
      ${TransactionColumns.notes}         TEXT,
      ${TransactionColumns.paymentMethod} TEXT,
      ${TransactionColumns.createdAt}     TEXT NOT NULL
    )
  ''');

  // --- tabelas (configurações) ---
  Future<void> _createSettings(DatabaseExecutor db) => db.execute('''
    CREATE TABLE ${DbTables.settings} (
      ${SettingsColumns.key}   TEXT PRIMARY KEY,
      ${SettingsColumns.value} TEXT NOT NULL
    )
  ''');

  // --- seed (categorias) ---
  Future<void> _seedCategories(DatabaseExecutor db) async {
    // codePoints dos ícones (Material Icons)
    const seeds = [
      // id,                    nome,           codePoint,   color,      type
      ('cat_alimentacao', 'Alimentação', 'Alimentação', '#F59E0B', 'expense'),
      ('cat_transporte', 'Transporte', 'Transporte', '#3B82F6', 'expense'),
      ('cat_moradia', 'Moradia', 'Moradia', '#8B5CF6', 'expense'),
      ('cat_lazer', 'Lazer', 'Lazer', '#EC4899', 'expense'),
      ('cat_saude', 'Saúde', 'Saúde', '#E03E3E', 'expense'),
      ('cat_educacao', 'Educação', 'Educação', '#0EA5A4', 'expense'),
      ('cat_salario', 'Salário', 'Salário', '#0D9F6E', 'income'),
      ('cat_freelance', 'Freelance', 'Freelance', '#5E4AE3', 'income'),
      (
        'cat_transferencia',
        'Transferência',
        'Transferência',
        '#64748B',
        'both',
      ),
      ('cat_outros', 'Outros', 'Outros', '#9AA3B2', 'both'),
    ];

    for (final (id, name, icon, color, type) in seeds) {
      await db.insert(DbTables.categories, {
        CategoryColumns.id: id,
        CategoryColumns.name: name,
        CategoryColumns.icon: icon,
        CategoryColumns.color: color,
        CategoryColumns.type: type,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // --- seed (teste de população) ---
  Future<void> _seedTransactionsDebug(DatabaseExecutor db) async {
    final now = DateTime.now();

    final transactions = [
      (
        'Compra Mercado',
        350.90,
        'expense',
        'cat_alimentacao',
        'PIX',
        now.subtract(const Duration(days: 1)),
      ),

      (
        'Gasolina',
        180.00,
        'expense',
        'cat_transporte',
        'Cartão',
        now.subtract(const Duration(days: 2)),
      ),

      (
        'Academia',
        89.90,
        'expense',
        'cat_saude',
        'PIX',
        now.subtract(const Duration(days: 3)),
      ),

      (
        'Conta de Luz',
        145.50,
        'expense',
        'cat_moradia',
        'Débito',
        now.subtract(const Duration(days: 5)),
      ),

      (
        'Netflix',
        39.90,
        'expense',
        'cat_lazer',
        'Cartão',
        now.subtract(const Duration(days: 6)),
      ),

      (
        'Bolsa Universidade',
        1200.00,
        'income',
        'cat_salario',
        'TED',
        now.subtract(const Duration(days: 7)),
      ),

      (
        'Salário',
        3500.00,
        'income',
        'cat_salario',
        'Folha',
        now.subtract(const Duration(days: 10)),
      ),

      (
        'Freelance Site',
        850.00,
        'income',
        'cat_freelance',
        'PIX',
        now.subtract(const Duration(days: 12)),
      ),
    ];

    for (var i = 0; i < transactions.length; i++) {
      final (title, amount, type, categoryId, paymentMethod, date) =
          transactions[i];

      await db.insert(DbTables.transactions, {
        TransactionColumns.id:
            'debug_${DateTime.now().millisecondsSinceEpoch}_$i',
        TransactionColumns.title: title,
        TransactionColumns.amount: amount,
        TransactionColumns.type: type,
        TransactionColumns.categoryId: categoryId,
        TransactionColumns.date: date.toIso8601String(),
        TransactionColumns.paymentMethod: paymentMethod,
        TransactionColumns.createdAt: date.toIso8601String(),
      });
    }
  }

  // Future<void> _seedTransactionsDebug(DatabaseExecutor db) async {
  //   final now = DateTime.now();

  //   const categories = [
  //     'cat_alimentacao',
  //     'cat_transporte',
  //     'cat_moradia',
  //     'cat_lazer',
  //     'cat_saude',
  //     'cat_educacao',
  //   ];

  //   for (var i = 0; i < 200; i++) {
  //     final category = categories[i % categories.length];

  //     await db.insert(DbTables.transactions, {
  //       TransactionColumns.id: 'mock_$i',
  //       TransactionColumns.title: 'Transação $i',
  //       TransactionColumns.amount: (i + 1) * 12.5,
  //       TransactionColumns.type: i % 4 == 0 ? 'income' : 'expense',
  //       TransactionColumns.categoryId: category,
  //       TransactionColumns.date: now
  //           .subtract(Duration(days: i))
  //           .toIso8601String(),
  //       TransactionColumns.paymentMethod: 'PIX',
  //       TransactionColumns.createdAt: now
  //           .subtract(Duration(days: i))
  //           .toIso8601String(),
  //     });
  //   }
  // }

  // --- seed (configurações) ---
  Future<void> _seedSettings(DatabaseExecutor db) async {
    final defaults = {
      'biometria_enabled': 'false',
      'theme_mode': 'system',
      'currency': 'BRL',
    };

    for (final entry in defaults.entries) {
      await db.insert(DbTables.settings, {
        SettingsColumns.key: entry.key,
        SettingsColumns.value: entry.value,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  // --- migração futura ---
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Exemplo de migração futura:
    // if (oldVersion < 2) { await db.execute('ALTER TABLE ...'); }
  }

  // --- utilitarios ---

  // --- fecha o banco ---
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
