class TransactionDepot {
  final int id;
  final int userId;
  final int totalPrice;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TransactionDetail> transactionDetails;
  final UserModel user;
  final Payment payment;
  final int shippingFee;

  TransactionDepot({
    required this.id,
    required this.userId,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.transactionDetails,
    required this.user,
    required this.payment,
    required this.shippingFee,
  });

  factory TransactionDepot.fromJson(Map<String, dynamic> json) {
    return TransactionDepot(
      id: json['id'],
      userId: json['user_id'],
      totalPrice: json['total_price'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      transactionDetails: (json['transaction_details'] as List)
          .map((e) => TransactionDetail.fromJson(e))
          .toList(),
      user: UserModel.fromJson(json['user']),
      payment: Payment.fromJson(json['payment']),
      shippingFee: json['shipping_fee'] ?? 0,
    );
  }

  TransactionDepot copyWith({
    int? id,
    int? userId,
    int? totalPrice,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TransactionDetail>? transactionDetails,
    UserModel? user,
    Payment? payment,
    int? shippingFee,
  }) {
    return TransactionDepot(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        totalPrice: totalPrice ?? this.totalPrice,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        transactionDetails: transactionDetails ?? this.transactionDetails,
        user: user ?? this.user,
        payment: payment ?? this.payment,
        shippingFee: shippingFee ?? this.shippingFee);
  }
}

class TransactionDetail {
  final int id;
  final int transactionId;
  final int productId;
  final int quantity;
  final int price;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ProductModel product;

  TransactionDetail({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.quantity,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    required this.product,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: json['id'],
      transactionId: json['transaction_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      price: json['price'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      product: ProductModel.fromJson(json['product']),
    );
  }
}

class ProductModel {
  final int id;
  final int userId;
  final String name;
  final String price;
  final UserModel? user;

  ProductModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.price,
    this.user,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      price: json['price'],
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}

class UserModel {
  final int id;
  final String name;
  final String role;
  final String? phone;
  final String address;
  final String email;
  final String? emailVerifiedAt;
  final int isOpen;
  final double? lat;
  final double? long;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    this.phone,
    required this.address,
    required this.email,
    this.emailVerifiedAt,
    required this.isOpen,
    this.lat,
    this.long,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      phone: json['phone'],
      address: json['address'] ?? '',
      email: json['email'] ?? '',
      emailVerifiedAt: json['email_verified_at'],
      isOpen: json['is_open'] ?? 0,
      lat: _parseToDouble(json['lat']),
      long: _parseToDouble(json['long']),
    );
  }
}

double? _parseToDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

class Payment {
  final int id;
  final int transactionId;
  final String status; // ganti nama biar sesuai dengan API
  final String code;
  final int userId;
  final String amount;

  Payment({
    required this.id,
    required this.transactionId,
    required this.status,
    required this.code,
    required this.userId,
    required this.amount,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      transactionId: json['transaction_id'],
      status: json['status'] ?? '', // ✅ pakai 'status'
      code: json['code'] ?? '',
      userId: json['user_id'] ?? 0,
      amount: json['amount'] ?? '0',
    );
  }
}
