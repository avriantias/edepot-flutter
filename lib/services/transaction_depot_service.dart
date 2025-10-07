import 'dart:convert';
import 'package:edepot/models/transaction_depot_model.dart';
import 'package:edepot/shared/share_values.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class TransactionDepotService {
  final storage = const FlutterSecureStorage();
  Future<List<TransactionDepot>> fetchTransactions() async {
    final token = await storage.read(key: 'token');
    final url = Uri.parse('$baseUrl/transactions'); // sesuaikan endpoint
    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token', // sesuaikan dengan token
    });

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      return (body['data'] as List)
          .map((e) => TransactionDepot.fromJson(e))
          .toList();
    } else {
      throw Exception('Gagal mengambil transaksi');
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
