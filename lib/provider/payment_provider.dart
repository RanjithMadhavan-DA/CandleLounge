import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';/
import '../repository/repo.dart';
import '../models/payments.dart';
// import 'package:sqflite/sqflite.dart';
// import '../database/database_conn.dart';

class PaymentProvider with ChangeNotifier {
  // DatabaseConnection _databaseConnection = DatabaseConnection.instance;
  Repository repository = Repository();

  List<PaymentModel> _payment = [];
  List<PaymentModel> _tempPayment = [];
  List<PaymentModel> get payment => _payment;
  List<PaymentModel> get temppayment => _tempPayment;
  String table = 'tab_payment';

  Future<void> addPayment(PaymentModel model) async {
    print('inside add function in provider');
    final cu = model.toJson();
    // await repository.insertItems(table, cu);
    final result = await repository.insertItems(table, cu);
    print("Insert Result: $result");
    print('added to repo');
    _payment.add(model);
    //  print("Adding Payment: ${payment.category}");

    notifyListeners();
  }

  Future<void> loadPayments() async {
    final data = await repository.readItems(table);
    _payment = data.map<PaymentModel>((e) => PaymentModel.fromJson(e)).toList();
    _tempPayment = List.from(_payment);
    notifyListeners();
  }

  Future<void> loadPaymentById(String id) async {
    // // isLoading = true;
    // notifyListeners();n
    // final db = await _databaseConnection;

    final data = await repository.readPaymentByCustomer(
      id,
    ); //read from database
    _payment = data.map<PaymentModel>((e) => PaymentModel.fromJson(e)).toList();
    _tempPayment = List.from(_payment);
    notifyListeners();
  }

  int get paidCount {
    return _payment.where((e) => e.category == "Paid").length;
  }

  int get pendingCount {
    return _payment.where((e) => e.category == "Pending").length;
  }

  double get totalPayment {
    return _payment
        .where((e) => e.category == "Paid")
        .fold(0.0, (sum, item) => sum + (item.amount ?? 0));
  }

  double get totalPending {
    return _payment
        .where((e) => e.category == "Pending")
        .fold(0.0, (sum, item) => sum + (item.amount ?? 0));
  }

  Future<void> updatePayment(PaymentModel model) async {
    await repository.updateItems(table, model.toJson());

    final index = _payment.indexWhere((e) => e.id == model.id);

    if (index != -1) {
      _payment[index] = model;
    }

    notifyListeners();
  }
  // Future<void> searchCustomer(String name) async {
  //   final items = await repository.searchName(name);

  //   _payment = items; // update state
  //   notifyListeners(); // update UI
  // }
}
