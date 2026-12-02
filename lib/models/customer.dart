class CustomerModel {
  String id;

  String name;
  String phone;
  String address;
  String imagePath;

  String joinDate;
  bool isActive;

  CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.imagePath,
    required this.joinDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'imagePath': imagePath,
      'joinDate': joinDate,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory CustomerModel.fromJson(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      address: map['address'],
      imagePath: map['imagePath'],
      joinDate: map['joinDate'],
      isActive: (map['isActive'] ?? 1) == 1,
    );
  }
}
