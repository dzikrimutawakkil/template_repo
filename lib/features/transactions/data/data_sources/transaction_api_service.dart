import 'dart:convert';

import 'package:financial_tracker/core/constants/constants.dart';
import 'package:financial_tracker/features/transactions/data/models/transaction_model.dart';
import 'package:http/http.dart';

abstract class TransactionApiService {
  Future <List<TransactionModel>> getTransaction();
  Future<void> createTransaction(Map<String, dynamic> transactionData);
}

class TransactionApiServiceImpl implements TransactionApiService {
  final Client client;

  TransactionApiServiceImpl({required this.client});

  @override
  Future<void> createTransaction(Map<String, dynamic> transactionData) async {
    try {
      print('TransactionApiService: Creating transaction data=$transactionData');

      final response = await client.post(
        Uri.parse("${Urls.baseUrl}/transactions"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(transactionData),
      );

        print('TransactionApiService: Create transaction response status=${response.statusCode} body=${response.body}');

      if (response.statusCode != 201) {
        throw Exception("Failed to create transaction: ${response.statusCode}");
      }
    } catch (e, st) {
      print('TransactionApiService: Error creating transaction: $e\n$st');
      rethrow;
    }
  }

  @override
  Future<List<TransactionModel>> getTransaction() async {
    try {
      print('TransactionApiService: Fetching transactions');

      final response = await client.get(
        Uri.parse("${Urls.baseUrl}/transactions"),
        headers: {
          'Content-Type': 'application/json',
        },
      );

        print('TransactionApiService: Get transactions response status=${response.statusCode} body=${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List data = body['data'] as List;
        print('TransactionApiService: Parsed transactions count=${data.length}');
        return data
            .map((transaction) =>
                TransactionModel.fromJson(transaction as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception("Failed to load transactions: ${response.statusCode}");
      }
    } catch (e, st) {
      print('TransactionApiService: Error fetching transactions: $e\n$st');
      rethrow;
    }
  }
}