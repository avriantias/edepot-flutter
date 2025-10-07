import 'package:edepot/models/product_model.dart';

class CartModel {
  final int id;
  final int userId;
  final int productId;
  int quantity;
  final double price;
  final ProductModel? product;

  CartModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.product,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id'],
      userId: json['user_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      product: json['product'] != null
          ? ProductModel.fromCartJson(json['product']) // GUNAKAN INI
          : null,
    );
  }

  CartModel copyWith({
    int? id,
    int? userId,
    int? productId,
    int? quantity,
    double? price,
    ProductModel? product,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      product: product ?? this.product,
    );
  }
}
