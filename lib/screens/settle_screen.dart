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
  final _amountController = TextEditingController();
  final _paidToController = TextEditingController();
  String? _error;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settle Up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _paidToController,
              decoration: const InputDecoration(labelText: 'Paid To (User ID)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              keyboardType: TextInputType.number,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                if (_amountController.text.isEmpty ||
                    _paidToController.text.isEmpty) {
                  setState(() => _error = 'All fields are required');
                  return;
                }
                final success = await groupProvider.settle(
                  auth.token!,
                  widget.group.id,
                  int.parse(_paidToController.text),
                  _amountController.text,
                );
                if (success && mounted) {
                  Navigator.pop(context);
                } else {
                  setState(() => _error = 'Settlement failed');
                }
              },
              child: const Text('Settle'),
            ),
          ],
        ),
      ),
    );
  }
}
