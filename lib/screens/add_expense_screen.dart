import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';
import 'receipt_scanner_screen.dart';

class AddExpenseScreen extends StatefulWidget {
  final Group group;
  const AddExpenseScreen({super.key, required this.group});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Food';
  String? _error;

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items:
                  _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReceiptScannerScreen(),
                  ),
                );
                if (result != null) {
                  setState(() {
                    _amountController.text = result['amount'];
                    _selectedCategory = result['category'];
                  });
                }
              },
              icon: const Icon(Icons.document_scanner),
              label: const Text('Scan Receipt'),
            ),
            
            groupProvider.isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                  onPressed: () async {
                    final amountText = _amountController.text.trim();
                    if (amountText.isEmpty) {
                      setState(() => _error = 'Amount is required');
                      return;
                    }
                    final amount = double.tryParse(amountText);
                    if (amount == null || amount <= 0) {
                      setState(
                        () => _error = 'Enter a valid amount greater than 0',
                      );
                      return;
                    }
                    final success = await groupProvider.createExpense(
                      auth.token!,
                      widget.group.id,
                      amountText,
                      _selectedCategory,
                      _descriptionController.text.trim(),
                    );
                    if (success && mounted) {
                      Navigator.pop(context);
                    } else {
                      setState(() => _error = 'Failed to add expense');
                    }
                  },
                  child: const Text('Add Expense'),
                ),
          ],
        ),
      ),
    );
  }
}
