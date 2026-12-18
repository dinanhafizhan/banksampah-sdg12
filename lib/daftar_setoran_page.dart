import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'setoran_repository.dart';
import 'tambah_setoran_page.dart';

class DaftarSetoranPage extends StatefulWidget {
  const DaftarSetoranPage({super.key});

  @override
  State<DaftarSetoranPage> createState() => _DaftarSetoranPageState();
}

class _DaftarSetoranPageState extends State<DaftarSetoranPage> {
  static const _ecoDark = Color(0xFF1B5E20);
  static const _ecoPrimary = Color(0xFF2E7D32);
  static const _ecoSoft = Color(0xFFE8F5E9);

  final repo = SetoranRepository();
  late Future<List<Setoran>> setoranList;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    setoranList = repo.list();
  }

  void refresh() {
    setState(() {
      setoranList = repo.list();
    });
  }

  IconData _wasteIcon(String jenis) {
    final lower = jenis.toLowerCase();
    if (lower.contains('plastik') || lower.contains('botol')) {
      return Icons.local_drink;
    }
    if (lower.contains('kertas') || lower.contains('kardus')) {
      return Icons.description;
    }
    if (lower.contains('logam') ||
        lower.contains('kaleng') ||
        lower.contains('besi')) {
      return Icons.build_circle;
    }
    if (lower.contains('kaca') || lower.contains('beling')) {
      return Icons.wine_bar;
    }
    if (lower.contains('organik') || lower.contains('kompos')) {
      return Icons.eco;
    }
    return Icons.recycling;
  }

  Future<void> bukaEdit(Setoran item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => TambahSetoranPage(item: item)),
    );
    if (updated == true && mounted) refresh();
  }

  Future<void> confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus setoran sampah ini?'),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => busy = true);
    try {
      await repo.remove(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data setoran berhasil dihapus.')),
      );
      refresh();
    } catch (error) {
      if (!mounted) return;
      final text = switch (error) {
        PostgrestException e => e.message,
        AuthException e => e.message,
        StateError e => e.message.toString(),
        _ => 'Permintaan gagal. Periksa koneksi dan coba lagi.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text)),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showDetailSheet(Setoran item) {
    final jenis = item['jenis_sampah'] as String;
    final berat = (item['berat_kg'] as num).toString();
    final tanggal = item['tanggal'] as String;
    final catatan = (item['catatan'] as String?) ?? 'Tidak ada catatan.';
    final id = item['id'] as int;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(_wasteIcon(jenis), color: _ecoPrimary, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          jenis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _ecoDark,
                          ),
                        ),
                        Text(
                          'Setoran #$id',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _ecoSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$berat kg',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _ecoDark,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18, color: _ecoPrimary),
                  const SizedBox(width: 8),
                  Text('Tanggal: $tanggal'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notes, size: 18, color: _ecoPrimary),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Catatan: $catatan')),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              bukaEdit(item);
                            },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _ecoPrimary,
                        side: const BorderSide(color: _ecoPrimary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: busy
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              confirmDelete(id);
                            },
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Setoran Sampah'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: busy ? null : refresh,
          ),
        ],
      ),
      body: FutureBuilder<List<Setoran>>(
        future: setoranList,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(
              child: Text('Gagal memuat data. Tekan ikon Muat ulang.'),
            );
          }

          final rows = snap.data ?? <Setoran>[];
          final totalKg = rows.fold<double>(
            0,
            (sum, item) => sum + (item['berat_kg'] as num).toDouble(),
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _ecoPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'Total Setoran',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '${rows.length}x',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(width: 1, height: 32, color: Colors.white24),
                    Column(
                      children: [
                        const Text(
                          'Total Berat',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '${totalKg.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (rows.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text('Belum ada catatan setoran sampah.'),
                    ),
                  ),
                )
              else
                ...rows.map((item) {
                  final jenis = item['jenis_sampah'] as String;
                  final berat = (item['berat_kg'] as num).toString();
                  final tanggal = item['tanggal'] as String;
                  final id = item['id'] as int;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () => showDetailSheet(item),
                      leading: Icon(
                        _wasteIcon(jenis),
                        color: _ecoPrimary,
                        size: 32,
                      ),
                      title: Text(
                        jenis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('$berat kg • $tanggal'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: busy ? null : () => bukaEdit(item),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: busy ? null : () => confirmDelete(id),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
