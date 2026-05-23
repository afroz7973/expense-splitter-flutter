import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';
import 'add_expense_screen.dart';
import 'settle_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final Group group;
  const GroupDetailScreen({super.key, required this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final token = await context.read<AuthProvider>().getValidToken();
      if (token == null) return;
      context.read<GroupProvider>().fetchExpenses(token, widget.group.id);
      context.read<GroupProvider>().fetchBalances(token, widget.group.id);
      context.read<GroupProvider>().connectWebSocket(widget.group.id, token);
    });
  }

  @override
  void dispose() {
    context.read<GroupProvider>().disconnectWebSocket();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              final token = await context.read<AuthProvider>().getValidToken();
              if (token == null) return;
              context.read<GroupProvider>().fetchExpenses(
                token,
                widget.group.id,
              );
              context.read<GroupProvider>().fetchBalances(
                token,
                widget.group.id,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.payment),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettleScreen(group: widget.group),
                ),
              );
              // Refresh after returning from settle screen
              final token = await context.read<AuthProvider>().getValidToken();
              if (token == null) return;
              context.read<GroupProvider>().fetchBalances(
                token,
                widget.group.id,
              );
              context.read<GroupProvider>().fetchExpenses(
                token,
                widget.group.id,
              );
            },
                
          ),
        ],
      ),
      body:
          groupProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  // Balances
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.deepPurple.shade50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Balances',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ...groupProvider.balances.entries.map((e) {
                          final balance = e.value;
                          final amount = double.parse(
                            balance['amount'].toString(),
                          );
                          return ListTile(
                            title: Text(balance['name']),
                            trailing: Text(
                              amount >= 0
                                  ? '+₹${amount.toStringAsFixed(2)}'
                                  : '-₹${amount.abs().toStringAsFixed(2)}',
                              style: TextStyle(
                                color: amount >= 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  // Expenses
                  Expanded(
                    child:
                        groupProvider.expenses.isEmpty
                            ? const Center(child: Text('No expenses yet'))
                            : ListView.builder(
                              itemCount: groupProvider.expenses.length,
                              itemBuilder: (context, index) {
                                final expense = groupProvider.expenses[index];
                                return ListTile(
                                  leading: const Icon(Icons.receipt),
                                  title: Text(expense.category),
                                  subtitle: Text(expense.description),
                                  trailing: Text(
                                    '₹${expense.amount}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
                ],
              ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddExpenseScreen(group: widget.group),
              ),
            ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
