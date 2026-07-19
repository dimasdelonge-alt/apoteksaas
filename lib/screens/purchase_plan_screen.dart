import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class PurchasePlanScreen extends StatefulWidget {
  const PurchasePlanScreen({super.key});

  @override
  State<PurchasePlanScreen> createState() => _PurchasePlanScreenState();
}

class _PurchasePlanScreenState extends State<PurchasePlanScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String formatRupiah(double val) {
    final integerPart = val.round().toString();
    final chars = integerPart.split('');
    var result = '';
    var count = 0;
    for (var i = chars.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        result = '.$result';
      }
      result = chars[i] + result;
      count++;
    }
    return 'Rp. $result';
  }

  void _showAddDialog() {
    final formKey = GlobalKey<FormState>();
    final productController = TextEditingController();
    final skuController = TextEditingController();
    final supplierController = TextEditingController();
    final qtyController = TextEditingController();
    final stockController = TextEditingController();
    final priceController = TextEditingController();
    final unitController = TextEditingController();
    String selectedSpType = 'Tidak ditentukan';

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tambah Rencana Pembelian',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),

                // Form Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            controller: productController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Produk *',
                              hintText: 'Masukkan nama produk',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama produk wajib diisi' : null,
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: skuController,
                            decoration: const InputDecoration(
                              labelText: 'SKU / Kode Produk',
                              hintText: 'Contoh: SKU: AM004',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            value: selectedSpType,
                            decoration: const InputDecoration(
                              labelText: 'Jenis SP *',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Tidak ditentukan', child: Text('Tidak ditentukan')),
                              DropdownMenuItem(value: 'Reguler', child: Text('Reguler')),
                              DropdownMenuItem(value: 'Prekursor', child: Text('Prekursor')),
                              DropdownMenuItem(value: 'OOT', child: Text('OOT (Obat-Obat Tertentu)')),
                              DropdownMenuItem(value: 'Psikotropika', child: Text('Psikotropika')),
                              DropdownMenuItem(value: 'Narkotika', child: Text('Narkotika')),
                            ],
                            onChanged: (val) {
                              if (val != null) selectedSpType = val;
                            },
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: supplierController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Supplier *',
                              hintText: 'Contoh: PT.TRIDAYA SAKTI MEDIKA',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            validator: (val) => (val == null || val.trim().isEmpty) ? 'Supplier wajib diisi' : null,
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: qtyController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Kuantitas *',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) return 'Wajib';
                                    if (int.tryParse(val.trim()) == null) return 'Angka';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: unitController,
                                  decoration: const InputDecoration(
                                    labelText: 'Satuan (Unit)',
                                    hintText: 'Contoh: BTL, BOX',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Wajib' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: stockController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Sisa Stok *',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) return 'Wajib';
                                    if (double.tryParse(val.trim()) == null) return 'Angka';
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: priceController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Harga Beli Satuan *',
                                    prefixText: 'Rp. ',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  validator: (val) {
                                    if (val == null || val.trim().isEmpty) return 'Wajib';
                                    if (double.tryParse(val.trim()) == null) return 'Angka';
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Footer Actions
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            final qty = int.tryParse(qtyController.text.trim()) ?? 1;
                            final stock = double.tryParse(stockController.text.trim()) ?? 0.0;
                            final price = double.tryParse(priceController.text.trim()) ?? 0.0;

                            final newPlan = PurchasePlan(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              productName: productController.text.trim(),
                              sku: skuController.text.trim().isEmpty ? 'SKU: -' : skuController.text.trim(),
                              spType: selectedSpType,
                              supplierName: supplierController.text.trim(),
                              quantity: qty,
                              remainingStock: stock,
                              purchasePrice: price,
                              unit: unitController.text.trim().toUpperCase(),
                            );

                            globalAppState.addPurchasePlan(newPlan);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Rencana Pembelian "${newPlan.productName}" berhasil dibuat!'),
                                backgroundColor: AppColors.accent,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final plans = globalAppState.purchasePlans.where((p) {
          final query = _searchQuery.toLowerCase();
          return p.productName.toLowerCase().contains(query) || p.sku.toLowerCase().contains(query) || p.supplierName.toLowerCase().contains(query);
        }).toList();

        final bool isAllSelected = plans.isNotEmpty && plans.every((p) => p.isSelected);

        // Rekap Calculations
        final int jumlahProduk = plans.length;
        final int produkDipilih = plans.where((p) => p.isSelected).length;

        double totalHarga = 0.0;
        for (var p in plans) {
          totalHarga += (p.quantity * p.purchasePrice);
        }

        double totalHargaDipilih = 0.0;
        for (var p in plans) {
          if (p.isSelected) {
            totalHargaDipilih += (p.quantity * p.purchasePrice);
          }
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: Row(
              children: [
                const Text(
                  'Rencana Pembelian',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Icon(Icons.lightbulb_outline, color: Colors.blue[600], size: 20),
              ],
            ),
            automaticallyImplyLeading: false,
            actions: [
              // Penawaran Sales Button
              Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 10, bottom: 10),
                child: ElevatedButton.icon(
                  onPressed: _showAddDialog,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Penawaran Sales'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
              // Filter Button
              Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 10, bottom: 10),
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.filter_list, size: 16, color: AppColors.primary),
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                          child: const Text(
                            '1',
                            style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  label: const Text('Filter', style: TextStyle(color: AppColors.primary)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
              // Export button
              IconButton(
                icon: const Icon(Icons.download, color: AppColors.textSecondary),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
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
                      child: plans.isEmpty
                          ? const Center(
                              child: Text(
                                'Data tidak ditemukan',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            )
                          : Column(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.vertical,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                                        columns: [
                                          DataColumn(
                                            label: Row(
                                              children: [
                                                Checkbox(
                                                  value: isAllSelected,
                                                  onChanged: (val) {
                                                    if (val != null) {
                                                      globalAppState.toggleAllPurchasePlans(val);
                                                    }
                                                  },
                                                ),
                                                const Text('Pilih', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                          const DataColumn(label: Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Jenis SP', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('', style: TextStyle(fontWeight: FontWeight.bold))), // Small lock column
                                          const DataColumn(label: Text('Nama Supplier', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Sisa Stok', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Harga Beli Satuan', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Keterangan', style: TextStyle(fontWeight: FontWeight.bold))),
                                          const DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                                        ],
                                        rows: List<DataRow>.generate(plans.length, (index) {
                                          final plan = plans[index];
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                Checkbox(
                                                  value: plan.isSelected,
                                                  onChanged: (val) {
                                                    if (val != null) {
                                                      globalAppState.togglePurchasePlanSelection(plan.id, val);
                                                    }
                                                  },
                                                ),
                                              ),
                                              DataCell(
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      plan.productName,
                                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      'SKU: ${plan.sku}',
                                                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              DataCell(Text(plan.spType, style: const TextStyle(fontSize: 12))),
                                              DataCell(Icon(Icons.lock_open, size: 14, color: Colors.grey[400])),
                                              DataCell(Text(plan.supplierName, style: const TextStyle(fontSize: 12))),
                                              DataCell(Text('${plan.quantity} ${plan.unit}', style: const TextStyle(fontSize: 12))),
                                              DataCell(Text('${plan.remainingStock.toStringAsFixed(2).replaceAll('.', ',')} ${plan.unit}', style: const TextStyle(fontSize: 12))),
                                              DataCell(
                                                Text(
                                                  // Show clean rounding for 5600 or 7000
                                                  'Rp. ${plan.purchasePrice.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}/${plan.unit}',
                                                  style: const TextStyle(fontSize: 12),
                                                ),
                                              ),
                                              DataCell(Text(plan.notes.isEmpty ? '-' : plan.notes, style: const TextStyle(fontSize: 12))),
                                              DataCell(
                                                Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    // Red bin delete button
                                                    IconButton(
                                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(),
                                                      onPressed: () {
                                                        showDialog(
                                                          context: context,
                                                          builder: (context) {
                                                            return AlertDialog(
                                                              title: const Text('Hapus Rencana'),
                                                              content: Text('Apakah Anda yakin ingin menghapus rencana pembelian untuk "${plan.productName}"?'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () => Navigator.pop(context),
                                                                  child: const Text('Batal'),
                                                                ),
                                                                ElevatedButton(
                                                                  onPressed: () {
                                                                    globalAppState.removePurchasePlan(plan.id);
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
                                                    ),
                                                    const SizedBox(width: 8),
                                                    // Blue PO action split button
                                                    IconButton(
                                                      icon: const Icon(Icons.receipt_long, color: Colors.blue, size: 18),
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(),
                                                      onPressed: () {
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          SnackBar(
                                                            content: Text('Pesanan Pembelian (PO) berhasil dibuat dari "${plan.productName}"!'),
                                                            backgroundColor: AppColors.accent,
                                                          ),
                                                        );
                                                      },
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
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Rekap Data Bottom Panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Rekap Data',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                          ),
                          const Icon(Icons.keyboard_arrow_up, color: Colors.grey, size: 20),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 140,
                                      child: Text('Jumlah Produk', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    ),
                                    Text(
                                      ': $jumlahProduk produk',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 140,
                                      child: Text('Produk Dipilih', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    ),
                                    Text(
                                      ': $produkDipilih produk',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 140,
                                      child: Text('Total Harga', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    ),
                                    Text(
                                      ': ${formatRupiah(totalHarga)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 140,
                                      child: Text('Harga Produk Dipilih', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    ),
                                    Text(
                                      ': ${formatRupiah(totalHargaDipilih)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
