import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  bool _isCreateMode = false;
  bool _isDetailMode = false;
  PurchaseOrder? _selectedDetailOrder;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Form states for creating a new PO
  String? _selectedSupplier;
  final _spNumberController = TextEditingController();
  final _orderDateController = TextEditingController(text: '08/07/2026');
  String _selectedSpType = 'Biasa';
  String _selectedPaymentMethod = 'Tunai';
  final _dueDateController = TextEditingController();
  final _ordererController = TextEditingController(text: 'Admin');
  final _notesController = TextEditingController();

  // Selected products list for the PO rows
  final List<Map<String, dynamic>> _poRows = [
    {
      'product': null, // Product object from Master Data
      'quantity': 1,
      'price': 0.0,
      'notes': '',
    }
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _spNumberController.dispose();
    _orderDateController.dispose();
    _dueDateController.dispose();
    _ordererController.dispose();
    _notesController.dispose();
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

  void _addNewRow() {
    setState(() {
      _poRows.add({
        'product': null,
        'quantity': 1,
        'price': 0.0,
        'notes': '',
      });
    });
  }

  void _removeRow(int index) {
    if (_poRows.length > 1) {
      setState(() {
        _poRows.removeAt(index);
      });
    }
  }

  void _savePurchaseOrder() {
    // Validate if at least one product is selected
    final validRows = _poRows.where((r) => r['product'] != null).toList();
    if (validRows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu produk untuk pesanan!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final String spNum = _spNumberController.text.trim().isEmpty
        ? 'POR-260708-00${globalAppState.purchaseOrders.length + 1}'
        : _spNumberController.text.trim();

    final List<PurchaseOrderItem> items = validRows.map((r) {
      final Product p = r['product'] as Product;
      return PurchaseOrderItem(
        productName: p.name,
        sku: p.code,
        systemStock: p.stock.toDouble(),
        quantity: r['quantity'] as int,
        unit: p.unit,
        purchasePrice: r['price'] as double,
        notes: r['notes'] as String,
      );
    }).toList();

    final newOrder = PurchaseOrder(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      orderDate: _orderDateController.text,
      spNumber: spNum,
      supplierName: _selectedSupplier ?? '',
      spType: _selectedSpType,
      paymentMethod: _selectedPaymentMethod,
      dueDate: _dueDateController.text,
      orderer: _ordererController.text,
      notes: _notesController.text,
      items: items,
    );

    globalAppState.addPurchaseOrder(newOrder);

    setState(() {
      _isCreateMode = false;
      // Reset form states
      _spNumberController.clear();
      _dueDateController.clear();
      _notesController.clear();
      _poRows.clear();
      _poRows.add({
        'product': null,
        'quantity': 1,
        'price': 0.0,
        'notes': '',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesanan Pembelian "$spNum" berhasil disimpan!'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  void _selectProductForRow(int index, Product p) {
    setState(() {
      _poRows[index]['product'] = p;
      // Autocomplete HPP (Harga Beli) or fallback to 70% of sell price
      _poRows[index]['price'] = p.purchasePrice > 0 ? p.purchasePrice : p.sellingPrice * 0.7;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCreateMode) {
      return _buildCreateFormView();
    }
    if (_isDetailMode && _selectedDetailOrder != null) {
      return _buildDetailFormView();
    }
    return _buildListView();
  }

  Widget _buildListView() {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final filteredOrders = globalAppState.purchaseOrders.where((o) {
          final query = _searchQuery.toLowerCase();
          return o.spNumber.toLowerCase().contains(query) ||
              o.supplierName.toLowerCase().contains(query) ||
              o.items.any((item) => item.productName.toLowerCase().contains(query));
        }).toList();

        double totalOrdersVal = 0.0;
        for (var o in filteredOrders) {
          totalOrdersVal += o.totalAmount;
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Pesanan Pembelian',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isCreateMode = true;
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Pesanan Baru'),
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
                // Filter Row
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
                      child: filteredOrders.isEmpty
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
                                    DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('No. SP', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Supplier', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Status Penerimaan', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                  rows: List<DataRow>.generate(filteredOrders.length, (index) {
                                    final order = filteredOrders[index];
                                    final firstItemName = order.items.isNotEmpty ? order.items[0].productName : '-';
                                    final extraCount = order.items.length > 1 ? order.items.length - 1 : 0;

                                    return DataRow(
                                      cells: [
                                        DataCell(Text('${index + 1}')),
                                        DataCell(Text(order.orderDate)),
                                        DataCell(Text(order.spNumber, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                                        DataCell(Text(order.supplierName)),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  firstItemName,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 12),
                                                ),
                                              ),
                                              if (extraCount > 0) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(4)),
                                                  child: Text(
                                                    '+$extraCount lainnya',
                                                    style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        DataCell(Text(order.receiptStatus)),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
                                            child: Text(
                                              order.status,
                                              style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 10),
                                            ),
                                          ),
                                        ),
                                        DataCell(Text(formatRupiah(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold))),
                                        DataCell(
                                          Row(
                                            children: [
                                              ElevatedButton(
                                                onPressed: () {
                                                  setState(() {
                                                    _selectedDetailOrder = order;
                                                    _isDetailMode = true;
                                                  });
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.blue[50],
                                                  foregroundColor: Colors.blue[800],
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  minimumSize: Size.zero,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                ),
                                                child: const Text('Detail', style: TextStyle(fontSize: 11)),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                onPressed: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) {
                                                      return AlertDialog(
                                                        title: const Text('Hapus Pesanan'),
                                                        content: Text('Apakah Anda yakin ingin menghapus pesanan "${order.spNumber}"?'),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () => Navigator.pop(context),
                                                            child: const Text('Batal'),
                                                          ),
                                                          ElevatedButton(
                                                            onPressed: () {
                                                              globalAppState.removePurchaseOrder(order.id);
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
                const SizedBox(height: 16),

                // Bottom Panel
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
                      const Text(
                        'Rekap dari 1 Jul 2026 s.d. 8 Jul 2026',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text('Total Nilai Pesanan', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                              const SizedBox(width: 8),
                              Text(
                                ': ${formatRupiah(totalOrdersVal)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Text('Jumlah Pesanan', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                              const SizedBox(width: 8),
                              Text(
                                ': ${filteredOrders.length} x',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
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

  Widget _buildCreateFormView() {
    double totalPoAmount = 0.0;
    for (var r in _poRows) {
      if (r['product'] != null) {
        totalPoAmount += (r['quantity'] as int) * (r['price'] as double);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            setState(() {
              _isCreateMode = false;
            });
          },
        ),
        title: const Text(
          'Buat Pesanan Pembelian',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 12, bottom: 12),
            child: ElevatedButton(
              onPressed: _savePurchaseOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text('Simpan'),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Input Panel
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSupplier,
                        decoration: const InputDecoration(
                          labelText: 'Supplier',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: globalAppState.suppliers
                            .map((s) => DropdownMenuItem(value: s.name, child: Text(s.name)))
                            .toList(),
                        onChanged: (val) => _selectedSupplier = val,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12),
                        ),
                        child: const Icon(Icons.add, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _spNumberController,
                        decoration: const InputDecoration(
                          labelText: 'No. Surat Pesanan *',
                          hintText: 'Kosongkan untuk Otomatis',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _orderDateController,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Pemesanan',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSpType,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Surat Pesanan',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Biasa', child: Text('Biasa')),
                          DropdownMenuItem(value: 'Umum', child: Text('Umum')),
                          DropdownMenuItem(value: 'Prekursor', child: Text('Prekursor')),
                          DropdownMenuItem(value: 'OOT', child: Text('OOT (Obat-Obat Tertentu)')),
                          DropdownMenuItem(value: 'Psikotropika', child: Text('Psikotropika')),
                          DropdownMenuItem(value: 'Narkotika', child: Text('Narkotika')),
                          DropdownMenuItem(value: 'Alkes', child: Text('Alkes')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedSpType = val;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedPaymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Metode Pembayaran',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                          DropdownMenuItem(value: 'Kredit', child: Text('Kredit')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedPaymentMethod = val;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _dueDateController,
                        decoration: const InputDecoration(
                          labelText: 'Jatuh Tempo Pembayaran',
                          hintText: 'DD/MM/YYYY',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Product List Rows Table
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Table Header
                  Container(
                    color: Colors.grey[100],
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    child: const Row(
                      children: [
                        SizedBox(width: 30, child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(flex: 3, child: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Stok Sistem', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Harga Beli Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Sub Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Keterangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        SizedBox(width: 60, child: Text('Action', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
                      ],
                    ),
                  ),

                  // Table Body Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: _poRows.length,
                      itemBuilder: (context, index) {
                        final row = _poRows[index];
                        final Product? p = row['product'] as Product?;

                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
                          child: Row(
                            children: [
                              SizedBox(width: 30, child: Text('${index + 1}')),

                              // Product Selection Search
                              Expanded(
                                flex: 3,
                                child: InkWell(
                                  onTap: () {
                                    // Open selection dialog containing products from AppState
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('Pilih Produk dari Master Data'),
                                          content: Container(
                                            width: 400,
                                            height: 300,
                                            child: ListView.builder(
                                              itemCount: globalAppState.products.length,
                                              itemBuilder: (context, pIndex) {
                                                final prod = globalAppState.products[pIndex];
                                                return ListTile(
                                                  title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                  subtitle: Text('SKU: ${prod.code} | Stok: ${prod.stock} | Satuan: ${prod.unit}'),
                                                  trailing: Text('Rp. ${prod.sellingPrice.round()}'),
                                                  onTap: () {
                                                    _selectProductForRow(index, prod);
                                                    Navigator.pop(context);
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      p != null ? p.name : 'Pilih Produk',
                                      style: TextStyle(
                                        color: p != null ? AppColors.textPrimary : Colors.grey[400],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Stok Sistem
                              Expanded(
                                child: Text(p != null ? '${p.stock} ${p.unit}' : '-', style: const TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),

                              // Kuantitas Input
                              Expanded(
                                child: TextFormField(
                                  initialValue: row['quantity'].toString(),
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                  onChanged: (val) {
                                    setState(() {
                                      _poRows[index]['quantity'] = int.tryParse(val.trim()) ?? 1;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Satuan
                              Expanded(
                                child: Text(p != null ? p.unit : '-', style: const TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 8),

                              // Harga Beli Satuan Input
                              Expanded(
                                child: TextFormField(
                                  key: Key('${p?.code}_price'),
                                  initialValue: p != null ? row['price'].toString() : '',
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, prefixText: 'Rp '),
                                  onChanged: (val) {
                                    setState(() {
                                      _poRows[index]['price'] = double.tryParse(val.trim()) ?? 0.0;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Sub Total
                              Expanded(
                                child: Text(
                                  formatRupiah(p != null ? (row['quantity'] as int) * (row['price'] as double) : 0.0),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Keterangan
                              Expanded(
                                child: TextFormField(
                                  initialValue: row['notes'] as String,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                  onChanged: (val) {
                                    _poRows[index]['notes'] = val;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Row Actions (Add empty row "+" or delete row)
                              SizedBox(
                                width: 60,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: Colors.blue, size: 20),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: _addNewRow,
                                    ),
                                    if (_poRows.length > 1) ...[
                                      const SizedBox(width: 6),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () => _removeRow(index),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Add product simultaneously helper button
                  Container(
                    padding: const EdgeInsets.all(12),
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.bolt, size: 16, color: Colors.orange),
                      label: const Text('Tambah Produk Sekaligus', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            color: Colors.grey[50],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _ordererController.text,
                    decoration: const InputDecoration(
                      labelText: 'Pemesan',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                    ],
                    onChanged: (val) {
                      if (val != null) _ordererController.text = val;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Catatan',
                      hintText: 'Tulis catatan pesanan di sini',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('TOTAL', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(totalPoAmount),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailFormView() {
    final order = _selectedDetailOrder!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            setState(() {
              _isDetailMode = false;
              _selectedDetailOrder = null;
            });
          },
        ),
        title: const Text(
          'Detail Pesanan Pembelian',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Input Panel (Read-only / Disabled styling)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: order.supplierName,
                        decoration: const InputDecoration(
                          labelText: 'Supplier',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: order.supplierName, child: Text(order.supplierName)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12),
                        ),
                        child: const Icon(Icons.add, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: order.spNumber,
                        decoration: const InputDecoration(
                          labelText: 'No. Surat Pesanan *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: order.orderDate.split(' ')[0],
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Pemesanan',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: order.spType,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Surat Pesanan',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: order.spType, child: Text(order.spType)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: order.paymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Metode Pembayaran',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: order.paymentMethod, child: Text(order.paymentMethod)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: order.dueDate.isEmpty ? '-' : order.dueDate,
                        decoration: const InputDecoration(
                          labelText: 'Jatuh Tempo Pembayaran',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                          enabled: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Product List Rows Table
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  // Table Header
                  Container(
                    color: Colors.grey[100],
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    child: const Row(
                      children: [
                        SizedBox(width: 30, child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(flex: 3, child: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Stok Sistem', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Sudah Diterima', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Harga Beli Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Sub Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        Expanded(child: Text('Keterangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      ],
                    ),
                  ),

                  // Table Body Rows (Read-only)
                  Expanded(
                    child: ListView.builder(
                      itemCount: order.items.length + 1, // Add 1 row at bottom for "+ Pilih Produk" placeholder
                      itemBuilder: (context, index) {
                        if (index == order.items.length) {
                          // Bottom Placeholder "+ Pilih Produk"
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.add, size: 16, color: Colors.grey),
                                const SizedBox(width: 12),
                                Container(
                                  width: 120,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey[200]!),
                                    borderRadius: BorderRadius.circular(4),
                                    color: Colors.grey[50],
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text('Pilih Produk', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                ),
                              ],
                            ),
                          );
                        }

                        final item = order.items[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
                          child: Row(
                            children: [
                              SizedBox(width: 30, child: Text('${index + 1}')),

                              // Produk
                              Expanded(
                                flex: 3,
                                child: Text(item.productName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),

                              // Stok Sistem
                              Expanded(
                                child: Row(
                                  children: [
                                    Text('${item.systemStock.toStringAsFixed(2).replaceAll('.', ',')} ${item.unit}', style: const TextStyle(fontSize: 11)),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.refresh, size: 12, color: Colors.green),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Kuantitas Input (disabled)
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                  child: Text('${item.quantity}', style: const TextStyle(fontSize: 12)),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Satuan
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                  child: Text(item.unit, style: const TextStyle(fontSize: 11)),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Sudah Diterima
                              Expanded(
                                child: Row(
                                  children: [
                                    Text('0 ${item.unit.split(' ')[0]}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.info_outline, size: 12, color: Colors.blue),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Harga Beli Satuan Input (disabled)
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                  child: Text(
                                    item.purchasePrice.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.'),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Sub Total
                              Expanded(
                                child: Text(
                                  formatRupiah(item.subtotal),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Keterangan
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
                                  child: Text(item.notes.isEmpty ? '-' : item.notes, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            color: Colors.grey[50],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: order.orderer,
                    decoration: const InputDecoration(
                      labelText: 'Pemesan',
                      border: OutlineInputBorder(),
                      isDense: true,
                      enabled: false,
                    ),
                    items: [
                      DropdownMenuItem(value: order.orderer, child: Text(order.orderer)),
                    ],
                    onChanged: null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: order.notes,
                    decoration: const InputDecoration(
                      labelText: 'Catatan',
                      border: OutlineInputBorder(),
                      isDense: true,
                      enabled: false,
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('TOTAL', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(order.totalAmount),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
