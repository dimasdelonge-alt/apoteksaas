import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class StockAdjustmentScreen extends StatefulWidget {
  const StockAdjustmentScreen({super.key});

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddAdjustmentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _StockAdjustmentFormDialog(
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
        final list = globalAppState.stockAdjustments.where((a) {
          final query = _searchQuery.toLowerCase();
          return a.productName.toLowerCase().contains(query) || a.productCode.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Penyesuaian Stok (Manual)',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: _showAddAdjustmentDialog,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Penyesuaian Baru', style: TextStyle(color: Colors.white)),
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
                      hintText: 'Cari log penyesuaian...',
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
                          child: Text('Belum ada riwayat Penyesuaian Stok.', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                                  DataColumn(label: Text('Tipe Penyesuaian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                ],
                                rows: List.generate(list.length, (idx) {
                                  final a = list[idx];
                                  final qtyStr = a.qty > 0 ? '+${a.qty}' : '${a.qty}';
                                  final isPositive = a.qty > 0;
                                  return DataRow(
                                    cells: [
                                      DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                      DataCell(Text(a.dateCreated, style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(a.productName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                            Text('SKU: ${a.productCode}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.blue[50],
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            a.type,
                                            style: TextStyle(color: Colors.blue[800], fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          qtyStr,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isPositive ? Colors.green : Colors.red,
                                          ),
                                        ),
                                      ),
                                      DataCell(Text(a.note.isEmpty ? '-' : a.note, style: const TextStyle(fontSize: 11))),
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

class _StockAdjustmentFormDialog extends StatefulWidget {
  final VoidCallback onSaved;

  const _StockAdjustmentFormDialog({required this.onSaved});

  @override
  State<_StockAdjustmentFormDialog> createState() => _StockAdjustmentFormDialogState();
}

class _StockAdjustmentFormDialogState extends State<_StockAdjustmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  Product? _selectedProduct;
  String _selectedType = 'Rusak'; // Rusak, Hilang, Hadiah, Penyesuaian Lain
  late TextEditingController _qtyController;
  late TextEditingController _noteController;
  bool _isReduction = true; // true = subtract, false = add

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
      final rawQty = int.parse(_qtyController.text.trim());
      final qty = _isReduction ? -rawQty : rawQty;
      final now = DateTime.now();
      final dateStr = '${now.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final adj = StockAdjustment(
        id: 'adj-${DateTime.now().millisecondsSinceEpoch}',
        dateCreated: dateStr,
        productCode: _selectedProduct!.code,
        productName: _selectedProduct!.name,
        type: _selectedType,
        qty: qty,
        note: _noteController.text.trim(),
      );

      globalAppState.addStockAdjustment(adj);
      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Penyesuaian stok "${_selectedProduct!.name}" berhasil disimpan.')),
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
                    'Tambah Penyesuaian Stok',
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
                        return DropdownMenuItem(value: p, child: Text('${p.name} (Stok: ${p.stock})', style: const TextStyle(fontSize: 12)));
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
                              const Text('Aksi Penyesuaian *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<bool>(
                                value: _isReduction,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: true, child: Text('Kurangi Stok (-)', style: TextStyle(fontSize: 12, color: Colors.red))),
                                  DropdownMenuItem(value: false, child: Text('Tambah Stok (+)', style: TextStyle(fontSize: 12, color: Colors.green))),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _isReduction = v;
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
                              const Text('Alasan / Tipe *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedType,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: ['Rusak', 'Hilang', 'Hadiah', 'Penyesuaian Lain'].map((t) {
                                  return DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 12)));
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _selectedType = v;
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
                    const Text('Kuantitas Penyesuaian *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Contoh: 5'),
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
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Catatan tambahan alasan penyesuaian'),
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
