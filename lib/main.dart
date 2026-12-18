import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_page.dart';
import 'home_page.dart';
import 'startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_KEY');

  if (url.isEmpty || key.isEmpty) {
    runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Text('Isi URL dan key melalui dart-define.'),
          ),
        ),
      ),
    );
    return;
  }

  runApp(
    StartupPage(
      initialize: () async {
        await Supabase.initialize(url: url, publishableKey: key);
      },
      ready: const BankSampahApp(),
    ),
  );
}

class BankSampahApp extends StatefulWidget {
  const BankSampahApp({super.key});

  @override
  State<BankSampahApp> createState() => _BankSampahAppState();
}

class _BankSampahAppState extends State<BankSampahApp> {
  final auth = Supabase.instance.client.auth;
  late final events = auth.onAuthStateChange;

  static const _ecoGreen = Color(0xFF2E7D32);
  static const _ecoBg = Color(0xFFF3F8F3);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BankSampah SDG12',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _ecoGreen,
          surface: _ecoBg,
        ),
        scaffoldBackgroundColor: _ecoBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: _ecoGreen,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFC8E6C9)),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFDCEEDC)),
          ),
        ),
      ),
      home: StreamBuilder<AuthState>(
        stream: events,
        builder: (context, snapshot) {
          final user = auth.currentSession?.user;
          if (user == null) return const AuthPage();
          return HomePage(key: ValueKey(user.id));
        },
      ),
    );
  }
}
