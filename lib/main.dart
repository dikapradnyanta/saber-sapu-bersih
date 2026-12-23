import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_env.dart';
import 'core/app_router.dart';
import 'core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_factory.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/services/supabase/supabase_saber_repository.dart';
import 'state/saber_state.dart';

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
  if (repo is FakeSaberRepository) {
    // Laporan yang lalu masih ada di perangkat, jadi jangan hilang saat
    // aplikasi ditutup.
    await repo.pulihkanDataLokal();
  }

  runApp(
    ChangeNotifierProvider<SaberState>(
      create: (_) => SaberState(repo),
      child: SaberApp(repository: repo),
    ),
  );
}

class SaberApp extends StatelessWidget {
  const SaberApp({super.key, required this.repository});

  final SaberRepository repository;

  @override
  Widget build(BuildContext context) {
    return SaberScope(
      repository: repository,
      child: MaterialApp(
        title: 'SaBer',
        debugShowCheckedModeBanner: false,
        theme: buildSaberTheme(),
        initialRoute: SaberRoutes.splash,
        routes: buildSaberRoutes(),
      ),
    );
  }
}
