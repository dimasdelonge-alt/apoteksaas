import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;
  String? _lastMessage;

  Future<void> _runBusy(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _lastMessage = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _backupFileName() {
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    return 'apotek_saas_backup_$stamp.json';
  }

  Future<void> _backup() async {
    await _runBusy(() async {
      final json = globalAppState.exportBackupJson();
      final bytes = Uint8List.fromList(utf8.encode(json));
      final name = _backupFileName();

      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan Backup Apotek',
        fileName: name,
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );

      if (!mounted) return;
      if (path == null) {
        setState(() => _lastMessage = 'Backup dibatalkan.');
        return;
      }
      setState(() => _lastMessage = 'Backup berhasil disimpan: $name');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup tersimpan: $name'), backgroundColor: Colors.green[700]),
      );
    });
  }

  Future<void> _copyBackupToClipboard() async {
    await _runBusy(() async {
      final json = globalAppState.exportBackupJson();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      setState(() => _lastMessage = 'JSON backup disalin ke clipboard.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup disalin ke clipboard (tempel ke file .json bila perlu).')),
      );
    });
  }

  Future<void> _restore() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Backup?'),
        content: const Text(
          'Data saat ini akan diganti penuh dengan isi file backup.\n'
          'Disarankan backup dulu sebelum restore.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Lanjut Pilih File', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _runBusy(() async {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Pilih file backup JSON',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        if (mounted) setState(() => _lastMessage = 'Restore dibatalkan.');
        return;
      }

      final file = result.files.single;
      String? raw;
      if (file.bytes != null) {
        raw = utf8.decode(file.bytes!);
      } else if (file.path != null) {
        // Desktop path fallback via bytes should cover most cases with withData:true
        raw = null;
      }

      if (raw == null || raw.trim().isEmpty) {
        if (mounted) {
          setState(() => _lastMessage = 'Gagal membaca isi file backup.');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal membaca file. Coba lagi atau salin JSON ke clipboard.'), backgroundColor: Colors.red),
          );
        }
        return;
      }

      final err = await globalAppState.restoreFromJsonString(raw);
      if (!mounted) return;
      if (err != null) {
        setState(() => _lastMessage = err);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: Colors.red),
        );
        return;
      }
      setState(() => _lastMessage = 'Restore berhasil dari ${file.name}.');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restore berhasil: ${file.name}'), backgroundColor: Colors.green[700]),
      );
    });
  }

  Future<void> _restoreFromClipboard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore dari Clipboard?'),
        content: const Text('Data saat ini diganti dengan JSON yang ada di clipboard.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _runBusy(() async {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final raw = data?.text?.trim() ?? '';
      if (raw.isEmpty) {
        if (mounted) {
          setState(() => _lastMessage = 'Clipboard kosong.');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Clipboard kosong.'), backgroundColor: Colors.orange),
          );
        }
        return;
      }
      final err = await globalAppState.restoreFromJsonString(raw);
      if (!mounted) return;
      if (err != null) {
        setState(() => _lastMessage = err);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: Colors.red));
        return;
      }
      setState(() => _lastMessage = 'Restore dari clipboard berhasil.');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Restore dari clipboard berhasil.'), backgroundColor: Colors.green[700]),
      );
    });
  }

  Future<void> _resetAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Semua Data?'),
        content: const Text(
          'Semua produk, transaksi, master data, dan kas akan dikosongkan.\n'
          'Tindakan ini tidak bisa dibatalkan (kecuali Anda punya file backup).',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ya, Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    await _runBusy(() async {
      await globalAppState.clearAllData();
      if (!mounted) return;
      setState(() => _lastMessage = 'Semua data telah direset.');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data dikosongkan.'), backgroundColor: Colors.orange),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final productCount = globalAppState.products.length;
        final salesCount = globalAppState.transactionHistory.length;
        final customerCount = globalAppState.customers.length;
        final supplierCount = globalAppState.suppliers.length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            automaticallyImplyLeading: false,
            title: const Text(
              'Pengaturan & Backup',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.white,
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ringkasan Data Lokal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            _chip('Produk', '$productCount'),
                            _chip('Penjualan', '$salesCount'),
                            _chip('Pelanggan', '$customerCount'),
                            _chip('Supplier', '$supplierCount'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Data disimpan otomatis di perangkat/browser. Backup manual untuk pindah device atau amankan data.',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Backup Manual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 6),
                        Text(
                          'Unduh file JSON berisi seluruh data apotek (produk, stok, transaksi, master, kas, dll).',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _backup,
                          icon: const Icon(Icons.download, color: Colors.white, size: 18),
                          label: const Text('Backup ke File JSON', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _copyBackupToClipboard,
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('Salin Backup ke Clipboard'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Restore Manual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 6),
                        Text(
                          'Pulihkan data dari file backup JSON. Data sekarang akan diganti penuh.',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _busy ? null : _restore,
                          icon: const Icon(Icons.upload_file, color: Colors.white, size: 18),
                          label: const Text('Restore dari File JSON', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal[700],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _restoreFromClipboard,
                          icon: const Icon(Icons.content_paste, size: 18),
                          label: const Text('Restore dari Clipboard'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.white,
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Zona Berbahaya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red)),
                        const SizedBox(height: 6),
                        Text(
                          'Kosongkan seluruh data lokal aplikasi.',
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _resetAll,
                          icon: const Icon(Icons.delete_forever, color: Colors.red, size: 18),
                          label: const Text('Reset Semua Data', style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_busy) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
                ],
                if (_lastMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blueGrey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blueGrey[100]!),
                    ),
                    child: Text(_lastMessage!, style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
