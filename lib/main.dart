import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/router.dart';
import 'core/database/database_initializer.dart';
import 'core/database/database_service_provider.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseInitializer.initialize();
  await FirebaseBootstrap.initialize();

  final container = ProviderContainer();
  if (FirebaseBootstrap.isReady) {
    await container.read(hybridDatabaseProvider).seedFirestoreIfNeeded();
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CineVerseApp(),
    ),
  );
}

class CineVerseApp extends ConsumerWidget {
  const CineVerseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CineVerse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
