class ProductModel {
  final int id;
  final String name;
  final String price;
  final UserModel user;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.user,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      user: UserModel.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory ProductModel.fromCartJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      price: json['price'] ?? '0',
      user: json['user'] != null
          ? UserModel.fromJson(json['user'])
          : UserModel(id: 0, name: '', email: ''),
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final double? lat;
  final double? long;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.lat,
    this.long,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      lat: _parseToDouble(json['lat']),
      long: _parseToDouble(json['long']),
    );
  }
}

// Tambahkan helper method ini (bisa di bawah UserModel)
double? _parseToDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
