import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kos_repository.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final config = await AppConfig.load();
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabaseAnonKey,
    );

    final client = Supabase.instance.client;
    runApp(
      KosFinderApp(
        authRepository: SupabaseAuthRepository(client),
        kosRepository: SupabaseKosRepository(client),
      ),
    );
  } on AppConfigException catch (error) {
    runApp(ConfigErrorApp(message: error.message));
  } catch (_) {
    runApp(
      const ConfigErrorApp(
        message:
            'Gagal menginisialisasi aplikasi. Periksa konfigurasi Supabase Anda.',
      ),
    );
  }
}

/// Widget akar aplikasi dengan injeksi repository melalui Provider.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    required this.authRepository,
    required this.kosRepository,
  });

  final AuthRepository authRepository;
  final KosRepository kosRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(kosRepository),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KosFinder',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
        ),
        home: const KosListScreen(),
      ),
    );
  }
}

/// Tampilan gagal-cepat (*fail-fast*) saat file atau isi `.env` belum lengkap.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KosFinder - Konfigurasi',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: Scaffold(
        appBar: AppBar(title: const Text('KosFinder')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.settings_outlined, size: 52, color: Colors.red),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
