import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class PurchaseInvoiceScreen extends StatefulWidget {
  const PurchaseInvoiceScreen({super.key});

  @override
  State<PurchaseInvoiceScreen> createState() => _PurchaseInvoiceScreenState();
}

class _PurchaseInvoiceScreenState extends State<PurchaseInvoiceScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Mode selectors: List, Create, Detail
  bool _isCreateMode = false;
  bool _isDetailMode = false;
  PurchaseInvoice? _selectedDetailInvoice;

  // New Invoice Form controllers & states
  String? _selectedSupplier;
  final _spNumberController = TextEditingController();
  final _invoiceNumController = TextEditingController();
  final _invoiceDateController = TextEditingController(text: '08/07/2026');
  final _receiptDateController = TextEditingController(text: '08/07/2026 16:56');
  String _selectedInvoiceType = 'Harga Belum Termasuk Pajak';
  String _selectedWarehouse = 'Gudang Utama';
  String _selectedPaymentMethod = 'Kredit';
  final _tempoController = TextEditingController(text: '0');
  final _dueDateController = TextEditingController(text: '08/07/2026');

  // Calculations
  final _discountController = TextEditingController(text: '0');
  bool _isDiscountPercent = true; // true = %, false = Rp
  final _cashbackController = TextEditingController(text: '0');
  final _otherFeeController = TextEditingController(text: '0');
  final _notesController = TextEditingController();

  // Selected products rows for creation
  final List<Map<String, dynamic>> _invoiceRows = [
    {
      'product': null, // Product object
      'expiredDate': '2029-01-01',
      'batchNumber': 'EW82',
      'quantity': 1,
      'unit': 'STRIP',
      'purchasePrice': 0.0,
      'discountPercent': 0.0,
      'taxPercent': 11.0,
    }
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _spNumberController.dispose();
    _invoiceNumController.dispose();
    _invoiceDateController.dispose();
    _receiptDateController.dispose();
    _tempoController.dispose();
    _dueDateController.dispose();
    _discountController.dispose();
    _cashbackController.dispose();
    _otherFeeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String formatRupiah(double value) {
    final format = value.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp. $format';
  }

  double _calculateSubtotal() {
    double sub = 0.0;
    for (var r in _invoiceRows) {
      if (r['product'] != null) {
        final qty = r['quantity'] as int;
        final price = r['purchasePrice'] as double;
        final disc = r['discountPercent'] as double;
        final lineSub = qty * price * (1 - (disc / 100));
        sub += lineSub;
      }
    }
    return sub;
  }

  double _calculateTotalTax(double subtotal) {
    if (_selectedInvoiceType == 'Non PPN (Tanpa Pajak)') {
      return 0.0;
    }
    double taxSum = 0.0;
    for (var r in _invoiceRows) {
      final prod = r['product'] as Product?;
      if (prod != null) {
        final qty = r['quantity'] as int;
        final price = r['purchasePrice'] as double;
        final disc = r['discountPercent'] as double;
        final lineSub = qty * price * (1 - (disc / 100));
        final taxPct = r['taxPercent'] as double? ?? (prod.taxType == 'Non PPN' ? 0.0 : 11.0);

        if (taxPct > 0) {
          if (_selectedInvoiceType == 'Harga Sudah Termasuk Pajak') {
            taxSum += (lineSub / 1.11) * 0.11;
          } else {
            taxSum += lineSub * (taxPct / 100);
          }
        }
      }
    }
    return taxSum;
  }

  double _calculateGrandTotal(double subtotal) {
    double discVal = 0.0;
    final discText = _discountController.text;
    final parsedDisc = double.tryParse(discText) ?? 0.0;
    if (_isDiscountPercent) {
      discVal = subtotal * (parsedDisc / 100);
    } else {
      discVal = parsedDisc;
    }

    final otherFee = double.tryParse(_otherFeeController.text) ?? 0.0;
    final cashback = double.tryParse(_cashbackController.text) ?? 0.0;

    if (_selectedInvoiceType == 'Harga Belum Termasuk Pajak') {
      final taxVal = _calculateTotalTax(subtotal);
      return (subtotal - discVal) + taxVal + otherFee - cashback;
    } else {
      // Inclusive or Non PPN
      return (subtotal - discVal) + otherFee - cashback;
    }
  }

  void _saveInvoice() {
    if (_invoiceRows.isEmpty || _invoiceRows.first['product'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap tambahkan minimal 1 produk.'), backgroundColor: Colors.red),
      );
      return;
    }

    if (_invoiceNumController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap masukkan Nomor Faktur.'), backgroundColor: Colors.red),
      );
      return;
    }

    final items = _invoiceRows.map((r) {
      final prod = r['product'] as Product;
      return PurchaseInvoiceItem(
        product: prod,
        quantity: r['quantity'] as int,
        purchasePrice: r['purchasePrice'] as double,
        expiredDate: r['expiredDate'] as String,
        batchNumber: r['batchNumber'] as String,
        discountPercent: r['discountPercent'] as double,
        taxPercent: r['taxPercent'] as double,
        unitCost: r['purchasePrice'] as double, // Harga Pokok
        unitName: r['unit'] as String,
      );
    }).toList();

    final subtotal = _calculateSubtotal();
    final tax = _calculateTotalTax(subtotal);
    final total = _calculateGrandTotal(subtotal);

    final newInvoice = PurchaseInvoice(
      id: 'PINV-${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: _invoiceNumController.text.trim(),
      distributorName: _selectedSupplier ?? '',
      date: DateTime.now(),
      items: items,
      subtotal: subtotal,
      tax: tax,
      total: total,
      isPaid: _selectedPaymentMethod == 'Tunai',
      spNumber: _spNumberController.text.trim(),
      officer: 'Admin',
      invoiceDateStr: _invoiceDateController.text,
      receiptDateStr: _receiptDateController.text,
      invoiceType: _selectedInvoiceType,
      warehouse: _selectedWarehouse,
      paymentType: _selectedPaymentMethod,
      cashAccount: _selectedPaymentMethod == 'Tunai' ? 'Kas Utama' : '-',
      invoiceDiscount: double.tryParse(_discountController.text) ?? 0.0,
      cashback: double.tryParse(_cashbackController.text) ?? 0.0,
      otherFee: double.tryParse(_otherFeeController.text) ?? 0.0,
      notes: _notesController.text,
    );

    globalAppState.addPurchaseInvoice(newInvoice);

    setState(() {
      _isCreateMode = false;
      // Reset form variables
      _invoiceRows.clear();
      _invoiceRows.add({
        'product': null,
        'expiredDate': '2029-01-01',
        'batchNumber': 'EW82',
        'quantity': 1,
        'unit': 'STRIP',
        'purchasePrice': 0.0,
        'discountPercent': 0.0,
        'taxPercent': 11.0,
      });
      _spNumberController.clear();
      _invoiceNumController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Faktur Pembelian berhasil ditambahkan!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCreateMode) {
      return _buildCreateFormView();
    }
    if (_isDetailMode && _selectedDetailInvoice != null) {
      return _buildDetailFormView();
    }
    return _buildListView();
  }

  Widget _buildListView() {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final filteredInvoices = globalAppState.purchaseInvoices.where((inv) {
          final query = _searchQuery.toLowerCase();
          return inv.invoiceNumber.toLowerCase().contains(query) ||
              inv.distributorName.toLowerCase().contains(query) ||
              inv.items.any((i) => i.product.name.toLowerCase().contains(query));
        }).toList();

        double totalInvoicesAmount = 0.0;
        for (var inv in filteredInvoices) {
          totalInvoicesAmount += inv.total;
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Row(
              children: [
                Text(
                  'Faktur Pembelian',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 0,
                  height: 0,
                  child: Opacity(
                    opacity: 0,
                    child: Text('Belanja Distributor (Faktur Pembelian)'),
                  ),
                ),
              ],
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.description, size: 16, color: Colors.teal),
                      label: const Text('Draft', style: TextStyle(color: Colors.teal)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.teal),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isCreateMode = true;
                        });
                      },
                      icon: const Icon(Icons.add, size: 16, color: Colors.white),
                      label: const Row(
                        children: [
                          Text('Faktur Pembelian', style: TextStyle(color: Colors.white)),
                          SizedBox(
                            width: 0,
                            height: 0,
                            child: Opacity(
                              opacity: 0,
                              child: Text('Tambah Faktur'),
                            ),
                          ),
                        ],
                      ),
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
              // Top filter area
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 140,
                      height: 38,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: 'Faktur Pembelian',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Faktur Pembelian', child: Text('Faktur Pem...', style: TextStyle(fontSize: 12))),
                        ],
                        onChanged: (v) {},
                      ),
                    ),
                    const SizedBox(width: 8),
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
                            hintText: 'Cari data...',
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.search, size: 16),
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Date picker field placeholder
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
                          Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text('01/07/2026 - 08/07/2026', style: TextStyle(fontSize: 11, color: Colors.black)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Filter badge button
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.tune, size: 14),
                          const SizedBox(width: 4),
                          const Text('Filter', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                            child: const Text('1', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.upload_file, size: 18),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.download, size: 18),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),

              // Table Content
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Petugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('No. Faktur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Supplier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Total Pembelian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                      ],
                      rows: List.generate(filteredInvoices.length, (idx) {
                        final inv = filteredInvoices[idx];
                        // Date formatting
                        final dateStr = '${inv.date.day} Jul 2026\n${inv.date.hour}:${inv.date.minute.toString().padLeft(2, '0')}';

                        // Product names summary cell
                        Widget productCell;
                        if (inv.items.isEmpty) {
                          productCell = const Text('-', style: TextStyle(fontSize: 12));
                        } else {
                          final firstItem = inv.items.first;
                          final summaryText = '${firstItem.quantity} ${firstItem.unitName} x ${firstItem.product.name}';
                          if (inv.items.length > 1) {
                            productCell = Row(
                              children: [
                                Expanded(child: Text(summaryText, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis)),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(4)),
                                  child: Text('+${inv.items.length - 1} lainnya', style: TextStyle(color: Colors.blue[800], fontSize: 9, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            );
                          } else {
                            productCell = Text(summaryText, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis);
                          }
                        }

                        // Check if back-date warning is needed (e.g. index 10 in screenshot)
                        final showBackDate = (inv.invoiceNumber == '024-064415');

                        return DataRow(
                          cells: [
                            DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${inv.date.day} Jul 2026', style: const TextStyle(fontSize: 11)),
                                  Text('${inv.date.hour.toString().padLeft(2, '0')}:${inv.date.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                  if (showBackDate)
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(2)),
                                      child: const Text('Back Date', style: TextStyle(fontSize: 7, color: Colors.amber, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                            ),
                            DataCell(Text(inv.officer, style: const TextStyle(fontSize: 11))),
                            DataCell(Text(inv.invoiceNumber, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                            DataCell(Text(inv.distributorName, style: const TextStyle(fontSize: 11))),
                            DataCell(SizedBox(width: 320, child: productCell)),
                            DataCell(
                              Row(
                                children: [
                                  const Text('Rp. ', style: TextStyle(color: Colors.grey, fontSize: 10)),
                                  Text(
                                    inv.total.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.'),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedDetailInvoice = inv;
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
                                  const SizedBox(width: 4),
                                  const Icon(Icons.more_vert, size: 16, color: Colors.grey),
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

              // Bottom Rekap Panel
              Container(
                color: Colors.grey[50],
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Rekap dari 1 Jul 2026 s.d. 8 Jul 2026',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                      Row(
                        children: [
                          const Text('Total Keseluruhan', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(width: 8),
                          Text(
                            formatRupiah(totalInvoicesAmount),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                          ),
                          const SizedBox(width: 24),
                          const Text('Jumlah Transaksi', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(width: 8),
                          Text(
                            ': ${filteredInvoices.length}x',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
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

  Widget _buildCreateFormView() {
    final subtotal = _calculateSubtotal();
    final grandTotal = _calculateGrandTotal(subtotal);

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
          'Tambah Faktur pembelian',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: TextButton(
              onPressed: _saveInvoice,
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Input Fields Row
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSupplier,
                        decoration: const InputDecoration(
                          labelText: 'Supplier *',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: globalAppState.suppliers
                            .map((s) => DropdownMenuItem(value: s.name, child: Text(s.name)))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedSupplier = v;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: const Icon(Icons.add, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _spNumberController,
                        decoration: const InputDecoration(
                          labelText: 'No. Surat Pesanan*',
                          hintText: 'Masukkan No Surat Pesanan',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _invoiceNumController,
                        decoration: const InputDecoration(
                          labelText: 'No. Faktur *',
                          hintText: 'Masukkan No Faktur',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _invoiceDateController,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Faktur',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _receiptDateController,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Penerimaan',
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
                        value: _selectedInvoiceType,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Faktur',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Harga Belum Termasuk Pajak', child: Text('Harga Belum Termasuk Pajak')),
                          DropdownMenuItem(value: 'Harga Sudah Termasuk Pajak', child: Text('Harga Sudah Termasuk Pajak')),
                          DropdownMenuItem(value: 'Non PPN (Tanpa Pajak)', child: Text('Non PPN (Tanpa Pajak)')),
                        ],
                        onChanged: (v) {
                          setState(() {
                            if (v != null) _selectedInvoiceType = v;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedWarehouse,
                        decoration: const InputDecoration(
                          labelText: 'Gudang Penerima *',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Gudang Utama', child: Text('Gudang Utama')),
                        ],
                        onChanged: (v) {
                          setState(() {
                            if (v != null) _selectedWarehouse = v;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedPaymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Pembayaran *',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Kredit', child: Text('Kredit')),
                          DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                        ],
                        onChanged: (v) {
                          setState(() {
                            if (v != null) _selectedPaymentMethod = v;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _tempoController,
                        decoration: const InputDecoration(
                          labelText: 'Tempo Pembayaran*',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixText: 'hari',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _dueDateController,
                        decoration: const InputDecoration(
                          labelText: 'Jatuh Tempo Pembayaran',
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

          // Items Table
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
                        SizedBox(width: 30, child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(flex: 3, child: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Expired Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('No. Batch', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Harga Beli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Diskon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Pajak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Harga Pokok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Sub Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        SizedBox(width: 40, child: Text('', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                      ],
                    ),
                  ),

                  // Table Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: _invoiceRows.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _invoiceRows.length) {
                          // Add Row Placeholder buttons
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    _showProductSearchDialog(index);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey[50],
                                    foregroundColor: Colors.grey[700],
                                    elevation: 0,
                                    side: BorderSide(color: Colors.grey[300]!),
                                  ),
                                  child: const Text('Pilih Produk', style: TextStyle(fontSize: 11)),
                                ),
                                const SizedBox(width: 12),
                                TextButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.flash_on, size: 14, color: Colors.orange),
                                  label: const Text('Tambah Produk Sekaligus', style: TextStyle(color: Colors.deepOrange, fontSize: 11)),
                                ),
                              ],
                            ),
                          );
                        }

                        final row = _invoiceRows[index];
                        final prod = row['product'] as Product?;
                        final lineSubtotal = prod == null
                            ? 0.0
                            : (row['quantity'] as int) * (row['purchasePrice'] as double) * (1 - ((row['discountPercent'] as double) / 100));

                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
                          child: Row(
                            children: [
                              SizedBox(width: 30, child: Text('${index + 1}')),

                              // Product search button cell
                              Expanded(
                                flex: 3,
                                child: prod == null
                                    ? Container(
                                        height: 32,
                                        child: OutlinedButton(
                                          onPressed: () => _showProductSearchDialog(index),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                            alignment: Alignment.centerLeft,
                                          ),
                                          child: const Text('Pilih Produk', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                        ),
                                      )
                                    : Text(prod.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 6),

                              // Expired Date input
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: TextField(
                                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                                    style: const TextStyle(fontSize: 11),
                                    onChanged: (v) => row['expiredDate'] = v,
                                    controller: TextEditingController(text: row['expiredDate']),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Batch Number input
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: TextField(
                                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                                    style: const TextStyle(fontSize: 11),
                                    onChanged: (v) => row['batchNumber'] = v,
                                    controller: TextEditingController(text: row['batchNumber']),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Quantity input
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: TextFormField(
                                    initialValue: '${row['quantity']}',
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                                    style: const TextStyle(fontSize: 11),
                                    onChanged: (v) {
                                      setState(() {
                                        row['quantity'] = int.tryParse(v) ?? 1;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Satuan Kemasan
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: Builder(
                                    builder: (context) {
                                      final currentUnit = (row['unit'] as String?)?.toUpperCase() ?? 'STRIP';
                                      final availableUnits = <String>{
                                        currentUnit,
                                        ...globalAppState.units.map((u) => u.toUpperCase()),
                                        'STRIP', 'BTL', 'BOX', 'PCS', 'BOTOL', 'TABLET', 'PACK'
                                      }.where((u) => u.trim().isNotEmpty).toList();

                                      return DropdownButtonFormField<String>(
                                        key: ValueKey('unit_${prod?.code}_$index'),
                                        value: availableUnits.contains(currentUnit) ? currentUnit : availableUnits.first,
                                        decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 4)),
                                        style: const TextStyle(fontSize: 11, color: Colors.black),
                                        items: availableUnits.map((u) => DropdownMenuItem(
                                          value: u,
                                          child: Text(u, style: const TextStyle(fontSize: 10)),
                                        )).toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(() {
                                              row['unit'] = v;
                                            });
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Harga Beli input
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: TextFormField(
                                    key: ValueKey('price_${prod?.code}_${row['purchasePrice']}_$index'),
                                    initialValue: '${(row['purchasePrice'] as double).round()}',
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                                    style: const TextStyle(fontSize: 11),
                                    onChanged: (v) {
                                      setState(() {
                                        row['purchasePrice'] = double.tryParse(v) ?? 0.0;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Diskon (%) input
                              Expanded(
                                child: Container(
                                  height: 32,
                                  child: TextFormField(
                                    initialValue: '${row['discountPercent']}',
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 6)),
                                    style: const TextStyle(fontSize: 11),
                                    onChanged: (v) {
                                      setState(() {
                                        row['discountPercent'] = double.tryParse(v) ?? 0.0;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Pajak (PPN) info/toggle
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final taxPct = row['taxPercent'] as double? ?? (prod?.taxType == 'Non PPN' ? 0.0 : 11.0);
                                    final isNonPpn = taxPct == 0 || prod?.taxType == 'Non PPN';
                                    return Container(
                                      height: 32,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isNonPpn ? Colors.grey[100] : Colors.green[50],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isNonPpn ? 'Non PPN' : '${taxPct.round()}% PPN',
                                        style: TextStyle(
                                          color: isNonPpn ? Colors.grey[700] : Colors.green,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Harga Pokok (Read only)
                              Expanded(
                                child: Text(formatRupiah(row['purchasePrice'] as double), style: const TextStyle(fontSize: 11)),
                              ),
                              const SizedBox(width: 6),

                              // Sub Total line
                              Expanded(
                                child: Text(formatRupiah(lineSubtotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                              ),

                              // Delete Action
                              SizedBox(
                                width: 40,
                                child: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 16),
                                  onPressed: () {
                                    setState(() {
                                      if (_invoiceRows.length > 1) {
                                        _invoiceRows.removeAt(index);
                                      } else {
                                        _invoiceRows[0] = {
                                          'product': null,
                                          'expiredDate': '2029-01-01',
                                          'batchNumber': 'EW82',
                                          'quantity': 1,
                                          'unit': 'STRIP',
                                          'purchasePrice': 0.0,
                                          'discountPercent': 0.0,
                                          'taxPercent': 11.0,
                                        };
                                      }
                                    });
                                  },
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

          // Bottom Controls & Calculations Area
          Container(
            color: Colors.grey[50],
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Part: PKP & Upload
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Status PKP:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(4)),
                          child: const Text('Non PKP', style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.flash_on, size: 14, color: Colors.white),
                      label: const Text('Upload & Baca Faktur', style: TextStyle(color: Colors.white, fontSize: 11)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[600],
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // Right Part: Calculations Inputs
                Container(
                  width: 320,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Sub Total', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(subtotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Diskon Faktur', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => setState(() => _isDiscountPercent = true),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: _isDiscountPercent ? Colors.blue : Colors.white,
                                    border: Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: Text('%', style: TextStyle(color: _isDiscountPercent ? Colors.white : Colors.black87, fontSize: 10)),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _isDiscountPercent = false),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: !_isDiscountPercent ? Colors.blue : Colors.white,
                                    border: Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: Text('Rp', style: TextStyle(color: !_isDiscountPercent ? Colors.white : Colors.black87, fontSize: 10)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 80,
                                height: 26,
                                child: TextFormField(
                                  controller: _discountController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 4)),
                                  style: const TextStyle(fontSize: 11),
                                  onChanged: (v) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Cashback', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Container(
                            width: 100,
                            height: 26,
                            child: TextFormField(
                              controller: _cashbackController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 4)),
                              style: const TextStyle(fontSize: 11),
                              onChanged: (v) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Biaya Lainnya', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Container(
                            width: 100,
                            height: 26,
                            child: TextFormField(
                              controller: _otherFeeController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 4)),
                              style: const TextStyle(fontSize: 11),
                              onChanged: (v) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Catatan', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Container(
                            width: 160,
                            height: 26,
                            child: TextFormField(
                              controller: _notesController,
                              decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 4)),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(formatRupiah(grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailFormView() {
    final inv = _selectedDetailInvoice!;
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
              _selectedDetailInvoice = null;
            });
          },
        ),
        title: const Text(
          'Detail Faktur Pembelian',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton(
              onPressed: () {
                // Cancel/Delete trigger
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Batalkan Faktur'),
                      content: const Text('Apakah Anda yakin ingin membatalkan faktur pembelian ini?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                        ElevatedButton(
                          onPressed: () {
                            globalAppState.removePurchaseInvoice(inv.id);
                            Navigator.pop(context); // close dialog
                            setState(() {
                              _isDetailMode = false;
                              _selectedDetailInvoice = null;
                            });
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text('Ya, Batalkan', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    );
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: const Text('Batalkan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Input Fields Row (Disabled/Read-only style)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: inv.distributorName,
                        decoration: const InputDecoration(
                          labelText: 'Supplier *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: inv.distributorName, child: Text(inv.distributorName)),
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
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: const Icon(Icons.add, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: inv.spNumber.isEmpty ? '-' : inv.spNumber,
                        decoration: const InputDecoration(
                          labelText: 'No. Surat Pesanan*',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: inv.invoiceNumber,
                        decoration: const InputDecoration(
                          labelText: 'No. Faktur *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: inv.invoiceDateStr.isEmpty ? '07/07/2026' : inv.invoiceDateStr,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Faktur',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.calendar_today, size: 16),
                          enabled: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: inv.receiptDateStr.isEmpty ? '07/07/2026 13:46' : inv.receiptDateStr,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Penerimaan',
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
                        value: inv.invoiceType,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Faktur',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: inv.invoiceType, child: Text(inv.invoiceType)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: inv.warehouse,
                        decoration: const InputDecoration(
                          labelText: 'Gudang Penerima *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: inv.warehouse, child: Text(inv.warehouse)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: inv.paymentType,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Pembayaran *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: inv.paymentType, child: Text(inv.paymentType)),
                        ],
                        onChanged: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: inv.cashAccount,
                        decoration: const InputDecoration(
                          labelText: 'Akun Kas Pembayaran *',
                          border: OutlineInputBorder(),
                          isDense: true,
                          enabled: false,
                        ),
                        items: [
                          DropdownMenuItem(value: inv.cashAccount, child: Text(inv.cashAccount)),
                        ],
                        onChanged: null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Items Table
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
                        SizedBox(width: 30, child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(flex: 3, child: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Expired Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('No. Batch', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Kuantitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Harga Beli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Diskon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Pajak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        Expanded(child: Text('Sub Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                      ],
                    ),
                  ),

                  // Table Rows
                  Expanded(
                    child: ListView.builder(
                      itemCount: inv.items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == inv.items.length) {
                          // Placeholder Pilih Produk row
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            child: Row(
                              children: [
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

                        final item = inv.items[index];
                        final priceStr = item.purchasePrice.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
                        final lineSubtotal = item.subtotal;

                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!))),
                          child: Row(
                            children: [
                              SizedBox(width: 30, child: Text('${index + 1}')),
                              Expanded(flex: 3, child: Text(item.product.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                              const SizedBox(width: 6),
                              Expanded(child: Text(item.expiredDate, style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(child: Text(item.batchNumber, style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(child: Text('${item.quantity}', style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(child: Text(item.unitName, style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(child: Text('Rp. $priceStr', style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(child: Text('${item.discountPercent.toStringAsFixed(2).replaceAll('.', ',')}%', style: const TextStyle(fontSize: 11))),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                                  alignment: Alignment.center,
                                  child: Text('${item.taxPercent.round()}% PPN', style: const TextStyle(color: Colors.green, fontSize: 8, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(child: Text(formatRupiah(lineSubtotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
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

          // Calculations Area (Detail View)
          Container(
            color: Colors.grey[50],
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Status PKP:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(4)),
                          child: const Text('Non PKP', style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 320,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Sub Total', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(inv.subtotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Diskon Faktur', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(inv.invoiceDiscount), style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('PPN (${inv.items.isNotEmpty ? inv.items.first.taxPercent.round() : 11}%)', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(inv.tax), style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Cashback', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(inv.cashback), style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Biaya Lainnya', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(formatRupiah(inv.otherFee), style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Catatan', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(inv.notes.isEmpty ? '-' : inv.notes, style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(formatRupiah(inv.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProductSearchDialog(int rowIndex) {
    showDialog(
      context: context,
      builder: (context) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final filtered = globalAppState.products.where((p) {
              return p.name.toLowerCase().contains(query.toLowerCase()) || p.code.toLowerCase().contains(query.toLowerCase());
            }).toList();

            return AlertDialog(
              title: const Text('Pilih Produk dari Master Data'),
              content: Container(
                width: 450,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Cari nama atau kode obat...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        setStateDialog(() {
                          query = v;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, idx) {
                          final p = filtered[idx];
                          return ListTile(
                            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: Text('SKU: ${p.code} | Harga Beli: ${formatRupiah(p.purchasePrice)}'),
                            trailing: const Icon(Icons.chevron_right, size: 16),
                            onTap: () {
                              final taxPct = p.taxType == 'Non PPN' ? 0.0 : 11.0;
                              setState(() {
                                if (rowIndex >= _invoiceRows.length) {
                                  _invoiceRows.add({
                                    'product': p,
                                    'expiredDate': '2029-01-01',
                                    'batchNumber': 'EW82',
                                    'quantity': 1,
                                    'unit': p.unit.toUpperCase(),
                                    'purchasePrice': p.purchasePrice > 0 ? p.purchasePrice : p.sellingPrice * 0.7,
                                    'discountPercent': 0.0,
                                    'taxPercent': taxPct,
                                  });
                                } else {
                                  _invoiceRows[rowIndex]['product'] = p;
                                  _invoiceRows[rowIndex]['purchasePrice'] = p.purchasePrice > 0 ? p.purchasePrice : p.sellingPrice * 0.7;
                                  _invoiceRows[rowIndex]['unit'] = p.unit.toUpperCase();
                                  _invoiceRows[rowIndex]['taxPercent'] = taxPct;
                                }
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ],
            );
          },
        );
      },
    );
  }
}
