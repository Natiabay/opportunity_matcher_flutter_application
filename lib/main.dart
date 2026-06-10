import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/opportunity_seeder.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'firebase_options.dart';
import 'shared/widgets/app_install_host.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const ProviderScope(child: ScholarPathApp()));
}

class ScholarPathApp extends ConsumerStatefulWidget {
  const ScholarPathApp({super.key});

  @override
  ConsumerState<ScholarPathApp> createState() => _ScholarPathAppState();
}

class _ScholarPathAppState extends ConsumerState<ScholarPathApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    if (kIsWeb) {
      await ref.read(authRepositoryProvider).completeWebGoogleRedirect();
    }
    final user = ref.read(authStateProvider).valueOrNull;
    await OpportunitySeeder.seedIfEmpty(adminEmail: user?.email);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.listen(authStateProvider, (_, next) {
      next.whenData((user) {
        OpportunitySeeder.seedIfEmpty(adminEmail: user?.email);
      });
    });
    return MaterialApp.router(
      title: 'ScholarPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      builder: (context, child) => AppInstallHost(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
