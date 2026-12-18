import 'package:flutter/material.dart';

class StartupPage extends StatefulWidget {
  const StartupPage({
    super.key,
    required this.initialize,
    required this.ready,
  });

  final Future<void> Function() initialize;
  final Widget ready;

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  late Future<void> loading = widget.initialize();

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: loading,
    builder: (context, state) {
      if (state.connectionState == ConnectionState.done && !state.hasError) {
        return widget.ready;
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFE8F5E9),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2E7D32),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.recycling,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'BankSampah SDG12',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Catatan Daur Ulang Pribadi',
                  style: TextStyle(color: Color(0xFF4E6E52)),
                ),
                const SizedBox(height: 24),
                if (state.connectionState != ConnectionState.done)
                  const CircularProgressIndicator(color: Color(0xFF2E7D32))
                else ...[
                  const Text('Gagal menyiapkan aplikasi.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () =>
                        setState(() => loading = widget.initialize()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
