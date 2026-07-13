import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';
import 'package:privado_id_wallet_app/shared/widgets/did_card.dart';
import 'package:privado_id_wallet_app/shared/widgets/section_header.dart';

/// Main wallet screen – shows DID info, stats, and quick actions.
/// Triggers identity creation on first run.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WalletProvider>();

    return Scaffold(
      body: SafeArea(
        child: _buildBody(context, provider),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WalletProvider provider) {
    if (provider.status == WalletStatus.loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing SDK...', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }

    if (provider.status == WalletStatus.error &&
        provider.errorMessage != null &&
        !provider.hasWallet) {
      return _ErrorState(
        message: provider.errorMessage!,
        onRetry: () => provider.init(),
      );
    }

    if (!provider.hasWallet) {
      return _CreateWalletView(provider: provider);
    }

    return _WalletDashboard(provider: provider);
  }
}

// ── Create Wallet (first run) ──────────────────────────────────────────

class _CreateWalletView extends StatefulWidget {
  final WalletProvider provider;
  const _CreateWalletView({required this.provider});

  @override
  State<_CreateWalletView> createState() => _CreateWalletViewState();
}

class _CreateWalletViewState extends State<_CreateWalletView> {
  final _secretController = TextEditingController();
  bool _showAdvanced = false;

  @override
  void dispose() {
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final secret =
        _secretController.text.trim().isEmpty ? null : _secretController.text.trim();
    await widget.provider.createIdentity(secret: secret);
    if (widget.provider.hasWallet && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Identity created successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          // Hero icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.primary.withValues(alpha: 0.5),
                  AppTheme.primary.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(
                color: AppTheme.primary.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppTheme.primary,
              size: 46,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Create Your\nIdentity Wallet',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: 28,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your self-sovereign identity is generated locally on-device.\n'
            'The private key never leaves your phone.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 40),
          // Features list
          _FeatureRow(
            icon: Icons.lock_outline,
            title: 'Zero-Knowledge Identity',
            subtitle: 'Built on PolygonID / Iden3 protocol',
          ),
          const SizedBox(height: 12),
          _FeatureRow(
            icon: Icons.badge_outlined,
            title: 'Verifiable Credentials',
            subtitle: 'Store W3C-compliant credentials',
          ),
          const SizedBox(height: 12),
          _FeatureRow(
            icon: Icons.verified_user_outlined,
            title: 'ZK Proof Generation',
            subtitle: 'Prove claims without revealing data',
          ),
          const SizedBox(height: 36),
          // Advanced seed option
          GestureDetector(
            onTap: () => setState(() => _showAdvanced = !_showAdvanced),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Advanced: use custom seed',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                Icon(
                  _showAdvanced ? Icons.expand_less : Icons.expand_more,
                  color: AppTheme.textSecondary,
                  size: 18,
                ),
              ],
            ),
          ),
          if (_showAdvanced) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _secretController,
              decoration: const InputDecoration(
                labelText: 'Custom seed phrase (optional)',
                hintText: 'Leave blank for random key',
                prefixIcon: Icon(Icons.vpn_key_outlined),
              ),
              obscureText: true,
            ),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.provider.status == WalletStatus.loading
                  ? null
                  : _create,
              icon: widget.provider.status == WalletStatus.loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_rounded),
              label: Text(
                widget.provider.status == WalletStatus.loading
                    ? 'Creating...'
                    : 'Create Identity',
              ),
            ),
          ),
          if (widget.provider.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.provider.errorMessage!,
              style: const TextStyle(color: AppTheme.error, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wallet Dashboard ───────────────────────────────────────────────────

class _WalletDashboard extends StatelessWidget {
  final WalletProvider provider;
  const _WalletDashboard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => provider.loadClaims(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 80,
            floating: true,
            backgroundColor: AppTheme.background,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              title: Row(
                children: [
                  const Text(
                    'PrivadoID Wallet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary),
                    color: AppTheme.card,
                    onSelected: (value) async {
                      if (value == 'remove') {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppTheme.surface,
                            title: const Text('Remove Wallet'),
                            content: const Text(
                              'This will permanently delete your identity and all credentials. '
                              'This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => ctx.pop(false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.error,
                                ),
                                onPressed: () => ctx.pop(true),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await provider.removeIdentity();
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: AppTheme.error, size: 18),
                            SizedBox(width: 8),
                            Text('Remove Wallet', style: TextStyle(color: AppTheme.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // DID Card
                DidCard(did: provider.did ?? ''),
                const SizedBox(height: 24),
                // Stats row
                Row(
                  children: [
                    Expanded(
                      child: StatChip(
                        icon: Icons.badge_outlined,
                        label: 'Credentials',
                        value: provider.claims.length.toString(),
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatChip(
                        icon: Icons.shield_outlined,
                        label: 'Proofs',
                        value: provider.proofs.length.toString(),
                        color: const Color(0xFF4ECDC4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatChip(
                        icon: Icons.link,
                        label: 'Network',
                        value: 'Amoy',
                        color: const Color(0xFFFFBE0B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Network info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NETWORK INFO',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _NetRow(label: 'Blockchain', value: 'Polygon'),
                      _NetRow(label: 'Network', value: 'Amoy Testnet'),
                      _NetRow(label: 'Protocol', value: 'Iden3 / PolygonID'),
                      _NetRow(label: 'Privacy', value: 'Zero-Knowledge Proofs'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Quick actions
                SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.qr_code_scanner,
                        label: 'Import\nCredential',
                        color: AppTheme.primary,
                        onTap: () => context.go('/credentials/import'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.verified_user_outlined,
                        label: 'Generate\nProof',
                        color: const Color(0xFF4ECDC4),
                        onTap: () => context.go('/proof'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.list_alt_rounded,
                        label: 'View\nCredentials',
                        color: const Color(0xFFFFBE0B),
                        onTap: () => context.go('/credentials'),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetRow extends StatelessWidget {
  final String label;
  final String value;

  const _NetRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error, size: 48),
            const SizedBox(height: 16),
            Text(
              'Initialization Error',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
