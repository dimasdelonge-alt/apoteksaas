import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class SalesHistoryScreen extends StatefulWidget {
  const SalesHistoryScreen({super.key});

  @override
  State<SalesHistoryScreen> createState() => _SalesHistoryScreenState();
}

class _SalesHistoryScreenState extends State<SalesHistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  TransactionReceipt? _selectedSale;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        if (_selectedSale != null) {
          final stillExists = globalAppState.transactionHistory.any((t) => t.id == _selectedSale!.id);
          if (stillExists) {
            final live = globalAppState.transactionHistory.firstWhere((t) => t.id == _selectedSale!.id);
            return _buildDetailView(live);
          }
          _selectedSale = null;
        }

        final sales = globalAppState.transactionHistory.where((s) {
          final query = _searchQuery.toLowerCase();
          if (query.isEmpty) return true;
          return s.id.toLowerCase().contains(query) ||
              s.productSummary.toLowerCase().contains(query) ||
              s.customerName.toLowerCase().contains(query) ||
              s.cashierName.toLowerCase().contains(query) ||
              s.paymentMethod.toLowerCase().contains(query);
        }).toList();

        final totalSales = sales.fold(0.0, (sum, s) => sum + s.total);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Daftar Penjualan',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Gunakan menu Kasir untuk membuat penjualan baru.')),
                    );
                  },
                  icon: const Icon(Icons.point_of_sale, size: 14, color: Colors.white),
                  label: const Text('Ke Kasir', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[600]),
                ),
              )
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.search, size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (val) => setState(() => _searchQuery = val),
                                decoration: const InputDecoration(
                                  hintText: 'Cari no. struk, produk, pelanggan...',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                ),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: sales.isEmpty
                      ? const Center(child: Text('Belum ada data penjualan'))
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
                                  DataColumn(label: Text('No. Struk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Total Penjualan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                  DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                ],
                                rows: List.generate(sales.length, (idx) {
                                  final sale = sales[idx];
                                  return DataRow(
                                    cells: [
                                      DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                      DataCell(Text(_formatDate(sale.timestamp), style: const TextStyle(fontSize: 11))),
                                      DataCell(Text(sale.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                      DataCell(Text(sale.customerName.isEmpty ? '-' : sale.customerName, style: const TextStyle(fontSize: 11))),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              sale.items.isEmpty ? sale.productSummary : '${sale.items.first.quantity} ${sale.items.first.product.unit} x ${sale.items.first.product.name}',
                                              style: const TextStyle(fontSize: 11),
                                            ),
                                            if (sale.extraItemCount > 0) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                decoration: BoxDecoration(color: Colors.teal[50], borderRadius: BorderRadius.circular(4)),
                                                child: Text(
                                                  '+${sale.extraItemCount} lainnya',
                                                  style: TextStyle(color: Colors.teal[800], fontSize: 8, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(sale.paymentMethod, style: const TextStyle(fontSize: 11))),
                                      DataCell(Text('Rp ${sale.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                      DataCell(
                                        OutlinedButton(
                                          onPressed: () => setState(() => _selectedSale = sale),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            minimumSize: Size.zero,
                                          ),
                                          child: const Text('Detail', style: TextStyle(fontSize: 10)),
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
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  border: Border(top: BorderSide(color: Colors.grey[200]!)),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Text('Total Penjualan : ', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    Text('Rp ${totalSales.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal)),
                    const SizedBox(width: 24),
                    const Text('Jumlah Transaksi : ', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    Text('${sales.length} transaksi', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailView(TransactionReceipt sale) {
    final double hppValue = sale.items.fold(0.0, (s, i) => s + (i.product.purchasePrice * i.quantity));

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.blue[800],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => setState(() => _selectedSale = null),
        ),
        title: const Text(
          'Detail Penjualan',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _infoCard('No. Struk', sale.id),
                _infoCard('Tanggal', _formatDate(sale.timestamp)),
                _infoCard('Kasir', sale.cashierName),
                _infoCard('Pembayaran', sale.paymentMethod, isBadge: true),
                _infoCard('Pelanggan', sale.customerName.isEmpty ? 'Umum' : sale.customerName),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0.5,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Item Penjualan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 12),
                    if (sale.items.isEmpty)
                      const Text('Tidak ada detail item.', style: TextStyle(color: Colors.grey, fontSize: 12))
                    else
                      DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                        columns: const [
                          DataColumn(label: Text('Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('Harga', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          DataColumn(label: Text('Subtotal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                        rows: sale.items.map((item) {
                          return DataRow(cells: [
                            DataCell(Text(item.product.name, style: const TextStyle(fontSize: 11))),
                            DataCell(Text('${item.quantity} ${item.product.unit}', style: const TextStyle(fontSize: 11))),
                            DataCell(Text('Rp ${item.product.sellingPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11))),
                            DataCell(Text('Rp ${item.subtotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          ]);
                        }).toList(),
                      ),
                    const Divider(height: 24),
                    _totalRow('Subtotal', sale.subtotal),
                    _totalRow('Diskon', sale.discount),
                    _totalRow('PPN', sale.tax),
                    _totalRow('Total', sale.total, bold: true),
                    _totalRow('HPP', hppValue),
                    _totalRow('Profit', sale.profit, bold: true, color: Colors.green[700]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String label, String value, {bool isBadge = false}) {
    return Container(
      width: 160,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 4),
          isBadge
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.amber[600], borderRadius: BorderRadius.circular(4)),
                  child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                )
              : Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _totalRow(String label, double value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(
            'Rp ${value.toStringAsFixed(0)}',
            style: TextStyle(fontSize: 12, fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: color),
          ),
        ],
      ),
    );
  }
}
