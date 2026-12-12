import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_env.dart';
import 'core/app_router.dart';
import 'core/theme.dart';
import 'data/repositories.dart';
import 'data/repository_factory.dart';
import 'data/repository_scope.dart';
import 'data/supabase/supabase_saber_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnv.load();
  if (AppEnv.hasSupabase) {
    await Supabase.initialize(
      url: AppEnv.supabaseUrl,
      publishableKey: AppEnv.supabaseAnonKey,
    );
  }

  final SaberRepository repo = createSaberRepository();
  if (repo is SupabaseSaberRepository) {
    await repo.pulihkanSesi();
  }

  runApp(SaberApp(repository: repo));
}

class SaberApp extends StatelessWidget {
  const SaberApp({super.key, required this.repository});

  final SaberRepository repository;

  @override
  Widget build(BuildContext context) {
    return SaberScope(
      repository: repository,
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
