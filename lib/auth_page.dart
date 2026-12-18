import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;

  Future<void> submit({required bool register}) async {
    if (busy) return;
    final address = email.text.trim();
    final secret = password.text;
    if (!address.contains('@') || secret.length < 8) {
      message('Isi email dan kata sandi minimal 8 karakter.');
      return;
    }

    final auth = Supabase.instance.client.auth;
    setState(() => busy = true);
    try {
      if (register) {
        final result = await auth.signUp(email: address, password: secret);
        if (result.session == null) {
          message('Cek email verifikasi, lalu kembali dan tekan Masuk.');
        }
      } else {
        await auth.signInWithPassword(email: address, password: secret);
      }
    } on AuthException catch (error) {
      message(error.message);
    } catch (_) {
      message('Permintaan gagal. Periksa koneksi dan coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.recycling),
            SizedBox(width: 8),
            Text('BankSampah SDG12 - 011'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: const Color(0xFFE8F5E9),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.eco, color: Color(0xFF2E7D32), size: 36),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Masuk atau daftar untuk mencatat setoran daur ulang Anda.',
                          style: TextStyle(color: Color(0xFF386641)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Kata sandi',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: busy ? null : () => submit(register: false),
            icon: const Icon(Icons.login, color: Colors.white),
            label: Text(
              busy ? 'Memproses...' : 'Masuk',
              style: const TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: busy ? null : () => submit(register: true),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Daftar Akun Baru'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2E7D32),
              side: const BorderSide(color: Color(0xFF2E7D32)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
