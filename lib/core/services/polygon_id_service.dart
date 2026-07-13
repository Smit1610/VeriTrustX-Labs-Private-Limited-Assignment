import 'package:logger/logger.dart';
import 'package:polygonid_flutter_sdk/sdk/polygon_id_sdk.dart';
import 'package:polygonid_flutter_sdk/common/domain/entities/env_entity.dart';
import 'package:polygonid_flutter_sdk/common/domain/entities/chain_config_entity.dart';
import 'package:polygonid_flutter_sdk/common/domain/entities/did_method_entity.dart';
import 'package:privado_id_wallet_app/core/models/wallet_models.dart';
import 'package:privado_id_wallet_app/core/services/platform_service.dart';

/// Singleton wrapper around [PolygonIdSdk] that provides clean, typed
/// access to identity, credential, and proof operations for Mobile.
class PolygonIdService implements PlatformService {
  static PolygonIdService? _instance;
  late final PolygonIdSdk _sdk;
  final _logger = Logger();

  PolygonIdService._();

  static Future<PolygonIdService> getInstance() async {
    if (_instance != null) return _instance!;
    _instance = PolygonIdService._();
    await _instance!._init();
    return _instance!;
  }

  Future<void> _init() async {
    // Initialize the SDK with Polygon Amoy testnet environment
    await PolygonIdSdk.init(
      env: EnvEntity(
        pushUrl: 'https://push-staging.polygonid.com/api/v1',
        ipfsUrl: 'https://ipfs.io/',
        chainConfigs: {
          '80002': ChainConfigEntity(
            blockchain: 'polygon',
            network: 'amoy',
            rpcUrl: 'https://rpc-amoy.polygon.technology/',
            stateContractAddr: '0x1a4cC30f2aA0377b0c3bc9848766D90cb4404124',
          ),
        },
        didMethods: [
          DidMethodEntity(
            name: 'polygonid',
            blockchain: 'polygon',
            network: 'amoy',
            networkFlag: '0b01000010',
            methodByte: '0b00000001',
            chainID: '80002',
          ),
        ],
      ),
    );
    _sdk = PolygonIdSdk.I;
    _logger.i('[PolygonIdService] SDK initialized on polygon:amoy');
  }

  // ──────────────────────────────────────────────
  // IDENTITY
  // ──────────────────────────────────────────────

  @override
  Future<WalletIdentity> createIdentity({String? secret}) async {
    _logger.i('[PolygonIdService] Creating identity...');
    final identity = await _sdk.identity.addIdentity(secret: secret);
    _logger.i('[PolygonIdService] Identity created: ${identity.did}');
    return WalletIdentity(
      did: identity.did,
      publicKey: identity.publicKey,
      privateKey: identity.privateKey,
      profiles: identity.profiles,
    );
  }

  @override
  Future<List<WalletIdentity>> getIdentities() async {
    final identities = await _sdk.identity.getIdentities();
    return identities.map((i) => WalletIdentity(
      did: i.did,
      publicKey: i.publicKey,
      privateKey: 'hidden', // the SDK doesn't return private key in list
      profiles: i.profiles,
    )).toList();
  }

  @override
  Future<void> removeIdentity({
    required String genesisDid,
    required String privateKey,
  }) async {
    await _sdk.identity.removeIdentity(
      genesisDid: genesisDid,
      privateKey: privateKey,
    );
    _logger.i('[PolygonIdService] Identity removed: $genesisDid');
  }

  // ──────────────────────────────────────────────
  // CREDENTIALS
  // ──────────────────────────────────────────────

  @override
  Future<List<WalletClaim>> getClaims({
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[PolygonIdService] Fetching claims for $genesisDid');
    final claims = await _sdk.credential.getClaims(
      genesisDid: genesisDid,
      privateKey: privateKey,
    );
    
    return claims.map((c) => WalletClaim(
      id: c.id,
      issuer: c.issuer,
      did: c.did,
      state: c.state.name,
      expiration: c.expiration,
      type: c.type,
      info: c.info,
    )).toList();
  }

  @override
  Future<dynamic> parseIden3Message(String message) async {
    return await _sdk.iden3comm.getIden3Message(message: message);
  }

  @override
  Future<void> authenticateAndFetchClaims({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[PolygonIdService] Fetching credential from offer...');
    await _sdk.iden3comm.authenticate(
      message: message,
      genesisDid: genesisDid,
      privateKey: privateKey,
    );
    _logger.i('[PolygonIdService] Credential fetched and stored.');
  }

  @override
  Future<void> removeClaim({
    required String claimId,
    required String genesisDid,
    required String privateKey,
  }) async {
    await _sdk.credential.removeClaim(
      claimId: claimId,
      genesisDid: genesisDid,
      privateKey: privateKey,
    );
  }

  // ──────────────────────────────────────────────
  // PROOF
  // ──────────────────────────────────────────────

  @override
  Future<List<WalletProof>> prove({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  }) async {
    _logger.i('[PolygonIdService] Generating ZK proof...');
    final proofs = await _sdk.iden3comm.getProofs(
      genesisDid: genesisDid,
      privateKey: privateKey,
      message: message,
    );
    _logger.i('[PolygonIdService] Proof generated: ${proofs.length} proof(s)');
    
    return proofs.map((p) => WalletProof(
      id: p.id,
      circuitId: p.circuitId,
      proof: p.proof,
      pubSignals: p.pubSignals,
    )).toList();
  }
}
