import 'package:flutter/material.dart';

import 'core/app_env.dart';
import 'core/app_router.dart';
import 'core/theme.dart';
import 'data/repository_factory.dart';
import 'data/repository_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnv.load();
  runApp(const SaberApp());
}

class SaberApp extends StatelessWidget {
  const SaberApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SaberScope(
      repository: createSaberRepository(),
      child: MaterialApp(
        title: 'Saber',
        debugShowCheckedModeBanner: false,
        theme: buildSaberTheme(),
        initialRoute: SaberRoutes.splash,
        routes: buildSaberRoutes(),
      ),
    );
  }
}
