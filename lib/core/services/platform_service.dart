import 'package:privado_id_wallet_app/core/models/wallet_models.dart';

abstract class PlatformService {
  Future<WalletIdentity> createIdentity({String? secret});
  Future<List<WalletIdentity>> getIdentities();
  Future<void> removeIdentity({
    required String genesisDid,
    required String privateKey,
  });

  Future<List<WalletClaim>> getClaims({
    required String genesisDid,
    required String privateKey,
  });
  
  // We'll use a dynamic or string for the message here so we don't depend on native SDK
  Future<dynamic> parseIden3Message(String message);
  
  Future<void> authenticateAndFetchClaims({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  });

  Future<void> removeClaim({
    required String claimId,
    required String genesisDid,
    required String privateKey,
  });

  Future<List<WalletProof>> prove({
    required dynamic message,
    required String genesisDid,
    required String privateKey,
  });
}
