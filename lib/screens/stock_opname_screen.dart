import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class StockOpnameScreen extends StatefulWidget {
  const StockOpnameScreen({super.key});

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddOpnameDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _StockOpnameFormDialog(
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
        final list = globalAppState.stockOpnames.where((o) {
          final query = _searchQuery.toLowerCase();
          return o.productName.toLowerCase().contains(query) || o.productCode.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Stok Opname (Penyesuaian Fisik)',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: _showAddOpnameDialog,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Tambah Stok Opname', style: TextStyle(color: Colors.white)),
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
                      hintText: 'Cari log opname...',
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
                          child: Text('Belum ada riwayat Stok Opname.', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                                  DataColumn(label: Text('Tanggal Audit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Stok Sistem', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Stok Fisik', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Selisih', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                ],
                                rows: List.generate(list.length, (idx) {
                                  final o = list[idx];
                                  final diffStr = o.difference > 0 ? '+${o.difference}' : '${o.difference}';
                                  final isMatch = o.difference == 0;
                                  return DataRow(
                                    cells: [
                                      DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                      DataCell(Text(o.dateCreated, style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(o.productName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                            Text('SKU: ${o.productCode}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text('${o.systemStock}', style: const TextStyle(fontSize: 11))),
                                      DataCell(Text('${o.physicalStock}', style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        Text(
                                          diffStr,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isMatch ? Colors.green : (o.difference < 0 ? Colors.red : Colors.blue),
                                          ),
                                        ),
                                      ),
                                      DataCell(Text(o.note.isEmpty ? '-' : o.note, style: const TextStyle(fontSize: 11))),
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

class _StockOpnameFormDialog extends StatefulWidget {
  final VoidCallback onSaved;

  const _StockOpnameFormDialog({required this.onSaved});

  @override
  State<_StockOpnameFormDialog> createState() => _StockOpnameFormDialogState();
}

class _StockOpnameFormDialogState extends State<_StockOpnameFormDialog> {
  final _formKey = GlobalKey<FormState>();
  Product? _selectedProduct;
  late TextEditingController _physicalController;
  late TextEditingController _noteController;
  int _systemStock = 0;
  int _difference = 0;

  @override
  void initState() {
    super.initState();
    _physicalController = TextEditingController();
    _noteController = TextEditingController();
    if (globalAppState.products.isNotEmpty) {
      _selectedProduct = globalAppState.products.first;
      _systemStock = _selectedProduct!.stock;
      _difference = -_systemStock;
    }
  }

  @override
  void dispose() {
    _physicalController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _updateDiff() {
    final physical = int.tryParse(_physicalController.text.trim()) ?? 0;
    setState(() {
      _difference = physical - _systemStock;
    });
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _selectedProduct != null) {
      final physical = int.parse(_physicalController.text.trim());
      final now = DateTime.now();
      final dateStr = '${now.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final opname = StockOpname(
        id: 'op-${DateTime.now().millisecondsSinceEpoch}',
        dateCreated: dateStr,
        productCode: _selectedProduct!.code,
        productName: _selectedProduct!.name,
        systemStock: _systemStock,
        physicalStock: physical,
        difference: _difference,
        note: _noteController.text.trim(),
      );

      globalAppState.addStockOpname(opname);
      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok Opname "${_selectedProduct!.name}" berhasil disimpan dan stok disesuaikan.')),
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
                    'Tambah Stok Opname',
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
                        return DropdownMenuItem(value: p, child: Text('${p.name} (SKU: ${p.code})', style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (p) {
                        if (p != null) {
                          setState(() {
                            _selectedProduct = p;
                            _systemStock = p.stock;
                            _updateDiff();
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
                              const Text('Stok Sistem', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                              const SizedBox(height: 4),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                child: Text('$_systemStock', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Selisih', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                              const SizedBox(height: 4),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                child: Text(
                                  _difference > 0 ? '+$_difference' : '$_difference',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _difference == 0 ? Colors.green : (_difference < 0 ? Colors.red : Colors.blue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Stok Fisik Aktual *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _physicalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Ketik kuantitas fisik di rak'),
                      onChanged: (v) => _updateDiff(),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                        if (int.tryParse(v) == null) return 'Harus angka';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Catatan (Alasan Selisih)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Contoh: Obat pecah, hilang di rak, dsb.'),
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
