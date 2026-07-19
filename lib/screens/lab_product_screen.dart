import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class LabProductScreen extends StatefulWidget {
  const LabProductScreen({super.key});

  @override
  State<LabProductScreen> createState() => _LabProductScreenState();
}

class _LabProductScreenState extends State<LabProductScreen> {
  bool _isAdding = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Form Fields
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _totalController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  bool _lockStock = false;

  // Items lists
  final List<Map<String, String>> _testItems = [];
  final List<Map<String, dynamic>> _includedProducts = [];

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _totalController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Lightweight Formatting Helpers to avoid package:intl dependency
  String _formatRupiah(double val) {
    final str = val.toStringAsFixed(0);
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateSimple(DateTime dt) {
    final yr = dt.year.toString().substring(2);
    final mo = dt.month.toString().padLeft(2, '0');
    final dy = dt.day.toString().padLeft(2, '0');
    final hr = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    final se = dt.second.toString().padLeft(2, '0');
    return '$dy$mo$yr-$hr$mi$se';
  }

  void _resetForm() {
    final nowStr = _formatDateSimple(DateTime.now());
    _nameController.text = 'Produk Lab $nowStr';
    _totalController.text = '0';
    _discountController.text = '0';
    _notesController.clear();
    _lockStock = false;
    _testItems.clear();
    _includedProducts.clear();
  }

  void _saveLabProduct() {
    if (_formKey.currentState!.validate()) {
      final total = double.tryParse(_totalController.text) ?? 0.0;
      final discount = double.tryParse(_discountController.text) ?? 0.0;
      final finalPrice = total - discount;

      final newProduct = LabProduct(
        name: _nameController.text.trim(),
        sellingPrice: finalPrice,
        discount: discount,
        quota: 999, // default quota
        lastUpdated: _formatDateTime(DateTime.now()),
        testItems: _testItems.map((item) => item['name'] ?? '').toList(),
        includedProducts: _includedProducts.map((prod) => prod['name'] as String).toList(),
        notes: _notesController.text.trim(),
      );

      globalAppState.addLabProduct(newProduct);
      setState(() {
        _isAdding = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk Lab "${newProduct.name}" berhasil disimpan!'),
          backgroundColor: AppColors.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isAdding) {
      return _buildCreationView();
    }
    return _buildListView();
  }

  Widget _buildListView() {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final filteredList = globalAppState.labProducts.where((p) {
          return p.name.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Produk Lab',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _resetForm();
                      _isAdding = true;
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Produk Lab'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Input Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      hintText: 'Cari data...',
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Table Card
                Expanded(
                  child: Card(
                    elevation: 0.5,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: filteredList.isEmpty
                          ? const Center(
                              child: Text(
                                'Data tidak ditemukan',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Container(
                                width: double.infinity,
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                                  columns: const [
                                    DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Nama Produk Lab', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Isi Produk', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Diskon Produk', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Harga Jual', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Sisa Kuota', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Terakhir diperbarui', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                  rows: List<DataRow>.generate(filteredList.length, (index) {
                                    final p = filteredList[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(Text('${index + 1}')),
                                        DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                        DataCell(Text(p.testItems.isEmpty ? '-' : p.testItems.join(', '))),
                                        DataCell(Text('Rp ${_formatRupiah(p.discount)}')),
                                        DataCell(Text('Rp ${_formatRupiah(p.sellingPrice)}')),
                                        DataCell(Text('${p.quota}')),
                                        DataCell(Text(p.lastUpdated)),
                                        DataCell(
                                          Row(
                                            children: [
                                              OutlinedButton(
                                                onPressed: () {},
                                                style: OutlinedButton.styleFrom(
                                                  side: const BorderSide(color: AppColors.primary),
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  minimumSize: Size.zero,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                ),
                                                child: const Text('Edit', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                onPressed: () {
                                                  // Show delete confirmation dialog
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) {
                                                      return AlertDialog(
                                                        title: const Text('Hapus Produk Lab'),
                                                        content: Text('Apakah Anda yakin ingin menghapus produk lab "${p.name}"?'),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () => Navigator.pop(context),
                                                            child: const Text('Batal'),
                                                          ),
                                                          ElevatedButton(
                                                            onPressed: () {
                                                              globalAppState.removeLabProduct(p.name);
                                                              Navigator.pop(context);
                                                            },
                                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                  );
                                                },
                                                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                              ),
                                            ],
                                          ),
                                        ),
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
          ),
        );
      },
    );
  }

  Widget _buildCreationView() {
    final double subtotal = double.tryParse(_totalController.text) ?? 0.0;
    final double discount = double.tryParse(_discountController.text) ?? 0.0;
    final double finalTotal = subtotal - discount;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            setState(() {
              _isAdding = false;
            });
          },
        ),
        title: const Text(
          'Tambah Produk Lab',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 10, bottom: 10),
            child: ElevatedButton(
              onPressed: _saveLabProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal[500],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: const Text('Simpan'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Product Name Field
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Produk Lab *',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nama produk lab tidak boleh kosong';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Nama Item Pemeriksaan Section
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Item Pemeriksaan',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Table(
                        border: TableBorder.all(color: Colors.grey[200]!),
                        columnWidths: const {
                          0: FlexColumnWidth(1),
                          1: FlexColumnWidth(2),
                          2: FlexColumnWidth(4),
                          3: FlexColumnWidth(3),
                          4: FlexColumnWidth(2),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(color: Colors.grey[50]),
                            children: const [
                              Padding(padding: EdgeInsets.all(8.0), child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Kode.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Nama Item Pemeriksaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Referensi Nilai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            ],
                          ),
                          ...List<TableRow>.generate(_testItems.length, (index) {
                            final item = _testItems[index];
                            return TableRow(
                              children: [
                                Padding(padding: const EdgeInsets.all(8.0), child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(item['code'] ?? '-', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(item['name'] ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(item['ref'] ?? '-', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(item['unit'] ?? '-', style: const TextStyle(fontSize: 12))),
                              ],
                            );
                          }),
                          TableRow(
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text('+', style: TextStyle(color: Colors.grey)),
                              ),
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text('-', style: TextStyle(color: Colors.grey)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _testItems.add({
                                        'code': 'LAB-0${_testItems.length + 1}',
                                        'name': 'Gula Darah Sewaktu',
                                        'ref': '70 - 140',
                                        'unit': 'mg/dL'
                                      });
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Pilih Pemeriksaan', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                        Icon(Icons.arrow_drop_down, color: Colors.grey, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Produk/Jasa Section
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Produk/Jasa',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Table(
                        border: TableBorder.all(color: Colors.grey[200]!),
                        columnWidths: const {
                          0: FlexColumnWidth(1),
                          1: FlexColumnWidth(4),
                          2: FlexColumnWidth(2),
                          3: FlexColumnWidth(2),
                          4: FlexColumnWidth(2),
                          5: FlexColumnWidth(2),
                          6: FlexColumnWidth(2),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(color: Colors.grey[50]),
                            children: const [
                              Padding(padding: EdgeInsets.all(8.0), child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Nama Produk/Jasa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Opsi Harga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Harga Jual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('Sub Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            ],
                          ),
                          ...List<TableRow>.generate(_includedProducts.length, (index) {
                            final prod = _includedProducts[index];
                            return TableRow(
                              children: [
                                Padding(padding: const EdgeInsets.all(8.0), child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(prod['name'] ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text('${prod['qty']}', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(prod['unit'] ?? '', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(prod['priceOption'] ?? '', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text('Rp ${_formatRupiah(prod['price'])}', style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text('Rp ${_formatRupiah(prod['qty'] * prod['price'])}', style: const TextStyle(fontSize: 12))),
                              ],
                            );
                          }),
                          TableRow(
                            children: [
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text('+', style: TextStyle(color: Colors.grey)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: InkWell(
                                  onTap: () {
                                    if (globalAppState.products.isNotEmpty) {
                                      final firstProd = globalAppState.products.first;
                                      setState(() {
                                        _includedProducts.add({
                                          'name': firstProd.name,
                                          'qty': 1,
                                          'unit': firstProd.unit,
                                          'priceOption': 'Umum',
                                          'price': firstProd.sellingPrice,
                                        });
                                        // Update total
                                        final currentTotal = double.tryParse(_totalController.text) ?? 0.0;
                                        _totalController.text = (currentTotal + firstProd.sellingPrice).toStringAsFixed(0);
                                      });
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('Tambahkan Produk', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  ),
                                ),
                              ),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Bottom input bar
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _totalController,
                              keyboardType: TextInputType.number,
                              onChanged: (val) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Total Harga Barang (Rp)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _discountController,
                              keyboardType: TextInputType.number,
                              onChanged: (val) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Diskon (Rp)',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Catatan',
                          hintText: 'Masukkan Catatan jika ada',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: _lockStock,
                            activeColor: AppColors.primary,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _lockStock = val;
                                });
                              }
                            },
                          ),
                          const Text('Kunci stok isi paket di kasir', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text(
                            'TOTAL  ',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                          Text(
                            'Rp ${_formatRupiah(finalTotal)},00',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
