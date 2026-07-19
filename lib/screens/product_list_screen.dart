import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => const _AddProductDialog(),
    );
  }

  void _showEditProductDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => _AddProductDialog(existing: product),
    );
  }

  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Produk'),
          content: Text('Apakah Anda yakin ingin menghapus produk "${product.name}"?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                globalAppState.removeProduct(product.code);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Produk "${product.name}" berhasil dihapus.')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final filteredProducts = globalAppState.products.where((p) {
          final query = _searchQuery.toLowerCase();
          return p.name.toLowerCase().contains(query) || 
              p.code.toLowerCase().contains(query) || 
              p.category.toLowerCase().contains(query) ||
              p.activeIngredient.toLowerCase().contains(query);
        }).toList();

        // Calculate bottom status stats
        final totalSold = globalAppState.products.length;
        final potentialLoss = globalAppState.products.where((p) => p.sellingPrice < p.purchasePrice).length;
        final notSold = 0;
        final negativeStock = globalAppState.products.where((p) => p.stock < 0).length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Daftar Produk',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.qr_code, size: 16, color: Colors.teal),
                      label: const Text('Cetak Barcode', style: TextStyle(color: Colors.teal)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.teal),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _showAddProductDialog,
                      icon: const Icon(Icons.add, size: 16, color: Colors.white),
                      label: const Text('Tambah Produk', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal[600],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search & Filter Row
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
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
                            hintText: 'Cari data',
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.search, size: 16),
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.filter_alt_outlined, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text('Filter', style: TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),

              // Table area
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: filteredProducts.isEmpty
                      ? const Center(
                          child: Text('Data tidak ditemukan', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                              columnSpacing: 24,
                              columns: const [
                                DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Nama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Rak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Harga Pokok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Harga Jual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Min. Markup', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              ],
                              rows: List.generate(filteredProducts.length, (idx) {
                                final p = filteredProducts[idx];
                                final markup = p.purchasePrice <= 0
                                    ? 0
                                    : (((p.sellingPrice - p.purchasePrice) / p.purchasePrice) * 100).round();
                                return DataRow(
                                  cells: [
                                    DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                    DataCell(
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(p.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                            Text('SKU: ${p.code}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(p.storageShelf, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text('${p.stock} ${p.unit}', style: const TextStyle(fontSize: 11))),
                                    DataCell(Text('Rp ${p.purchasePrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                    DataCell(Text('Rp ${p.sellingPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                    DataCell(Text('$markup%', style: const TextStyle(fontSize: 11))),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green[50],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'Dijual',
                                          style: TextStyle(color: Colors.green[700], fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          OutlinedButton(
                                            onPressed: () => _showEditProductDialog(p),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              side: BorderSide(color: Colors.blue[300]!),
                                              minimumSize: Size.zero,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                            ),
                                            child: Text('Edit', style: TextStyle(fontSize: 10, color: Colors.blue[700])),
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () => _deleteProduct(p),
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

              // Bottom Stats Row
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text(
                        'Kondisi Produk:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                      ),
                      const SizedBox(width: 16),
                      _buildStatItem('Produk Dijual', '$totalSold produk'),
                      _buildStatDivider(),
                      _buildStatItem('Produk Berpotensi Rugi', '$potentialLoss produk', isWarning: potentialLoss > 0),
                      _buildStatDivider(),
                      _buildStatItem('Produk Tidak Dijual', '$notSold produk'),
                      _buildStatDivider(),
                      _buildStatItem('Produk Stok Negatif', '$negativeStock produk', isWarning: negativeStock > 0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 12,
      width: 1,
      color: Colors.grey[300],
      margin: const EdgeInsets.symmetric(horizontal: 12),
    );
  }

  Widget _buildStatItem(String label, String val, {bool isWarning = false}) {
    return Row(
      children: [
        Text('$label : ', style: const TextStyle(fontSize: 11, color: Colors.black54)),
        Text(
          val,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isWarning ? Colors.red : Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _AddProductDialog extends StatefulWidget {
  final Product? existing;
  const _AddProductDialog({this.existing});

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _factoryController = TextEditingController();
  final _skuController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _minStockController = TextEditingController();
  final _maxStockController = TextEditingController();
  final _activeIngredientController = TextEditingController();

  String _selectedType = 'Obat';
  String _selectedTax = 'PPN';
  String _selectedUnit = 'Strip';
  String _selectedShelf = 'Rak A-1';
  String? _selectedCategory;
  bool _isForSale = true;
  bool _requiresPrescription = false;
  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameController.text = e.name;
      _factoryController.text = e.factoryName;
      _skuController.text = e.code;
      _barcodeController.text = e.barcode;
      _purchasePriceController.text = e.purchasePrice.toStringAsFixed(0);
      _sellingPriceController.text = e.sellingPrice.toStringAsFixed(0);
      _minStockController.text = e.minStock.toString();
      _maxStockController.text = e.maxStock.toString();
      _activeIngredientController.text = e.activeIngredient;
      _selectedType = e.productType;
      _selectedTax = e.taxType;
      _selectedUnit = e.unit;
      _selectedShelf = e.storageShelf;
      _selectedCategory = e.category;
      _requiresPrescription = e.requiresPrescription;
    } else {
      _skuController.text = 'P00${globalAppState.products.length + 1}';
      _minStockController.text = '10';
      _maxStockController.text = '1000';
      _selectedCategory = globalAppState.categories.isNotEmpty ? globalAppState.categories.first : null;
      _selectedUnit = globalAppState.units.isNotEmpty ? globalAppState.units.first : 'Pcs';
      _selectedShelf = globalAppState.shelves.isNotEmpty ? globalAppState.shelves.first : '-';
    }
    if (_selectedCategory != null &&
        globalAppState.categories.isNotEmpty &&
        !globalAppState.categories.contains(_selectedCategory)) {
      _selectedCategory = globalAppState.categories.first;
    }
    if (globalAppState.units.isNotEmpty && !globalAppState.units.contains(_selectedUnit)) {
      _selectedUnit = globalAppState.units.first;
    }
    if (globalAppState.shelves.isNotEmpty && !globalAppState.shelves.contains(_selectedShelf)) {
      _selectedShelf = globalAppState.shelves.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _factoryController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _minStockController.dispose();
    _maxStockController.dispose();
    _activeIngredientController.dispose();
    super.dispose();
  }

  void _generateSku() {
    setState(() {
      _skuController.text = 'P${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    });
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        code: _skuController.text.trim(),
        name: _nameController.text.trim(),
        category: _selectedCategory ?? 'Umum',
        sellingPrice: double.parse(_sellingPriceController.text),
        stock: _isEdit ? widget.existing!.stock : 0,
        unit: _selectedUnit,
        productType: _selectedType,
        factoryName: _factoryController.text.trim().isNotEmpty ? _factoryController.text.trim() : 'Generik',
        barcode: _barcodeController.text.trim(),
        taxType: _selectedTax,
        purchasePrice: _selectedType == 'Jasa' ? 0.0 : double.parse(_purchasePriceController.text),
        minStock: int.parse(_minStockController.text),
        maxStock: int.parse(_maxStockController.text),
        activeIngredient: _activeIngredientController.text.trim(),
        storageShelf: _selectedShelf,
        requiresPrescription: _requiresPrescription,
        expiryDate: _isEdit ? widget.existing!.expiryDate : '',
      );

      if (_isEdit) {
        globalAppState.updateProduct(product);
      } else {
        globalAppState.addProduct(product);
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? 'Produk "${product.name}" berhasil diperbarui.'
              : 'Produk "${product.name}" berhasil didaftarkan di Master Data!'),
          backgroundColor: AppColors.accent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 550,
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF1E88E5),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEdit ? 'Edit Produk' : 'Tambah Produk Baru',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Informasi Dasar Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      const Text('Tipe Produk *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Row(
                        children: ['Umum', 'Obat', 'Alkes', 'Jasa'].map((typeOption) {
                          final isSel = _selectedType == typeOption;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: ChoiceChip(
                                label: Center(child: Text(typeOption, style: TextStyle(fontSize: 12, color: isSel ? Colors.white : AppColors.textPrimary))),
                                selected: isSel,
                                selectedColor: AppColors.primary,
                                backgroundColor: Colors.grey[100],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                showCheckmark: false,
                                onSelected: (val) {
                                  if (val) setState(() => _selectedType = typeOption);
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Nama Produk *', border: OutlineInputBorder(), isDense: true),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Nama produk wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _factoryController,
                        decoration: const InputDecoration(labelText: 'Nama Pabrik / Manufaktur', border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _skuController,
                              enabled: !_isEdit,
                              decoration: const InputDecoration(labelText: 'SKU (Kode Produk) *', border: OutlineInputBorder(), isDense: true),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Kode SKU wajib diisi';
                                if (!_isEdit && globalAppState.products.any((p) => p.code.toLowerCase() == val.trim().toLowerCase())) {
                                  return 'SKU sudah terpakai';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _isEdit ? null : _generateSku,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Icon(Icons.refresh, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _barcodeController,
                        decoration: const InputDecoration(labelText: 'Barcode', border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedTax,
                              decoration: const InputDecoration(labelText: 'Pajak', border: OutlineInputBorder(), isDense: true),
                              items: const [
                                DropdownMenuItem(value: 'PPN', child: Text('PPN (11%)')),
                                DropdownMenuItem(value: 'Non PPN', child: Text('Non PPN')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedTax = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: globalAppState.units.contains(_selectedUnit) ? _selectedUnit : null,
                              decoration: const InputDecoration(labelText: 'Satuan Utama *', border: OutlineInputBorder(), isDense: true, hintText: 'Isi Master Satuan dulu'),
                              items: globalAppState.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedUnit = val);
                              },
                              validator: (val) => val == null || val.isEmpty ? 'Isi Master Satuan dulu' : null,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      const Text('Harga Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (_selectedType != 'Jasa') ...[
                            Expanded(
                              child: TextFormField(
                                controller: _purchasePriceController,
                                decoration: const InputDecoration(labelText: 'Referensi Harga Pokok (HPP) *', border: OutlineInputBorder(), isDense: true, prefixText: 'Rp '),
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (_selectedType == 'Jasa') return null;
                                  if (val == null || val.isEmpty) return 'Wajib diisi';
                                  if (double.tryParse(val) == null) return 'Harus angka';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: TextFormField(
                              controller: _sellingPriceController,
                              decoration: const InputDecoration(labelText: 'Harga Jual Utama *', border: OutlineInputBorder(), isDense: true, prefixText: 'Rp '),
                              keyboardType: TextInputType.number,
                              validator: (val) {
                                if (val == null || val.isEmpty) return 'Wajib diisi';
                                if (double.tryParse(val) == null) return 'Harus angka';
                                  return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      if (_selectedType != 'Jasa') ...[
                        const Divider(height: 32),
                        const Text('Aturan Pembelian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _minStockController,
                                decoration: const InputDecoration(labelText: 'Stok Minimal', border: OutlineInputBorder(), isDense: true),
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (_selectedType == 'Jasa') return null;
                                  if (val == null || val.isEmpty) return 'Wajib';
                                  if (int.tryParse(val) == null) return 'Angka';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _maxStockController,
                                decoration: const InputDecoration(labelText: 'Stok Maksimal', border: OutlineInputBorder(), isDense: true),
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (_selectedType == 'Jasa') return null;
                                  if (val == null || val.isEmpty) return 'Wajib';
                                  if (int.tryParse(val) == null) return 'Angka';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Divider(height: 32),
                      const Text('Informasi Tambahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                      const SizedBox(height: 8),
                      if (_selectedType == 'Obat') ...[
                        TextFormField(
                          controller: _activeIngredientController,
                          decoration: const InputDecoration(labelText: 'Zat Aktif / Kandungan', border: OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: 12),
                      ],
                      DropdownButtonFormField<String>(
                        value: _selectedCategory != null && globalAppState.categories.contains(_selectedCategory) ? _selectedCategory : null,
                        decoration: const InputDecoration(labelText: 'Kategori *', border: OutlineInputBorder(), isDense: true, hintText: 'Isi Master Kategori dulu'),
                        items: globalAppState.categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                        validator: (val) => val == null ? 'Isi Master Kategori dulu' : null,
                      ),
                      const SizedBox(height: 12),
                      if (_selectedType != 'Jasa') ...[
                        DropdownButtonFormField<String>(
                          value: globalAppState.shelves.contains(_selectedShelf) ? _selectedShelf : null,
                          decoration: const InputDecoration(labelText: 'Rak Penyimpanan', border: OutlineInputBorder(), isDense: true, hintText: 'Opsional / isi Master Rak'),
                          items: globalAppState.shelves.map((sh) => DropdownMenuItem(value: sh, child: Text(sh))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedShelf = val);
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Status Jual', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                Row(
                                  children: [
                                    Text(_isForSale ? 'Dijual' : 'Tidak', style: TextStyle(fontSize: 11, color: _isForSale ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                                    Switch(
                                      value: _isForSale,
                                      onChanged: (val) => setState(() => _isForSale = val),
                                      activeColor: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (_selectedType != 'Jasa') ...[
                            const SizedBox(width: 16),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                    const Text('Wajib Resep', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    Row(
                                      children: [
                                        Text(_requiresPrescription ? 'Wajib' : 'Tidak', style: TextStyle(fontSize: 11, color: _requiresPrescription ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold)),
                                        Switch(
                                          value: _requiresPrescription,
                                          onChanged: (val) => setState(() => _requiresPrescription = val),
                                          activeColor: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Kembali', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Simpan'),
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
