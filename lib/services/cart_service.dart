import 'dart:convert';

import 'package:edepot/models/cart_model.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class CartService {
  final _storage = const FlutterSecureStorage();

  Future<void> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final token = await _storage.read(key: 'token');

    final response = await http.post(
      Uri.parse('$baseUrl/carts'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: {
        'product_id': productId.toString(),
        'quantity': quantity.toString(),
      },
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Gagal menambahkan ke keranjang');
    }
  }

  Future<List<CartModel>> fetchCart({required String token}) async {
    final token = await _storage.read(key: 'token');

    final response = await http.get(
      Uri.parse('$baseUrl/carts'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List data = jsonData['data'];
      return data.map((e) => CartModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data keranjang');
    }
  }

  Future<void> deleteCart(int id) async {
    final token = await _storage.read(key: 'token');

    final response = await http.delete(
      Uri.parse('$baseUrl/carts/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus produk dari keranjang');
    }
  }

  Future<void> updateCartQuantity({
    required int cartId,
    required int quantity,
    required String token,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/carts/$cartId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'quantity': quantity}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal update quantity');
    }
  }
}
