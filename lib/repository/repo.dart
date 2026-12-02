import 'package:candle/models/customer.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_conn.dart';
// import '../models/customer.dart';

class Repository {
  late DatabaseConnection _databaseConnection;
  Repository() {
    _databaseConnection = DatabaseConnection.instance;
  }

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    } else {
      print("repo move for initDb()");
      _database = await _databaseConnection.setDatabase();
      return _database!;
    }
  }

  insertItems(table, data) async {
    var connection = await database;
    print('inserted');
    return await connection.insert(table, data);
  }

  updateItems(table, model) async {
    var connection = await database;
    print('updated');
    return await connection.update(
      table,
      model,
      where: 'id=?',
      whereArgs: [model['id']],
    );
  }

  readID(table, data) async {
    var connection = await database;
    return await connection.query(table, where: 'id=?', whereArgs: [data]);
  }

  readItems(table) async {
    var connection = await database;
    print('readed');
    return await connection.query(table);
  }

  deleteItems(table, data) async {
    var connection = await database;
    print('deleted');
    return await connection.delete(table, where: 'id=?', whereArgs: [data]);
  }

  ///SEARCH Customer name

  Future<List<CustomerModel>> searchName(String query) async {
    // final db = await databaseConnection.database;
    var connection = await database;

    final data = await connection.query(
      'customers',
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    final items = data.map((e) => CustomerModel.fromJson(e)).toList();

    return items;
    // notifyListeners(); //change to ui
  }

  ///LOAD ATTENDENCE BY CUSTOMER ID
  Future<List<Map<String, dynamic>>> readAttendanceByCustomer(
    String customerId,
  ) async {
    final connection = await database;

    return await connection.query(
      'tab_attendence',
      where: 'customerId = ?',
      whereArgs: [customerId],
    );
  }

  /// LOAD PAYMENTS BY CUSTOMERID
  Future<List<Map<String, dynamic>>> readPaymentByCustomer(
    String customerId,
  ) async {
    final connection = await database;
    return await connection.query(
      'tab_payment',
      where: 'customerId=?',
      whereArgs: [customerId],
    );
  }

  Future<List<Map<String, dynamic>>> readTradeByCustomer(
    table,
    String customerId,
  ) async {
    final connection = await database;
    return await connection.query(
      table,
      where: 'customerId=?',
      whereArgs: [customerId],
    );
  }
}
