import 'dart:convert';

import 'package:edepot/models/product_model.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ProductService {
  final _storage = const FlutterSecureStorage();
  Future<Map<int, List<ProductModel>>> fetchProductsGroupedByUser() async {
    final token = await _storage.read(key: 'token');

    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal fetch produk: ${response.body}');
    }

    final body = jsonDecode(response.body);

    final List products = body['data'];

    // Parsing produk
    final productList = products.map((p) => ProductModel.fromJson(p)).toList();

    // Kelompokkan berdasarkan user.id
    Map<int, List<ProductModel>> grouped = {};
    for (var product in productList) {
      grouped.putIfAbsent(product.user.id, () => []);
      grouped[product.user.id]!.add(product);
    }

    return grouped;
  }

  Future<List<ProductModel>> fetchMyProducts() async {
    final token = await _storage.read(key: 'token');
    final userString = await _storage.read(key: 'user');

    if (userString == null) throw Exception("User tidak ditemukan");

// Decode JSON-nya
    final userMap = jsonDecode(userString);
    final userId = userMap['id'];

    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal fetch produk: ${response.body}');
    }

    final body = jsonDecode(response.body);
    final List products = body['data'];

    final productList = products.map((p) => ProductModel.fromJson(p)).toList();

    // Filter berdasarkan user ID
    return productList.where((p) => p.user.id == userId).toList();
  }

  Future<void> addProduct(String name, int price) async {
    final token = await _storage.read(key: 'token');

    if (token == null) throw Exception("Token tidak ditemukan");

    final response = await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'price': price,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menambah produk: ${response.body}');
    }
  }

  Future<void> updateProduct(int id, String name, int price) async {
    final token = await _storage.read(key: 'token');
    final response = await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'price': price,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal update produk');
    }
  }

  Future<void> deleteProduct(int id) async {
    final token = await _storage.read(key: 'token');
    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      final message =
          jsonDecode(response.body)['message'] ?? 'Gagal menghapus produk';
      throw Exception(message);
    }
  }
}
