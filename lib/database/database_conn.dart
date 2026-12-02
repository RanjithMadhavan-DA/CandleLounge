// import 'dart:io';

// import 'package:flutter/cupertino.dart';
// import 'package:sqflite/sqflite.dart';
// // import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseConnection {
  static final DatabaseConnection instance = DatabaseConnection._init();

  static Database? _database;
  final String dbName = 'trading_cafe5.db';
  DatabaseConnection._init();

  Future<Database> setDatabase() {
    var database = initDb(dbName);
    return database;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await initDb(dbName);
    return _database!;
  }

  Future<Database> initDb(String filepath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filepath);
    return await openDatabase(path, version: 1, onCreate: _onCreateDb);
  }

  Future<void> _onCreateDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers(
        id TEXT PRIMARY KEY ,
        name TEXT,
        phone TEXT,
        address TEXT,
        imagePath TEXT,
        joinDate TEXT NOT NULL,
  isActive INTEGER DEFAULT 1
      )
    ''');

    await db.execute(
      '''CREATE TABLE IF NOT EXISTS tab_attendence(id TEXT PRIMARY KEY ,
     customerId TEXT,
     date TEXT,
    status TEXT)''',
    );

    await db.execute(
      '''CREATE TABLE IF NOT EXISTS tab_payment(id TEXT PRIMARY KEY ,
     customerId TEXT,
     date TEXT,
    amount REAL,
    type TEXT,
    category TEXT)''',
    );
    // }

    await db.execute('''CREATE TABLE IF NOT EXISTS tab_trade(
    id TEXT PRIMARY KEY,
    customerId TEXT,
    date TEXT,
    tradeTaken TEXT,
    tradeType TEXT,
    entry REAL,
    sl REAL,
    exit REAL,
    qty INTEGER,
    amountInvested REAL,
    output REAL,
    profitLoss TEXT
    )''');
  }
}
