import 'package:flutter/material.dart';

import 'core/app_env.dart';
import 'core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnv.load();
  runApp(const SaberApp());
}

class SaberApp extends StatelessWidget {
  const SaberApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saber',
      debugShowCheckedModeBanner: false,
      theme: buildSaberTheme(),
      home: const Scaffold(
        body: Center(
          child: Text('Saber - Sapu Bersih Sampah Liar'),
        ),
      ),
    );
  }
}
