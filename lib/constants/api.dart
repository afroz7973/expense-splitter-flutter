class ApiConstants {
  static const String baseUrl =
      'https://expense-splitter-backend-production-d0a4.up.railway.app/api';
  static const String wsUrl =
      'wss://expense-splitter-backend-production-d0a4.up.railway.app';

  // Auth
  static const String register = '$baseUrl/auth/register/';
  static const String login = '$baseUrl/auth/login/';
  static const String refresh = '$baseUrl/auth/refresh/';

  // Groups
  static const String groups = '$baseUrl/groups/';
  static String groupMembers(int id) => '$baseUrl/groups/$id/members/';
  static String groupBalances(int id) => '$baseUrl/groups/$id/balances/';
  static String groupExpenses(int id) => '$baseUrl/groups/$id/expenses/';
  static String settle(int id) => '$baseUrl/groups/$id/settle/';

  // Expenses
  static const String expenses = '$baseUrl/expenses/';

  // WebSocket
  static String wsGroup(int id) => '$wsUrl/ws/group/$id/';
}
