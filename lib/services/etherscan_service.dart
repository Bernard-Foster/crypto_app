import 'dart:convert';
import 'package:http/http.dart' as http;

class EtherscanService {
  final String apiKey;
  final int chainId; // 1 = Ethereum mainnet

  EtherscanService(this.apiKey, {this.chainId = 1});

  Future<double> getEthBalance(String address) async {
    final uri = Uri.https('api.etherscan.io', '/v2/api', {
      'chainid': '$chainId',
      'module': 'account',
      'action': 'balance',
      'address': address,
      'tag': 'latest',
      'apikey': apiKey,
    });

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }

    final Map<String, dynamic> json = jsonDecode(res.body);

    // v2 usually: {"status":"1","message":"OK","result":"<wei string>"}
    // but be robust to variations.
    final status = (json['status'] ?? '').toString();
    if (status != '1') {
      final msg = json['message'] ?? 'Unknown';
      final result = json['result'] ?? '';
      throw Exception('Etherscan V2 error: $msg ($result)');
    }

    final weiStr = (json['result'] as String).trim();
    final wei = BigInt.parse(weiStr);
    final eth = wei / BigInt.from(10).pow(18);
    return eth;
  }
}
