import 'package:flutter/material.dart';
import '../models/group.dart';
import '../models/expense.dart';
import '../services/group_service.dart';
import '../services/expense_service.dart';
import '../services/websocket_service.dart';

class GroupProvider extends ChangeNotifier {
  final GroupService _groupService = GroupService();
  final ExpenseService _expenseService = ExpenseService();
  final WebSocketService _wsService = WebSocketService();

  List<Group> _groups = [];
  List<Expense> _expenses = [];
  Map<String, dynamic> _balances = {};
  bool _isLoading = false;
  String? _error;

  List<Group> get groups => _groups;
  List<Expense> get expenses => _expenses;
  Map<String, dynamic> get balances => _balances;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _clearError() => _error = null;

  Future<void> fetchGroups(String token) async {
    _isLoading = true;
    _clearError();
    notifyListeners();
    try {
      _groups = await _groupService.getGroups(token);
    } catch (e) {
      _error = 'Failed to load groups';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchExpenses(String token, int groupId) async {
    _isLoading = true;
    _clearError();
    notifyListeners();
    try {
      _expenses = await _expenseService.getGroupExpenses(token, groupId);
    } catch (e) {
      _error = 'Failed to load expenses';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchBalances(String token, int groupId) async {
    try {
      _balances = await _groupService.getBalances(token, groupId);
    } catch (e) {
      _error = 'Failed to load balances';
    }
    notifyListeners();
  }

  Future<bool> createGroup(String token, String name) async {
    try {
      final group = await _groupService.createGroup(token, name);
      if (group != null) {
        _groups.add(group);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = 'Failed to create group';
      notifyListeners();
    }
    return false;
  }

  Future<bool> createExpense(
    String token,
    int groupId,
    String amount,
    String category,
    String description,
  ) async {
    try {
      return await _expenseService.createExpense(
        token,
        groupId,
        amount,
        category,
        description,
      );
    } catch (e) {
      _error = 'Failed to add expense';
      notifyListeners();
      return false;
    }
  }

  Future<bool> settle(
    String token,
    int groupId,
    int paidToId,
    String amount,
  ) async {
    try {
      return await _expenseService.settle(token, groupId, paidToId, amount);
    } catch (e) {
      _error = 'Failed to record settlement';
      notifyListeners();
      return false;
    }
  }

  void connectWebSocket(int groupId, String token) {
    _wsService.connect(groupId, (data) async {
      print('WS MESSAGE: $data');

      if (data['action'] == 'new_expense') {
        await fetchExpenses(token, groupId);
        await fetchBalances(token, groupId);

        notifyListeners();
      }
    });
  }

  void disconnectWebSocket() {
    _wsService.disconnect();
  }
}
