import 'package:flutter/material.dart';
import '../services/etherscan_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final addressController = TextEditingController(
      text: '0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045');
  double? balance;
  bool loading = false;
  String? error;

  late final EtherscanService _etherscan;

  @override
  void initState() {
    super.initState();
    const apiKey = String.fromEnvironment('ETHERSCAN_API_KEY', defaultValue: '');
    _etherscan = EtherscanService(apiKey);
  }

  Future<void> fetchBalance() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await _etherscan.getEthBalance(addressController.text);
      setState(() => balance = result.toDouble());
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ETH Balance Checker')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter Ethereum Address:'),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : fetchBalance,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Fetch Balance'),
            ),
            const SizedBox(height: 24),
            if (error != null)
              Text(
                error!,
                style: const TextStyle(color: Colors.red),
              ),
            if (balance != null)
              Text(
                'Balance: ${balance!.toStringAsFixed(6)} ETH',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
