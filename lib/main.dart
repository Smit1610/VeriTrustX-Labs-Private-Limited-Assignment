import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:privado_id_wallet_app/app/app.dart';
import 'package:privado_id_wallet_app/core/providers/wallet_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => WalletProvider(),
      child: const IdentityWalletApp(),
    ),
  );
}
