class WalletIdentity {
  final String did;
  final String publicKey;
  final String privateKey;
  final List<String> profiles;

  WalletIdentity({
    required this.did,
    required this.publicKey,
    required this.privateKey,
    required this.profiles,
  });
}

class WalletClaim {
  final String id;
  final String issuer;
  final String did;
  final String state;
  final String? expiration;
  final dynamic type;
  final Map<String, dynamic> info;

  WalletClaim({
    required this.id,
    required this.issuer,
    required this.did,
    required this.state,
    this.expiration,
    required this.type,
    required this.info,
  });
}

class WalletProof {
  final String id;
  final String circuitId;
  final Map<String, dynamic> proof;
  final Map<String, dynamic> pubSignals;

  WalletProof({
    required this.id,
    required this.circuitId,
    required this.proof,
    required this.pubSignals,
  });
}
