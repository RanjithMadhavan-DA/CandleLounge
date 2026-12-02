enum PaymentMethod { Cash, Upi, Card, NetBanking, NotPaid }

class PaymentModel {
  String id;
  String customerId;
  String date;
  double amount;
  PaymentMethod type;
  String category;

  PaymentModel({
    required this.id,
    required this.customerId,
    required this.date,
    required this.amount,
    required this.type,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'date': date,
      'amount': amount,
      'type': type.name,
      'category': category,
    };
  }

  factory PaymentModel.fromJson(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      customerId: map['customerId'],
      date: map['date'],
      amount: (map['amount'] as num).toDouble(),
      type: PaymentMethod.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PaymentMethod.NotPaid,
      ),
      category: map['category'],
    );
  }
}
//  paymentMethod: PaymentMethod.values.firstWhere(
//         (e) => e.name == json['paymentMethod'],
//         orElse: () => PaymentMethod.cash,
//       ),