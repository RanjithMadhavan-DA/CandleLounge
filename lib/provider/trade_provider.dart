import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';/
import '../repository/repo.dart';
import '../models/trade.dart';
// import 'package:sqflite/sqflite.dart';
// import '../database/database_conn.dart';

class TradeProvider with ChangeNotifier {
  // DatabaseConnection _databaseConnection = DatabaseConnection.instance;
  Repository repository = Repository();

  List<TradeModel> _trade = [];
  List<TradeModel> _tempTrade = [];
  List<TradeModel> get trade => _trade;
  List<TradeModel> get temppTrade => _tempTrade;
  String table = 'tab_trade';

  Future<void> addTrade(TradeModel model) async {
    print('inside add function in provider');
    final cu = model.toJson();
    // await repository.insertItems(table, cu);
    final result = await repository.insertItems(table, cu);
    print("Insert Result: $result");
    print('added to repo');
    _trade.add(model);
    //  print("Adding Payment: ${payment.category}");

    notifyListeners();
  }

  Future<void> loadTrades() async {
    final data = await repository.readItems(table);
    _trade = data.map<TradeModel>((e) => TradeModel.fromJson(e)).toList();
    _tempTrade = List.from(_trade);
    notifyListeners();
  }

  Future<void> loadTradeById(String id) async {
    // // isLoading = true;
    // notifyListeners();n
    // final db = await _databaseConnection;

    final data = await repository.readTradeByCustomer(
      table,
      id,
    ); //read from database
    _trade = data.map<TradeModel>((e) => TradeModel.fromJson(e)).toList();
    _tempTrade = List.from(_trade);
    notifyListeners();
  }

  int get profitCount {
    return _trade.where((e) => e.profitLoss == "Profit").length;
  }

  int get lossCount {
    return _trade.where((e) => e.profitLoss == "Loss").length;
  }

  double get totalProfit {
    return _trade
        .where((e) => (e.output ?? 0) > 0)
        .fold(0.0, (sum, item) => sum + (item.output ?? 0));
  }

  double get totalLoss {
    return _trade
        .where((e) => (e.output ?? 0) < 0)
        .fold(0.0, (sum, item) => sum + (item.output ?? 0).abs());
  }

  Future<void> updateTrade(TradeModel model) async {
    await repository.updateItems(table, model.toJson());

    final index = _trade.indexWhere((e) => e.id == model.id);

    if (index != -1) {
      _trade[index] = model;
    }

    notifyListeners();
  }
  // Future<void> searchCustomer(String name) async {
  //   final items = await repository.searchName(name);

  //   _trade = items; // update state
  //   notifyListeners(); // update UI
  // }
}
