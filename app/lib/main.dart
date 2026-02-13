import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app_theme.dart';
import 'core/env.dart';
import 'features/auth/login_page.dart';
import 'features/dashboard/home_page.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );

  // Safe init (won’t crash desktop; notifications mainly for iOS/Android)
  await NotificationService.initSafe();

  runApp(const FineFixApp());
}

class FineFixApp extends StatelessWidget {
  const FineFixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FineFix AU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const Root(),
    );
  }
}

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, _) {
        final session = Supabase.instance.client.auth.currentSession;
        return session == null ? const LoginPage() : const HomePage();
      },
    );
  }
}
