import 'package:flutter/material.dart';
import 'package:privado_id_wallet_app/core/models/wallet_models.dart';
import 'package:privado_id_wallet_app/app/theme.dart';

/// Displays a single credential/claim in a styled card.
class CredentialCard extends StatelessWidget {
  final WalletClaim claim;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const CredentialCard({
    super.key,
    required this.claim,
    this.onTap,
    this.onDelete,
  });

  String get _type {
    try {
      final types = claim.type;
      if (types is List && types.isNotEmpty) {
        final filtered = (types as List)
            .whereType<String>()
            .where((t) => t != 'VerifiableCredential')
            .toList();
        return filtered.isNotEmpty ? filtered.last : 'Verifiable Credential';
      }
      return types.toString();
    } catch (_) {
      return 'Verifiable Credential';
    }
  }

  String get _issuer {
    try {
      final issuer = claim.issuer;
      if (issuer.length > 30) {
        return '${issuer.substring(0, 16)}...${issuer.substring(issuer.length - 8)}';
      }
      return issuer;
    } catch (_) {
      return 'Unknown issuer';
    }
  }

  String get _expiry {
    try {
      final expStr = claim.expiration;
      if (expStr == null) return 'No expiry';
      final exp = DateTime.parse(expStr);
      return 'Exp: ${exp.toLocal().toString().split(' ')[0]}';
    } catch (_) {
      return 'No expiry';
    }
  }

  bool get _isExpired {
    try {
      final expStr = claim.expiration;
      if (expStr == null) return false;
      final exp = DateTime.parse(expStr);
      return DateTime.now().isAfter(exp);
    } catch (_) {
      return false;
    }
  }

  Color get _accentColor {
    // Deterministic color from type hash
    final hash = _type.codeUnits.fold(0, (a, b) => a + b);
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFF4ECDC4),
      const Color(0xFFFFBE0B),
      const Color(0xFFFF6B9D),
      const Color(0xFF43AA8B),
    ];
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _accentColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            // Colored header strip
            Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                gradient: LinearGradient(
                  colors: [_accentColor, _accentColor.withValues(alpha: 0.4)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.badge_outlined,
                      color: _accentColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _type,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Issuer: $_issuer',
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 11,
                              color: _isExpired
                                  ? AppTheme.error
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _expiry,
                              style: TextStyle(
                                fontSize: 11,
                                color: _isExpired
                                    ? AppTheme.error
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            if (_isExpired) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.error.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Expired',
                                  style: TextStyle(
                                    color: AppTheme.error,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Actions
                  Column(
                    children: [
                      Icon(
                        Icons.chevron_right,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                      if (onDelete != null) ...[
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: onDelete,
                          child: Icon(
                            Icons.delete_outline,
                            color: AppTheme.error.withValues(alpha: 0.7),
                            size: 18,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
