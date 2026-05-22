import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  bool _isScanning = false;
  String? _scannedAmount;
  String? _scannedCategory;

  final Map<String, List<String>> _categoryKeywords = {
    'Food': [
      'restaurant',
      'cafe',
      'swiggy',
      'zomato',
      'pizza',
      'hotel',
      'food',
    ],
    'Transport': ['uber', 'ola', 'petrol', 'fuel', 'metro', 'cab', 'taxi'],
    'Shopping': ['mall', 'amazon', 'flipkart', 'store', 'mart', 'shop'],
    'Entertainment': ['movie', 'pvr', 'inox', 'netflix', 'game', 'cinema'],
  };

  Future<void> _scanReceipt() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    setState(() => _isScanning = true);

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = TextRecognizer();
      final recognized = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final text = recognized.text.toLowerCase();

      // Extract amount
      final amountRegex = RegExp(
        r'(?:total|amount|₹|rs\.?)\s*:?\s*(\d+\.?\d*)',
      );
      final match = amountRegex.firstMatch(text);
      final amount = match?.group(1);

      // Detect category
      String category = 'Other';
      for (final entry in _categoryKeywords.entries) {
        if (entry.value.any((keyword) => text.contains(keyword))) {
          category = entry.key;
          break;
        }
      }

      setState(() {
        _scannedAmount = amount;
        _scannedCategory = category;
        _isScanning = false;
      });

      if (mounted) {
        Navigator.pop(context, {'amount': amount ?? '', 'category': category});
      }
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to scan receipt')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Receipt')),
      body: Center(
        child:
            _isScanning
                ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Scanning receipt...'),
                  ],
                )
                : ElevatedButton.icon(
                  onPressed: _scanReceipt,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Open Camera'),
                ),
      ),
    );
  }
}
