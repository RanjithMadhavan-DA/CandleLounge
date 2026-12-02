class AttendenceModel {
  String id;
  String customerId;
  String date;
  String status;

  AttendenceModel({
    required this.id,
    required this.customerId,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {'id': id, 'customerId': customerId, 'date': date, 'status': status};
  }

  factory AttendenceModel.fromJson(Map<String, dynamic> map) {
    return AttendenceModel(
      id: map['id'],
      customerId: map['customerId'],
      date: map['date'],
      status: map['status'],
    );
  }
}
