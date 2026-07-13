import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';

/// Import credential via QR scan or manual paste.
class ImportCredentialScreen extends StatefulWidget {
  const ImportCredentialScreen({super.key});

  @override
  State<ImportCredentialScreen> createState() => _ImportCredentialScreenState();
}

class _ImportCredentialScreenState extends State<ImportCredentialScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _textController = TextEditingController();
  final bool _scanning = true;
  bool _isImporting = false;
  MobileScannerController? _scannerController;

  // Sample demo credential offer (iden3comm format from Privado ID test issuer)
  static const _sampleOffer = '''
{
  "id": "f8aee09f-6ccc-4d4c-9e2c-4f7a9e5b3c11",
  "typ": "application/iden3comm-plain-json",
  "type": "https://iden3-communication.io/credentials/1.0/offer",
  "thid": "f8aee09f-6ccc-4d4c-9e2c-4f7a9e5b3c11",
  "body": {
    "url": "https://issuer-node-ui.polygonid.me/api/v1/agent",
    "credentials": [
      {
        "id": "demo-credential-001",
        "description": "KYCAgeCredential"
      }
    ]
  },
  "from": "did:polygonid:polygon:amoy:2qY71pJ1HneTBSXBnSVt4PzWvABXVBh7e3GXJVbEGe",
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

  Future<void> _importMessage(String rawMessage) async {
    if (_isImporting) return;
    setState(() => _isImporting = true);
    final provider = context.read<WalletProvider>();
    final success = await provider.importCredential(rawMessage);
    if (!mounted) return;
    setState(() => _isImporting = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Credential imported successfully!'),
          backgroundColor: AppTheme.success,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Import failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _pasteSample() {
    _textController.text = _sampleOffer;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Credential'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            if (!kIsWeb) const Tab(icon: Icon(Icons.qr_code_scanner), text: 'QR Scan'),
            const Tab(icon: Icon(Icons.edit_note), text: 'Manual'),
          ],
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          if (!kIsWeb)
            _QrScanTab(
              scannerController: _scannerController!,
              isImporting: _isImporting,
              onDetect: (barcodeValue) => _importMessage(barcodeValue),
            ),
          _ManualInputTab(
            controller: _textController,
            isImporting: _isImporting,
            onImport: () => _importMessage(_textController.text.trim()),
            onPasteSample: _pasteSample,
          ),
        ],
      ),
    );
  }
}

// ── QR Scan Tab ───────────────────────────────────────────────────────

class _QrScanTab extends StatelessWidget {
  final MobileScannerController scannerController;
  final bool isImporting;
  final void Function(String) onDetect;

  const _QrScanTab({
    required this.scannerController,
    required this.isImporting,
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
        // Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.6),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withValues(alpha: 0.6),
              ],
            ),
          ),
        ),
        // Scan frame
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.primary, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                _Corner(top: true, left: true),
                _Corner(top: true, left: false),
                _Corner(top: false, left: true),
                _Corner(top: false, left: false),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Column(
            children: [
              if (isImporting)
                const Column(
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary),
                    SizedBox(height: 12),
                    Text(
                      'Importing credential...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                )
              else
                const Text(
                  'Point camera at an iden3comm\ncredential offer QR code',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
            ],
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            icon: ValueListenableBuilder(
              valueListenable: scannerController,
              builder: (context, state, child) {
                return Icon(
                  state.torchState == TorchState.on ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                );
              },
            ),
            onPressed: () => scannerController.toggleTorch(),
          ),
        ),
      ],
    );
  }
}

class _Corner extends StatelessWidget {
  final bool top;
  final bool left;
  const _Corner({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          border: Border(
            top: top
                ? const BorderSide(color: AppTheme.primary, width: 3)
                : BorderSide.none,
            bottom: !top
                ? const BorderSide(color: AppTheme.primary, width: 3)
                : BorderSide.none,
            left: left
                ? const BorderSide(color: AppTheme.primary, width: 3)
                : BorderSide.none,
            right: !left
                ? const BorderSide(color: AppTheme.primary, width: 3)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

// ── Manual Input Tab ─────────────────────────────────────────────────

class _ManualInputTab extends StatelessWidget {
  final TextEditingController controller;
  final bool isImporting;
  final VoidCallback onImport;
  final VoidCallback onPasteSample;

  const _ManualInputTab({
    required this.controller,
    required this.isImporting,
    required this.onImport,
    required this.onPasteSample,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Paste an iden3comm credential offer JSON message below.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          // Sample button
          OutlinedButton.icon(
            onPressed: onPasteSample,
            icon: const Icon(Icons.science_outlined, size: 16),
            label: const Text('Use Demo Offer'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            maxLines: 10,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: AppTheme.textPrimary,
            ),
            decoration: const InputDecoration(
              labelText: 'iden3comm message (JSON)',
              hintText: '{"type": "...","body": {...}}',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isImporting ? null : onImport,
              icon: isImporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              label: Text(isImporting ? 'Importing...' : 'Import Credential'),
            ),
          ),
          const SizedBox(height: 24),
          // Info box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppTheme.primary, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'The message must be a valid iden3comm credential offer '
                    'from a PolygonID-compatible issuer. Tap "Use Demo Offer" '
                    'to test with the Privado ID demo issuer.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
