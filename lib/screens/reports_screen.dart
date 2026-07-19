import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class ReportsScreen extends StatefulWidget {
  final int initialTab;
  const ReportsScreen({super.key, this.initialTab = 0});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Product? _selectedStockCardProduct;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialTab);
    if (globalAppState.products.isNotEmpty) {
      _selectedStockCardProduct = globalAppState.products.first;
    }
  }

  @override
  void didUpdateWidget(covariant ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tabController.index = widget.initialTab;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _exportSimulated(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Simulasi Ekspor Laporan berhasil! File ekspor ($format) telah siap diunduh.'),
        backgroundColor: Colors.teal[600],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
    return "${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}";
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Laporan Operasional & Analitik Apotek',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _exportSimulated('PDF'),
                      icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.red),
                      label: const Text('Ekspor PDF', style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _exportSimulated('Excel'),
                      icon: const Icon(Icons.table_chart, size: 16, color: Colors.white),
                      label: const Text('Ekspor Excel', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600]),
                    ),
                  ],
                ),
              )
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Laporan Penjualan'),
                Tab(text: 'Laporan Pembelian'),
                Tab(text: 'Kartu Stok'),
                Tab(text: 'Laporan Pajak (PPN)'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildSalesReportTab(),
              _buildPurchaseReportTab(),
              _buildStockCardTab(),
              _buildTaxReportTab(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSalesReportTab() {
    final list = globalAppState.transactionHistory;
    final totalSales = list.fold<double>(0, (sum, r) => sum + r.total);
    final totalDiscount = list.fold<double>(0, (sum, r) => sum + r.discount);
    final totalTax = list.fold<double>(0, (sum, r) => sum + r.tax);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary Row
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              _buildReportSummaryBox('Total Transaksi', '${list.length} Penjualan', Colors.blue),
              const SizedBox(width: 12),
              _buildReportSummaryBox('Total Pendapatan (Omset)', 'Rp ${totalSales.toStringAsFixed(0)}', Colors.green),
              const SizedBox(width: 12),
              _buildReportSummaryBox('Total Diskon Diberikan', 'Rp ${totalDiscount.toStringAsFixed(0)}', Colors.orange),
              const SizedBox(width: 12),
              _buildReportSummaryBox('Total PPN Terkumpul', 'Rp ${totalTax.toStringAsFixed(0)}', Colors.purple),
            ],
          ),
        ),
        const SizedBox(height: 1),

        // Table List
        Expanded(
          child: Container(
            color: Colors.white,
            child: list.isEmpty
                ? const Center(child: Text('Belum ada transaksi penjualan tercatat.'))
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
                            DataColumn(label: Text('Nomor Struk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Nama Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Metode Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Diskon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('PPN (11%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Total Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Kasir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                          rows: List.generate(list.length, (idx) {
                            final r = list[idx];
                            return DataRow(
                              cells: [
                                DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                DataCell(Text(r.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                DataCell(Text(_formatDate(r.timestamp), style: const TextStyle(fontSize: 11))),
                                DataCell(const Text('Pelanggan Umum', style: TextStyle(fontSize: 11))),
                                DataCell(Text(r.paymentMethod, style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${r.discount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${r.tax.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${r.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal))),
                                DataCell(Text(r.cashierName, style: const TextStyle(fontSize: 11))),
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
    );
  }

  Widget _buildPurchaseReportTab() {
    final list = globalAppState.purchaseInvoices;
    final totalPurchases = list.fold<double>(0, (sum, inv) => sum + inv.total);
    final totalTax = list.fold<double>(0, (sum, inv) => sum + inv.tax);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              _buildReportSummaryBox('Total Faktur Masuk', '${list.length} Transaksi', Colors.blue),
              const SizedBox(width: 12),
              _buildReportSummaryBox('Total Nilai Belanja', 'Rp ${totalPurchases.toStringAsFixed(0)}', Colors.orange),
              const SizedBox(width: 12),
              _buildReportSummaryBox('Total PPN Masukan Dibayar', 'Rp ${totalTax.toStringAsFixed(0)}', Colors.teal),
            ],
          ),
        ),
        const SizedBox(height: 1),

        // Table
        Expanded(
          child: Container(
            color: Colors.white,
            child: list.isEmpty
                ? const Center(child: Text('Belum ada transaksi faktur pembelian tercatat.'))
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
                            DataColumn(label: Text('Nomor Faktur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Tanggal Masuk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Supplier PBF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Metode Bayar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Subtotal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('PPN (11%)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Total Belanja', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                          rows: List.generate(list.length, (idx) {
                            final inv = list[idx];
                            return DataRow(
                              cells: [
                                DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                DataCell(Text(inv.invoiceNumber, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                DataCell(Text(_formatDate(inv.date), style: const TextStyle(fontSize: 11))),
                                DataCell(Text(inv.distributorName, style: const TextStyle(fontSize: 11))),
                                DataCell(Text(inv.paymentType, style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${inv.subtotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${inv.tax.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                                DataCell(Text('Rp ${inv.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.deepOrange))),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: inv.paymentType.toLowerCase() == 'tunai' ? Colors.green[50] : Colors.orange[50],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      inv.paymentType.toLowerCase() == 'tunai' ? 'LUNAS' : 'KREDIT',
                                      style: TextStyle(
                                        color: inv.paymentType.toLowerCase() == 'tunai' ? Colors.green[800] : Colors.orange[800],
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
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
    );
  }

  Widget _buildStockCardTab() {
    if (_selectedStockCardProduct == null) {
      return const Center(child: Text('Tidak ada produk terdaftar.'));
    }

    // Dynamic stock audit trail compilation
    final product = _selectedStockCardProduct!;
    final List<_StockLogItem> logs = [];

    // Compile Sales
    for (var r in globalAppState.transactionHistory) {
      for (var item in r.items) {
        if (item.product.code.toLowerCase() == product.code.toLowerCase()) {
          logs.add(_StockLogItem(
            date: _formatDate(r.timestamp),
            activity: 'Kasir POS (Penjualan #${r.id})',
            type: 'Keluar',
            qty: item.quantity,
          ));
        }
      }
    }

    // Compile Purchase Returns
    for (var ret in globalAppState.purchaseReturns) {
      for (var item in ret.items) {
        if (item.product.code.toLowerCase() == product.code.toLowerCase()) {
          logs.add(_StockLogItem(
            date: _formatDate(ret.returnDate),
            activity: 'Retur Pembelian (#${ret.id})',
            type: 'Keluar',
            qty: item.quantity,
          ));
        }
      }
    }

    // Compile Opnames
    for (var o in globalAppState.stockOpnames) {
      if (o.productCode.toLowerCase() == product.code.toLowerCase()) {
        final isLoss = o.difference < 0;
        logs.add(_StockLogItem(
          date: o.dateCreated,
          activity: 'Audit Stok Opname (Selisih: ${o.difference})',
          type: isLoss ? 'Keluar' : 'Masuk',
          qty: o.difference.abs(),
          note: o.note,
        ));
      }
    }

    // Compile Adjustments
    for (var a in globalAppState.stockAdjustments) {
      if (a.productCode.toLowerCase() == product.code.toLowerCase()) {
        final isLoss = a.qty < 0;
        logs.add(_StockLogItem(
          date: a.dateCreated,
          activity: 'Penyesuaian Manual (Alasan: ${a.type})',
          type: isLoss ? 'Keluar' : 'Masuk',
          qty: a.qty.abs(),
          note: a.note,
        ));
      }
    }

    // Compile Transfers
    for (var t in globalAppState.stockTransfers) {
      if (t.productCode.toLowerCase() == product.code.toLowerCase()) {
        logs.add(_StockLogItem(
          date: t.dateCreated,
          activity: 'Mutasi Gudang (${t.fromWarehouse} -> ${t.toWarehouse})',
          type: 'Transfer',
          qty: t.qty,
          note: t.note,
        ));
      }
    }

    // Sort logs descending
    logs.sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Dropdown selector
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Text(
                'Pilih Produk / Obat: ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Product>(
                      value: _selectedStockCardProduct,
                      isExpanded: true,
                      items: globalAppState.products.map((p) {
                        return DropdownMenuItem(value: p, child: Text('${p.name} (SKU: ${p.code})', style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (p) {
                        if (p != null) {
                          setState(() {
                            _selectedStockCardProduct = p;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                child: Text(
                  'Stok Sistem Saat Ini: ${product.stock} ${product.unit}',
                  style: TextStyle(color: Colors.blue[800], fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 1),

        // Table of stock log
        Expanded(
          child: Container(
            color: Colors.white,
            child: logs.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada histori pergerakan stok untuk produk ini.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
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
                            DataColumn(label: Text('Aktivitas Mutasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Masuk (+)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Keluar (-)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            DataColumn(label: Text('Keterangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                          rows: List.generate(logs.length, (idx) {
                            final log = logs[idx];
                            final isMasuk = log.type == 'Masuk';
                            final isTransfer = log.type == 'Transfer';
                            return DataRow(
                              cells: [
                                DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                DataCell(Text(log.date, style: const TextStyle(fontSize: 11))),
                                DataCell(Text(log.activity, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                                DataCell(
                                  Text(
                                    isMasuk ? '+${log.qty}' : (isTransfer ? '${log.qty}' : '-'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isMasuk ? Colors.green[700] : (isTransfer ? Colors.blue[700] : Colors.black54),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    log.type == 'Keluar' ? '-${log.qty}' : '-',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: log.type == 'Keluar' ? Colors.red[700] : Colors.black54,
                                    ),
                                  ),
                                ),
                                DataCell(Text(log.note.isEmpty ? '-' : log.note, style: const TextStyle(fontSize: 11))),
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
    );
  }

  Widget _buildTaxReportTab() {
    final sales = globalAppState.transactionHistory;
    final purchases = globalAppState.purchaseInvoices;

    // Calculate PPN Keluaran (from sales)
    final double ppnKeluaran = sales.fold<double>(0, (sum, r) => sum + r.tax);

    // Calculate PPN Masukan (from purchase invoices)
    final double ppnMasukan = purchases.fold<double>(0, (sum, inv) => sum + inv.tax);

    final double ppnNet = ppnKeluaran - ppnMasukan;
    final bool isKurangBayar = ppnNet >= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            elevation: 2,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: Text(
                      'REKAPITULASI PAJAK PERTAMBAHAN NILAI (PPN)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Faktur Pajak PPN 11% Real-time',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(thickness: 1.5),
                  const SizedBox(height: 16),

                  // Outward VAT
                  const Text('PPN KELUARAN (PENJUALAN)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                  const SizedBox(height: 4),
                  const Text('Pajak PPN yang ditarik dari customer atas transaksi penjualan di kasir apotek.', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  const SizedBox(height: 12),
                  _buildReportLineItem('Total Penjualan PPN', sales.fold<double>(0, (sum, r) => sum + r.total)),
                  _buildReportLineItem('Total Pajak Terkumpul (PPN Keluaran)', ppnKeluaran, isHighlight: true, highlightColor: Colors.green),
                  const SizedBox(height: 24),

                  // Inward VAT
                  const Text('PPN MASUKAN (PEMBELIAN)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange)),
                  const SizedBox(height: 4),
                  const Text('Pajak PPN yang dibayar ke supplier distributor PBF atas pembelian faktur barang.', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  const SizedBox(height: 12),
                  _buildReportLineItem('Total Belanja PPN', purchases.fold<double>(0, (sum, inv) => sum + inv.total)),
                  _buildReportLineItem('Total Pajak Dibayar (PPN Masukan)', ppnMasukan, isHighlight: true, highlightColor: Colors.orange),
                  const SizedBox(height: 24),

                  // Calculation Net PPN
                  const Divider(thickness: 2),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'STATUS PPN NET',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isKurangBayar ? 'PPN Kurang Bayar (Wajib Setor Negara)' : 'PPN Lebih Bayar (Kompensasi Bulan Depan)',
                            style: TextStyle(fontSize: 10, color: isKurangBayar ? Colors.red : Colors.blue),
                          ),
                        ],
                      ),
                      Text(
                        'Rp ${ppnNet.abs().toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isKurangBayar ? Colors.red[700] : Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isKurangBayar ? Colors.red[50] : Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isKurangBayar
                          ? 'Perhatian: Nilai PPN kurang bayar wajib disetor ke kas negara melalui e-billing pajak sebelum akhir masa pajak bulan depan.'
                          : 'Informasi: Nilai lebih bayar PPN dapat dikompensasikan ke masa pajak berikutnya atau diajukan restitusi pengembalian.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isKurangBayar ? Colors.red[900] : Colors.blue[900],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportSummaryBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildReportLineItem(String label, double value, {bool isHighlight = false, Color? highlightColor}) {
    final style = TextStyle(
      fontSize: 11,
      fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
      color: isHighlight ? (highlightColor ?? Colors.black87) : Colors.black54,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('Rp ${value.toStringAsFixed(0)}', style: style),
        ],
      ),
    );
  }
}

class _StockLogItem {
  final String date;
  final String activity;
  final String type; // Masuk, Keluar, Transfer
  final int qty;
  final String note;

  _StockLogItem({
    required this.date,
    required this.activity,
    required this.type,
    required this.qty,
    this.note = '',
  });
}
