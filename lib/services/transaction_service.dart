import 'package:edepot/models/transaction_model.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TransactionService {
  final storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> checkout(int shippingFee) async {
    final token = await storage.read(key: 'token');

    final response = await http.post(
      Uri.parse('$baseUrl/transactions'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json', // ✅ WAJIB kalau pakai jsonEncode
      },
      body: jsonEncode({
        'shipping_fee': shippingFee,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message']);
    }
  }

  Future<List<Transaction>> fetchTransactions() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/transactions'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'];
      return (data as List).map((json) => Transaction.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch transactions');
    }
  }

  Future<void> updateTransactionStatus(int transactionId, String status) async {
    final token = await storage.read(key: 'token');

    final response = await http.put(
      Uri.parse('$baseUrl/transactions/$transactionId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal update status: ${response.body}');
    }
  }
}
