import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api.dart';
import '../models/expense.dart';

class ExpenseService {
  Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<Expense>> getGroupExpenses(String token, int groupId) async {
    final response = await http.get(
      Uri.parse(ApiConstants.groupExpenses(groupId)),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Expense.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createExpense(
    String token,
    int groupId,
    String amount,
    String category,
    String description,
  ) async {
    final response = await http.post(
      Uri.parse(ApiConstants.expenses),
      headers: _headers(token),
      body: jsonEncode({
        'group': groupId,
        'amount': amount,
        'category': category,
        'description': description,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> settle(
    String token,
    int groupId,
    int paidToId,
    String amount,
  ) async {
    final response = await http.post(
      Uri.parse(ApiConstants.settle(groupId)),
      headers: _headers(token),
      body: jsonEncode({'paid_to': paidToId, 'amount': amount}),
    );
    print('SETTLE RESPONSE: ${response.statusCode} ${response.body}');
    return response.statusCode == 200;
  }
}
