import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';

class SettleScreen extends StatefulWidget {
  final Group group;
  const SettleScreen({super.key, required this.group});

  @override
  State<SettleScreen> createState() => _SettleScreenState();
}

class _SettleScreenState extends State<SettleScreen> {
  String? _error;
  String? _selectedUserId;
  String? _selectedUserName;
  String? _selectedAmount;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();
    final balances = groupProvider.balances;

    // Filter users who are owed money (positive balance = you owe them)
    final owedUsers =
        balances.entries
            .where((e) => double.parse(e.value['amount'].toString()) < 0)
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Settle Up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Who do you want to pay?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            owedUsers.isEmpty
                ? const Center(child: Text('No outstanding balances!'))
                : Column(
                  children:
                      owedUsers.map((e) {
                        final name = e.value['name'];
                        final amount = double.parse(
                          e.value['amount'].toString(),
                        );
                        final userId = e.key;
                        return Card(
                          child: ListTile(
                            title: Text(name),
                            subtitle: Text(
                              'You owe ₹${amount.abs().toStringAsFixed(2)}',
                            ),
                            trailing: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedUserId = userId;
                                  _selectedUserName = name;
                                  _selectedAmount = amount
                                      .abs()
                                      .toStringAsFixed(2);
                                });
                              },
                              child: const Text('Settle'),
                            ),
                          ),
                        );
                      }).toList(),
                ),
            if (_selectedUserId != null) ...[
              const SizedBox(height: 24),
              Text(
                'Settling ₹$_selectedAmount with $_selectedUserName',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  print(
                    'Settling with user ID: $_selectedUserId amount: $_selectedAmount',
                  );
                  final success = await groupProvider.settle(
                    auth.token!,
                    widget.group.id,
                    int.parse(_selectedUserId!),
                    _selectedAmount!,
                  );
                  if (success && mounted) {
                    Navigator.pop(context);
                  } else {
                    setState(() => _error = 'Settlement failed');
                  }
                },
                child: const Text('Confirm Settlement'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
