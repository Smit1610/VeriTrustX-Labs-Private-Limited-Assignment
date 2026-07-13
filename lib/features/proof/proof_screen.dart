import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';

/// Proof generation screen – accepts proof request via QR or JSON paste.
class ProofScreen extends StatefulWidget {
  const ProofScreen({super.key});

  @override
  State<ProofScreen> createState() => _ProofScreenState();
}

class _ProofScreenState extends State<ProofScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _textController = TextEditingController();
  bool _isGenerating = false;
  MobileScannerController? _scannerController;

  // Sample demo proof request (iden3comm ZK proof request)
  static const _sampleRequest = '''
{
  "id": "7f38a193-0918-4a48-9fac-36adfdb8b542",
  "typ": "application/iden3comm-plain-json",
  "type": "https://iden3-communication.io/proofs/1.0/contract-invoke-request",
  "thid": "7f38a193-0918-4a48-9fac-36adfdb8b542",
  "body": {
    "transaction_data": {
      "contract_address": "0xf74d7db2409B86b4E01e9A0E09c2A5e3a4B97E1F",
      "method_id": "b68967e2",
      "chain_id": 80002,
      "network": "polygon-amoy"
    },
    "reason": "age-check",
    "scope": [
      {
        "id": 1,
        "circuitId": "credentialAtomicQuerySigV2OnChain",
        "query": {
          "allowedIssuers": ["*"],
          "context": "https://raw.githubusercontent.com/iden3/claim-schema-vocab/main/schemas/json-ld/kyc-v3.json-ld",
          "credentialSubject": {
            "birthday": {
              "\$lt": 20000101
            }
          },
          "type": "KYCAgeCredential"
        }
      }
    ]
  },
  "from": "did:polygonid:polygon:amoy:2qH7XJEcNfGxSRecQeMQ14xSg9GYoKEDSYrSPM6zw",
  "to": ""
}
''';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: kIsWeb ? 1 : 2, vsync: this);
    if (!kIsWeb) {
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _generateProof(String rawMessage) async {
    if (_isGenerating) return;
    setState(() => _isGenerating = true);
    final provider = context.read<WalletProvider>();
    final proofs = await provider.generateProof(rawMessage);
    if (!mounted) return;
    setState(() => _isGenerating = false);
    if (proofs != null && proofs.isNotEmpty) {
      context.push('/proof/result', extra: {
        'count': proofs.length,
        'proofJson': proofs.first.toString(),
        'message': rawMessage,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Proof generation failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WalletProvider>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Custom app bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generate Proof',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'Zero-knowledge proof generation',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  if (provider.isGeneratingProof)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // How it works
            if (!provider.hasWallet)
              Expanded(child: _NoWalletState())
            else ...[
              _HowItWorksBar(),
              TabBar(
                controller: _tabController,
                tabs: [
                  if (!kIsWeb) const Tab(icon: Icon(Icons.qr_code_scanner), text: 'QR Scan'),
                  const Tab(icon: Icon(Icons.edit_note), text: 'Paste Request'),
                ],
                indicatorColor: AppTheme.primary,
                labelColor: AppTheme.primary,
                unselectedLabelColor: AppTheme.textSecondary,
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    if (!kIsWeb)
                      _ProofQrTab(
                        scannerController: _scannerController!,
                        isGenerating: _isGenerating,
                        onDetect: _generateProof,
                      ),
                    _ProofManualTab(
                      controller: _textController,
                      isGenerating: _isGenerating,
                      onGenerate: () =>
                          _generateProof(_textController.text.trim()),
                      onPasteSample: () =>
                          _textController.text = _sampleRequest,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HowItWorksBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_outlined, color: AppTheme.primary, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Scan a verifier\'s proof request, then prove claims from your credentials '
              'without revealing private data.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofQrTab extends StatelessWidget {
  final MobileScannerController scannerController;
  final bool isGenerating;
  final void Function(String) onDetect;

  const _ProofQrTab({
    required this.scannerController,
    required this.isGenerating,
    required this.onDetect,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(
          controller: scannerController,
          onDetect: (capture) {
            final barcode = capture.barcodes.firstOrNull;
            if (barcode?.rawValue != null) {
              onDetect(barcode!.rawValue!);
            }
          },
        ),
        Center(
          child: Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF4ECDC4), width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Center(
            child: isGenerating
                ? const Column(
                    children: [
                      CircularProgressIndicator(color: Color(0xFF4ECDC4)),
                      SizedBox(height: 12),
                      Text('Generating ZK proof...',
                          style: TextStyle(color: Colors.white)),
                    ],
                  )
                : const Text(
                    'Scan verifier\'s proof request QR',
                    style: TextStyle(color: Colors.white70),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ProofManualTab extends StatelessWidget {
  final TextEditingController controller;
  final bool isGenerating;
  final VoidCallback onGenerate;
  final VoidCallback onPasteSample;

  const _ProofManualTab({
    required this.controller,
    required this.isGenerating,
    required this.onGenerate,
    required this.onPasteSample,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paste an iden3comm proof request JSON.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onPasteSample,
            icon: const Icon(Icons.science_outlined, size: 16),
            label: const Text('Use Demo Request'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            maxLines: 12,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11.5,
              color: AppTheme.textPrimary,
            ),
            decoration: const InputDecoration(
              labelText: 'Proof request JSON',
              hintText: '{"type": "...","body": {...}}',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isGenerating ? null : onGenerate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ECDC4),
              ),
              icon: isGenerating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.verified_user_outlined),
              label: Text(isGenerating ? 'Generating...' : 'Generate ZK Proof'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoWalletState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, color: AppTheme.textSecondary, size: 56),
          const SizedBox(height: 16),
          Text('No wallet found', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Create a wallet first from the Wallet tab.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
