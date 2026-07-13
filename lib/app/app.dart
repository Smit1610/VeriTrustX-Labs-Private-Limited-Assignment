import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:privado_id_wallet_app/app/theme.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';
import 'package:privado_id_wallet_app/features/wallet/wallet_screen.dart';
import 'package:privado_id_wallet_app/features/credentials/credentials_screen.dart';
import 'package:privado_id_wallet_app/features/credentials/import_credential_screen.dart';
import 'package:privado_id_wallet_app/features/credentials/credential_detail_screen.dart';
import 'package:privado_id_wallet_app/features/proof/proof_screen.dart';
import 'package:privado_id_wallet_app/features/proof/proof_result_screen.dart';

class IdentityWalletApp extends StatelessWidget {
  const IdentityWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PrivadoID Wallet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/wallet',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: '/wallet',
          name: 'wallet',
          builder: (context, state) => const WalletScreen(),
        ),
        GoRoute(
          path: '/credentials',
          name: 'credentials',
          builder: (context, state) => const CredentialsScreen(),
          routes: [
            GoRoute(
              path: 'import',
              name: 'import-credential',
              builder: (context, state) => const ImportCredentialScreen(),
            ),
            GoRoute(
              path: 'detail',
              name: 'credential-detail',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>;
                return CredentialDetailScreen(credentialData: extra);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/proof',
          name: 'proof',
          builder: (context, state) => const ProofScreen(),
          routes: [
            GoRoute(
              path: 'result',
              name: 'proof-result',
              builder: (context, state) {
                final extra = state.extra as Map<String, dynamic>;
                return ProofResultScreen(proofData: extra);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);

class _ScaffoldWithNavBar extends StatelessWidget {
  final Widget child;
  const _ScaffoldWithNavBar({required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/credentials')) return 1;
    if (location.startsWith('/proof')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex(context),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/wallet');
            case 1:
              context.go('/credentials');
            case 2:
              context.go('/proof');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Credentials',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user),
            label: 'Proof',
          ),
        ],
      ),
    );
  }
}
