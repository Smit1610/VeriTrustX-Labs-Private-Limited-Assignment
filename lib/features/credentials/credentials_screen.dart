import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';
import 'package:privado_id_wallet_app/shared/widgets/credential_card.dart';
import 'package:privado_id_wallet_app/shared/widgets/section_header.dart';
import 'package:privado_id_wallet_app/core/constants/app_strings.dart';

/// Displays all stored credentials/claims for the active identity.
class CredentialsScreen extends StatefulWidget {
  const CredentialsScreen({super.key});

  @override
  State<CredentialsScreen> createState() => _CredentialsScreenState();
}

class _CredentialsScreenState extends State<CredentialsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletProvider>().loadClaims();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WalletProvider>();
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: AppTheme.background,
              surfaceTintColor: Colors.transparent,
              title: const Text(AppStrings.credentialsTitle),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Import credential',
                  onPressed: () => context.push('/credentials/import'),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                  onPressed: provider.loadClaims,
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: _buildBody(context, provider),
            ),
          ],
        ),
      ),
      floatingActionButton: provider.hasWallet
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/credentials/import'),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text(AppStrings.import),
              backgroundColor: AppTheme.primary,
            )
          : null,
    );
  }

  Widget _buildBody(BuildContext context, WalletProvider provider) {
    if (!provider.hasWallet) {
      return SliverFillRemaining(
        child: _NoWalletPlaceholder(),
      );
    }

    if (provider.isLoadingClaims) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.claims.isEmpty) {
      return SliverFillRemaining(
        child: _EmptyCredentials(
          onImport: () => context.push('/credentials/import'),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SectionHeader(
                title: 'Your Credentials',
                subtitle: '${provider.claims.length} credential(s) stored',
              ),
            );
          }
          final claim = provider.claims[index - 1];
          return CredentialCard(
            claim: claim,
            onTap: () {
              context.push('/credentials/detail', extra: {
                'id': claim.id,
                'type': claim.type.toString() ?? 'Unknown',
                'issuer': claim.issuer ?? 'Unknown',
                'expiration': claim.expiration ?? 'Never',
                'info': claim.info.toString() ?? '{}',
              });
            },
            onDelete: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.surface,
                  title: const Text(AppStrings.deleteCredentialTitle),
                  content: const Text(AppStrings.deleteCredentialContent),
                  actions: [
                    TextButton(
                      onPressed: () => ctx.pop(false),
                      child: const Text(AppStrings.cancel),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                      ),
                      onPressed: () => ctx.pop(true),
                      child: const Text(AppStrings.delete),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await provider.deleteClaim(claim.id);
              }
            },
          );
        },
        childCount: provider.claims.length + 1,
      ),
    );
  }
}

class _NoWalletPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.account_balance_wallet_outlined,
              size: 56, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(AppStrings.noWalletFound,
              style: Theme.of(context).textTheme.titleLarge),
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

class _EmptyCredentials extends StatelessWidget {
  final VoidCallback onImport;
  const _EmptyCredentials({required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withValues(alpha: 0.08),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.badge_outlined,
                size: 40, color: AppTheme.primary),
          ),
          const SizedBox(height: 20),
          Text(AppStrings.noCredentialsYet,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Import a credential by scanning a\nQR code from an issuer.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onImport,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text(AppStrings.importCredentialTitle),
          ),
        ],
      ),
    );
  }
}
