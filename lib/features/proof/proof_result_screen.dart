import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/shared/widgets/section_header.dart';

/// Displays the result of a ZK proof generation.
class ProofResultScreen extends StatelessWidget {
  final Map<String, dynamic> proofData;

  const ProofResultScreen({super.key, required this.proofData});

  String _prettyJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(decoded);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = proofData['count'] as int? ?? 1;
    final proofJson = proofData['proofJson']?.toString() ?? '{}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Proof Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copy proof',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: proofJson));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Proof copied to clipboard')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success hero
            _ProofSuccessBanner(proofCount: count),
            const SizedBox(height: 28),
            // What is a ZK proof info card
            _ZkInfoCard(),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Proof Output',
              subtitle: '$count proof(s) generated',
            ),
            const SizedBox(height: 12),
            // Proof JSON
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF050810),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF4ECDC4).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.terminal,
                        color: Color(0xFF4ECDC4),
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'proof.json',
                        style: TextStyle(
                          color: Color(0xFF4ECDC4),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: proofJson));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied')),
                          );
                        },
                        child: const Icon(
                          Icons.copy,
                          color: Color(0xFF4ECDC4),
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF1A2030), height: 16),
                  SelectableText(
                    _prettyJson(proofJson),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color(0xFF88E6A0),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Share button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: proofJson));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Proof copied – share with verifier'),
                    ),
                  );
                },
                icon: const Icon(Icons.send_rounded),
                label: const Text('Share Proof with Verifier'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF4ECDC4),
                  side: const BorderSide(color: Color(0xFF4ECDC4)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ProofSuccessBanner extends StatelessWidget {
  final int proofCount;
  const _ProofSuccessBanner({required this.proofCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A2A2A), Color(0xFF0D1A1A)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4ECDC4).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4ECDC4).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated success icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4ECDC4).withValues(alpha: 0.12),
              border: Border.all(
                color: const Color(0xFF4ECDC4).withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Color(0xFF4ECDC4),
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Proof Generated',
            style: TextStyle(
              color: Color(0xFF4ECDC4),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$proofCount zero-knowledge proof(s) created successfully.\n'
            'Your identity claims have been proven without revealing private data.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ProofTag(label: 'ZK-SNARK'),
              const SizedBox(width: 8),
              _ProofTag(label: 'Iden3'),
              const SizedBox(width: 8),
              _ProofTag(label: 'Privacy-Preserving'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProofTag extends StatelessWidget {
  final String label;
  const _ProofTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4ECDC4).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4ECDC4).withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF4ECDC4),
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ZkInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.primary, size: 16),
              SizedBox(width: 8),
              Text(
                'What is a ZK Proof?',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'A Zero-Knowledge Proof lets you prove a claim (e.g. "I am over 18") '
            'to a verifier without revealing the underlying data (e.g. your exact birthday). '
            'The verifier receives a cryptographic proof that is mathematically verifiable on-chain.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
