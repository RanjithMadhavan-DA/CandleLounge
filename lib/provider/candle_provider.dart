import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';/
import '../repository/repo.dart';
import '../models/customer.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_conn.dart';

class CandleProvider with ChangeNotifier {
  // DatabaseConnection _databaseConnection = DatabaseConnection.instance;
  Repository repository = Repository();

  List<CustomerModel> _customer = [];
  List<CustomerModel> _tempCustomer = [];
  List<CustomerModel> get customer => _customer;
  String table = 'customers';
//...INSERT CUSTOMER
  Future<void> addCustomer(CustomerModel model) async {
    print('inside add function in provider');
    final cu = model.toJson();
    await repository.insertItems(table, cu);
    _customer.add(model);
    notifyListeners();
  }
//....LOAD ALL CUSTOMERS
  Future<void> loadCustomer() async {
    final data = await repository.readItems(table);
    _customer = data
        .map<CustomerModel>((e) => CustomerModel.fromJson(e))
        .toList();
    _tempCustomer = List.from(_customer);
    notifyListeners();
  }

//.....LOAD CIUSTOMER BY ID
  Future<void> loadCustomerById(String id) async {
    // // isLoading = true;
    // notifyListeners();n
    // final db = await _databaseConnection;

    final data = await repository.readID(table, id); //read from database
    _customer = data
        .map<CustomerModel>((e) => CustomerModel.fromJson(e))
        .where((t) => t.id == id)
        .toList();
    notifyListeners();
  }
//....SEARCH QUERY
  Future<void> searchCustomer(String name) async {
    final items = await repository.searchName(name);

    _customer = items; // update state
    notifyListeners(); // update UI
  }

  //...UPDATE QUERY

  Future<void> updateCustomer(CustomerModel customer) async {
    await repository.updateItems(table, customer.toJson());

    final index = _customer.indexWhere((e) => e.id == customer.id);

    if (index != -1) {
      _customer[index] = customer;
    }

    notifyListeners();
  }
}
