// To parse this JSON data, do
//
//     final tradeModel = tradeModelFromJson(jsonString);

import 'dart:convert';

TradeModel tradeModelFromJson(String str) =>
    TradeModel.fromJson(json.decode(str));

String tradeModelToJson(TradeModel data) => json.encode(data.toJson());

class TradeModel {
  String id;
  String? customerId;
  String? date;
  String? tradeTaken;
  String? tradeType;
  double? entry;
  double? sl;
  double? exit;
  int? qty;
  double? amountInvested;
  double? output;
  String? profitLoss;

  TradeModel({
    required this.id,
    required this.customerId,
    required this.date,
    required this.tradeTaken,
    required this.tradeType,
    required this.entry,
    required this.sl,
    required this.exit,
    required this.qty,
    required this.amountInvested,
    required this.output,
    required this.profitLoss,
  });

  factory TradeModel.fromJson(Map<String, dynamic> json) => TradeModel(
    id: json["id"],
    customerId: json["customerId"],
    date: json["date"],
    tradeTaken: json["tradeTaken"],
    tradeType: json["tradeType"],
    entry: json["entry"],
    sl: json["sl"],
    exit: json["exit"],
    qty: json["qty"],
    amountInvested: json["amountInvested"],
    output: json["output"],
    profitLoss: json["profitLoss"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "customerId": customerId,
    "date": date,
    "tradeTaken": tradeTaken,
    "tradeType": tradeType,
    "entry": entry,
    "sl": sl,
    "exit": exit,
    "qty": qty,
    "amountInvested": amountInvested,
    "output": output,
    "profitLoss": profitLoss,
  };
}
