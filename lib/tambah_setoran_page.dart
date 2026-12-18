import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'setoran_repository.dart';

class TambahSetoranPage extends StatefulWidget {
  const TambahSetoranPage({super.key, this.item});

  final Setoran? item;

  @override
  State<TambahSetoranPage> createState() => _TambahSetoranPageState();
}

class _TambahSetoranPageState extends State<TambahSetoranPage> {
  static const _ecoDark = Color(0xFF1B5E20);
  static const _ecoPrimary = Color(0xFF2E7D32);

  final repo = SetoranRepository();
  final form = GlobalKey<FormState>();
  final jenisController = TextEditingController();
  final beratController = TextEditingController();
  final tanggalController = TextEditingController();
  final catatanController = TextEditingController();

  bool busy = false;

  bool get isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      jenisController.text = item['jenis_sampah'] as String;
      beratController.text = (item['berat_kg'] as num).toString();
      tanggalController.text = item['tanggal'] as String;
      catatanController.text = (item['catatan'] as String?) ?? '';
    } else {
      tanggalController.text = _todayString();
    }
  }

  @override
  void dispose() {
    jenisController.dispose();
    beratController.dispose();
    tanggalController.dispose();
    catatanController.dispose();
    super.dispose();
  }

  String _todayString() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> pickDate() async {
    final initial =
        DateTime.tryParse(tanggalController.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    final y = picked.year.toString().padLeft(4, '0');
    final m = picked.month.toString().padLeft(2, '0');
    final d = picked.day.toString().padLeft(2, '0');
    setState(() => tanggalController.text = '$y-$m-$d');
  }

  Future<void> simpanSetoran() async {
    if (busy || !form.currentState!.validate()) return;
    final jenis = jenisController.text.trim();
    final berat = double.parse(beratController.text.trim().replaceAll(',', '.'));
    final tanggal = tanggalController.text.trim();
    final catatan = catatanController.text.trim();

    setState(() => busy = true);
    try {
      if (isEdit) {
        await repo.edit(
          id: widget.item!['id'] as int,
          jenisSampah: jenis,
          beratKg: berat,
          catatan: catatan,
          tanggal: tanggal,
        );
      } else {
        await repo.add(
          jenisSampah: jenis,
          beratKg: berat,
          catatan: catatan,
          tanggal: tanggal,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Setoran sampah berhasil diubah.'
                : 'Setoran sampah berhasil ditambahkan.',
          ),
        ),
      );
      if (isEdit) {
        Navigator.pop(context, true);
      } else {
        form.currentState?.reset();
        jenisController.clear();
        beratController.clear();
        catatanController.clear();
        tanggalController.text = _todayString();
      }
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

  String? requiredText(String? value) =>
      (value ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  String? validWeight(String? value) {
    final raw = (value ?? '').trim().replaceAll(',', '.');
    if (raw.isEmpty) return 'Wajib diisi';
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0) return 'Masukkan berat > 0 kg';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Setoran Sampah' : 'Tambah Setoran Sampah'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isEdit ? Icons.edit_note : Icons.add_circle,
                          color: _ecoPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEdit
                              ? 'Ubah Data Setoran'
                              : 'Form Setoran Sampah',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _ecoDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: jenisController,
                      enabled: !busy,
                      maxLength: 100,
                      validator: requiredText,
                      decoration: const InputDecoration(
                        labelText: 'Jenis Sampah (Plastik, Kertas, Logam)',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: beratController,
                      enabled: !busy,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: validWeight,
                      decoration: const InputDecoration(
                        labelText: 'Berat (kg)',
                        prefixIcon: Icon(Icons.scale_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tanggalController,
                      readOnly: true,
                      enabled: !busy,
                      validator: requiredText,
                      onTap: busy ? null : pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: catatanController,
                      enabled: !busy,
                      maxLength: 2000,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: busy ? null : simpanSetoran,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: Text(
                        busy ? 'Memproses...' : 'Simpan Setoran',
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ecoPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
