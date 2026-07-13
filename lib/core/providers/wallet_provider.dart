import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:privado_id_wallet_app/core/models/wallet_models.dart';
import 'package:privado_id_wallet_app/core/services/platform_service.dart';
import 'package:privado_id_wallet_app/core/services/service_factory.dart';

enum WalletStatus { uninitialized, loading, ready, error }

/// Central state holder for the Identity Wallet.
/// Manages SDK init, identity, credentials, and proof lifecycle.
class WalletProvider extends ChangeNotifier {
  // ── State ────────────────────────────────────
  WalletStatus _status = WalletStatus.uninitialized;
  String? _errorMessage;
  WalletIdentity? _identity;
  List<WalletClaim> _claims = [];
  List<WalletProof> _proofs = [];
  bool _isLoadingClaims = false;
  bool _isGeneratingProof = false;

  // ── Secure storage keys ──────────────────────
  static const _kDid = 'wallet_did';
  static const _kPrivateKey = 'wallet_private_key';

  // Secure storage for web doesn't support AndroidOptions, use empty for web
  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  late PlatformService _service;

  // ── Getters ──────────────────────────────────
  WalletStatus get status => _status;
  String? get errorMessage => _errorMessage;
  WalletIdentity? get identity => _identity;
  String? get did => _identity?.did;
  String? get privateKey => _identity?.privateKey;
  List<WalletClaim> get claims => List.unmodifiable(_claims);
  List<WalletProof> get proofs => List.unmodifiable(_proofs);
  bool get isLoadingClaims => _isLoadingClaims;
  bool get isGeneratingProof => _isGeneratingProof;
  bool get hasWallet => _identity != null;

  // ── Init ─────────────────────────────────────

  /// Call once on app startup. Initialises the SDK and restores identity
  /// if one was previously created.
  Future<void> init() async {
    _setStatus(WalletStatus.loading);
    try {
      _service = await ServiceFactory.getService();
      await _restoreIdentity();
      _setStatus(WalletStatus.ready);
    } catch (e) {
      _setError('SDK initialization failed: $e');
    }
  }

  Future<void> _restoreIdentity() async {
    final savedDid = await _storage.read(key: _kDid);
    final savedKey = await _storage.read(key: _kPrivateKey);
    if (savedDid != null && savedKey != null) {
      // Reconstruct a lightweight identity reference
      final identities = await _service.getIdentities();
      final match = identities.where((i) => i.did == savedDid).toList();
      if (match.isNotEmpty) {
        // We store the private key separately for secure retrieval
        _identity = WalletIdentity(
          did: savedDid,
          publicKey: match.first.publicKey,
          privateKey: savedKey,
          profiles: match.first.profiles,
        );
        debugPrint('[WalletProvider] Restored identity: $savedDid');
      } else if (kIsWeb) {
          // On Web mock service might lose identities between reloads due to in-memory, just clear it
          await _storage.delete(key: _kDid);
          await _storage.delete(key: _kPrivateKey);
      }
    }
  }

  // ── Identity ─────────────────────────────────

  /// Creates a new identity, persisting DID + private key securely.
  Future<void> createIdentity({String? secret}) async {
    _setStatus(WalletStatus.loading);
    try {
      _identity = await _service.createIdentity(secret: secret);
      await _storage.write(key: _kDid, value: _identity!.did);
      await _storage.write(key: _kPrivateKey, value: _identity!.privateKey);
      _setStatus(WalletStatus.ready);
    } catch (e) {
      _setError('Failed to create identity: $e');
    }
  }

  /// Removes the wallet and clears all local state.
  Future<void> removeIdentity() async {
    if (_identity == null) return;
    _setStatus(WalletStatus.loading);
    try {
      await _service.removeIdentity(
        genesisDid: _identity!.did,
        privateKey: _identity!.privateKey,
      );
      await _storage.deleteAll();
      _identity = null;
      _claims = [];
      _proofs = [];
      _setStatus(WalletStatus.ready);
    } catch (e) {
      _setError('Failed to remove identity: $e');
    }
  }

  // ── Credentials ───────────────────────────────

  /// Refreshes the credential list from the SDK store.
  Future<void> loadClaims() async {
    if (_identity == null) return;
    _isLoadingClaims = true;
    notifyListeners();
    try {
      _claims = await _service.getClaims(
        genesisDid: _identity!.did,
        privateKey: _identity!.privateKey,
      );
    } catch (e) {
      _setError('Failed to load credentials: $e');
    } finally {
      _isLoadingClaims = false;
      notifyListeners();
    }
  }

  /// Parses an iden3comm message and fetches the credential offer.
  Future<bool> importCredential(String rawMessage) async {
    if (_identity == null) return false;
    _isLoadingClaims = true;
    notifyListeners();
    try {
      final message = await _service.parseIden3Message(rawMessage);
      await _service.authenticateAndFetchClaims(
        message: message,
        genesisDid: _identity!.did,
        privateKey: _identity!.privateKey,
      );
      await loadClaims();
      return true;
    } catch (e) {
      _setError('Failed to import credential: $e');
      return false;
    } finally {
      _isLoadingClaims = false;
      notifyListeners();
    }
  }

  /// Deletes a credential by claim ID.
  Future<void> deleteClaim(String claimId) async {
    if (_identity == null) return;
    try {
      await _service.removeClaim(
        claimId: claimId,
        genesisDid: _identity!.did,
        privateKey: _identity!.privateKey,
      );
      await loadClaims();
    } catch (e) {
      _setError('Failed to delete credential: $e');
    }
  }

  // ── Proof ─────────────────────────────────────

  /// Generates a ZK proof from a raw iden3comm proof request message.
  Future<List<WalletProof>?> generateProof(String rawMessage) async {
    if (_identity == null) return null;
    _isGeneratingProof = true;
    notifyListeners();
    try {
      final message = await _service.parseIden3Message(rawMessage);
      _proofs = await _service.prove(
        message: message,
        genesisDid: _identity!.did,
        privateKey: _identity!.privateKey,
      );
      return _proofs;
    } catch (e) {
      _setError('Failed to generate proof: $e');
      return null;
    } finally {
      _isGeneratingProof = false;
      notifyListeners();
    }
  }

  // ── Internal helpers ──────────────────────────
  void _setStatus(WalletStatus s) {
    _status = s;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _status = WalletStatus.error;
    _errorMessage = msg;
    notifyListeners();
    debugPrint('[WalletProvider] ERROR: $msg');
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
