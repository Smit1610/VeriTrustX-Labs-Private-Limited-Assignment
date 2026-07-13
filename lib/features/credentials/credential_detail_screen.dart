import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/shared/widgets/section_header.dart';
import 'package:privado_id_wallet_app/core/constants/app_strings.dart';

/// Detailed view of a single credential.
class CredentialDetailScreen extends StatelessWidget {
  final Map<String, dynamic> credentialData;

  const CredentialDetailScreen({super.key, required this.credentialData});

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
    final id = credentialData['id']?.toString() ?? 'Unknown';
    final type = credentialData['type']?.toString() ?? 'Unknown';
    final issuer = credentialData['issuer']?.toString() ?? 'Unknown';
    final expiration = credentialData['expiration']?.toString() ?? 'Never';
    final infoRaw = credentialData['info']?.toString() ?? '{}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.credentialDetailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copy raw credential',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: infoRaw));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(AppStrings.credentialDataCopied)),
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

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.25),
                    AppTheme.surface,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.primary,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _extractTypeName(type),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Verifiable Credential',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeader(title: 'Credential Info'),
            const SizedBox(height: 12),
            _InfoCard(
              children: [
                InfoRow(label: 'Credential ID', value: id, mono: true),
                InfoRow(label: 'Type', value: _extractTypeName(type)),
                InfoRow(label: 'Issuer DID', value: issuer, mono: true),
                InfoRow(label: 'Expiration', value: expiration),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(title: 'Raw Data'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0C18),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
              child: SelectableText(
                _prettyJson(infoRaw),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  color: Color(0xFF88E6A0),
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  String _extractTypeName(String raw) {
    try {
      // Parse the JSON array string to extract the specific credential type
      final clean = raw.replaceAll('[', '').replaceAll(']', '');
      final parts = clean.split(',').map((e) => e.trim()).toList();
      final filtered = parts.where((p) => p != 'VerifiableCredential').toList();
      return filtered.isNotEmpty ? filtered.last : raw;
    } catch (_) {
      return raw;
    }
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.primary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontFamily: mono ? 'monospace' : null,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
