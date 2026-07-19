import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class StockTransferScreen extends StatefulWidget {
  const StockTransferScreen({super.key});

  @override
  State<StockTransferScreen> createState() => _StockTransferScreenState();
}

class _StockTransferScreenState extends State<StockTransferScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddTransferDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _StockTransferFormDialog(
          onSaved: () {
            setState(() {});
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final list = globalAppState.stockTransfers.where((t) {
          final query = _searchQuery.toLowerCase();
          return t.productName.toLowerCase().contains(query) || t.productCode.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Perpindahan Stok (Mutasi Antar Gudang)',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: _showAddTransferDialog,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Transfer Baru', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search Bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Cari log mutasi...',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, size: 16),
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 1),

              // Table Area
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: list.isEmpty
                      ? const Center(
                          child: Text('Belum ada riwayat Perpindahan Stok.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Container(
                              constraints: BoxConstraints(minWidth: (MediaQuery.of(context).size.width - 32).clamp(280.0, 1400.0)),
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                                columnSpacing: 24,
                                columns: const [
                                  DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Gudang Asal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Gudang Tujuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                ],
                                rows: List.generate(list.length, (idx) {
                                  final t = list[idx];
                                  return DataRow(
                                    cells: [
                                      DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                      DataCell(Text(t.dateCreated, style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(t.productName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                            Text('SKU: ${t.productCode}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(t.fromWarehouse, style: const TextStyle(fontSize: 11))),
                                      DataCell(Text(t.toWarehouse, style: const TextStyle(fontSize: 11))),
                                      DataCell(Text('${t.qty}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue))),
                                      DataCell(Text(t.note.isEmpty ? '-' : t.note, style: const TextStyle(fontSize: 11))),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StockTransferFormDialog extends StatefulWidget {
  final VoidCallback onSaved;

  const _StockTransferFormDialog({required this.onSaved});

  @override
  State<_StockTransferFormDialog> createState() => _StockTransferFormDialogState();
}

class _StockTransferFormDialogState extends State<_StockTransferFormDialog> {
  final _formKey = GlobalKey<FormState>();
  Product? _selectedProduct;
  String _fromWarehouse = 'Gudang Utama';
  String _toWarehouse = 'Gudang Toko / Display';
  late TextEditingController _qtyController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController();
    _noteController = TextEditingController();
    if (globalAppState.products.isNotEmpty) {
      _selectedProduct = globalAppState.products.first;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _selectedProduct != null) {
      if (_fromWarehouse == _toWarehouse) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gudang asal dan tujuan tidak boleh sama!'), backgroundColor: Colors.orange),
        );
        return;
      }

      final qty = int.parse(_qtyController.text.trim());
      if (qty > _selectedProduct!.stock) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stok tidak cukup! Stok saat ini: ${_selectedProduct!.stock}'), backgroundColor: Colors.red),
        );
        return;
      }

      final now = DateTime.now();
      final dateStr = '${now.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final transfer = StockTransfer(
        id: 'tf-${DateTime.now().millisecondsSinceEpoch}',
        dateCreated: dateStr,
        productCode: _selectedProduct!.code,
        productName: _selectedProduct!.name,
        fromWarehouse: _fromWarehouse,
        toWarehouse: _toWarehouse,
        qty: qty,
        note: _noteController.text.trim(),
      );

      // We record the transfer. To maintain high-fidelity mock logic, we can deduct stock from the product if moving from display,
      // but in single-shop setups, transferring Gudang Utama -> Gudang Toko keeps the total shop stock same. So we just record the log.
      globalAppState.addStockTransfer(transfer);
      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Perpindahan stok "${_selectedProduct!.name}" berhasil disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E88E5),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tambah Perpindahan Stok',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pilih Produk *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<Product>(
                      value: _selectedProduct,
                      isExpanded: true,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      items: globalAppState.products.map((p) {
                        return DropdownMenuItem(value: p, child: Text('${p.name} (Stok Tersedia: ${p.stock})', style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (p) {
                        if (p != null) {
                          setState(() {
                            _selectedProduct = p;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Gudang Asal *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _fromWarehouse,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: ['Gudang Utama', 'Gudang Toko / Display', 'Gudang Konsinyasi', 'Gudang Rusak'].map((w) {
                                  return DropdownMenuItem(value: w, child: Text(w, style: const TextStyle(fontSize: 11)));
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _fromWarehouse = v;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Gudang Tujuan *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _toWarehouse,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: ['Gudang Utama', 'Gudang Toko / Display', 'Gudang Konsinyasi', 'Gudang Rusak'].map((w) {
                                  return DropdownMenuItem(value: w, child: Text(w, style: const TextStyle(fontSize: 11)));
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _toWarehouse = v;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Kuantitas Pindahan *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Contoh: 10'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                        final numVal = int.tryParse(v);
                        if (numVal == null || numVal <= 0) return 'Harus angka positif';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Keterangan / Catatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Contoh: Restock display toko'),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.grey[50],
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[600],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
