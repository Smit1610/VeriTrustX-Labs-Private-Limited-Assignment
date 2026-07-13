import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:privado_id_wallet_app/core/models/wallet_models.dart';
import 'package:privado_id_wallet_app/core/services/platform_service.dart';

class MockPolygonIdService implements PlatformService {
  static MockPolygonIdService? _instance;
  final _logger = Logger();
  
  // In-memory mock storage
  final List<WalletIdentity> _identities = [];
  final List<WalletClaim> _claims = [];

  MockPolygonIdService._();

  static Future<MockPolygonIdService> getInstance() async {
    if (_instance != null) return _instance!;
    _instance = MockPolygonIdService._();
    return _instance!;
  }

  @override
  Future<WalletIdentity> createIdentity({String? secret}) async {
    _logger.i('[MockPolygonIdService] Creating mock identity...');
    await Future.delayed(const Duration(seconds: 1)); // Simulate network/crypto delay
    
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final identity = WalletIdentity(
      did: 'did:polygonid:polygon:amoy:mock$id',
      publicKey: 'mock_pub_key_$id',
      privateKey: 'mock_priv_key_$id',
      profiles: ['default'],
    );
    _identities.add(identity);
    _logger.i('[MockPolygonIdService] Mock Identity created: ${identity.did}');
    return identity;
  }

  @override
  Future<List<WalletIdentity>> getIdentities() async {
    return _identities;
  }

  @override
  Future<void> removeIdentity({
    required String genesisDid,
    required String privateKey,
  }) async {
    _identities.removeWhere((i) => i.did == genesisDid && i.privateKey == privateKey);
    _claims.clear(); // Removing identity also clears its claims
    _logger.i('[MockPolygonIdService] Mock Identity removed: $genesisDid');
  }

  @override
  Future<List<WalletClaim>> getClaims({
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[MockPolygonIdService] Fetching mock claims for $genesisDid');
    await Future.delayed(const Duration(milliseconds: 500));
    return _claims;
  }

  @override
  Future<dynamic> parseIden3Message(String message) async {
    _logger.i('[MockPolygonIdService] Parsing message...');
    return jsonDecode(message);
  }

  @override
  Future<void> authenticateAndFetchClaims({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[MockPolygonIdService] Fetching credential from mock offer...');
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate parsing the offer and creating a mock claim
    try {
      final body = message['body'] ?? {};
      final credentials = body['credentials'] as List? ?? [];
      
      for (final cred in credentials) {
        final id = cred['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final type = cred['description'] ?? 'MockCredential';
        
        final claim = WalletClaim(
          id: id,
          issuer: message['from']?.toString() ?? 'mock_issuer',
          did: genesisDid,
          state: 'active',
          type: type,
          info: {
            'credentialSubject': {
              'id': genesisDid,
              'mockData': 'This is a mocked credential for web testing.'
            }
          },
        );
        _claims.add(claim);
      }
      _logger.i('[MockPolygonIdService] Mock credential fetched and stored.');
    } catch (e) {
      _logger.e('Failed to parse mock message: $e');
      throw Exception('Invalid mock credential offer');
    }
  }

  @override
  Future<void> removeClaim({
    required String claimId,
    required String genesisDid,
    required String privateKey,
  }) async {
    _claims.removeWhere((c) => c.id == claimId);
  }

  @override
  Future<List<WalletProof>> prove({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[MockPolygonIdService] Generating mock ZK proof...');
    await Future.delayed(const Duration(seconds: 2)); // Simulate ZK generation delay
    
    // Check if we have claims to prove
    if (_claims.isEmpty) {
      throw Exception('No credentials found to generate proof');
    }
    
    final proof = WalletProof(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      circuitId: 'mockCircuitV1',
      proof: {
        'pi_a': ['1', '2', '3'],
        'pi_b': [['1', '2'], ['3', '4']],
        'pi_c': ['1', '2', '3'],
        'protocol': 'groth16'
      },
      pubSignals: {
        'mockSignal': 'verified'
      },
    );
    
    _logger.i('[MockPolygonIdService] Mock Proof generated');
    return [proof];
  }
}
