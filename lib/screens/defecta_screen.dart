import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class DefectaScreen extends StatefulWidget {
  const DefectaScreen({super.key});

  @override
  State<DefectaScreen> createState() => _DefectaScreenState();
}

class _DefectaScreenState extends State<DefectaScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final lowStockProducts = globalAppState.products.where((p) {
          final isLow = p.stock <= p.minStock;
          if (!isLow) return false;
          final query = _searchQuery.toLowerCase();
          return p.name.toLowerCase().contains(query) || p.code.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Defecta (Stok Kritis)',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info alert box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    border: Border.all(color: Colors.red[200]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.red[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Berikut adalah daftar produk/obat yang persediaannya telah mencapai atau berada di bawah batas minimum stok. Harap segera lakukan pemesanan (Rencana Pembelian) ke supplier distributor.',
                          style: TextStyle(color: Colors.red[900], fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar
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
                      hintText: 'Cari produk kritis...',
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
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
                      child: lowStockProducts.isEmpty
                          ? const Center(
                              child: Text(
                                'Luar biasa! Tidak ada produk dengan stok kritis.',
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
                                    columnSpacing: 24,
                                    headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                                    columns: const [
                                      DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('SKU (Kode)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('Sisa Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('Stok Minimum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('Rak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                      DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                    ],
                                    rows: List.generate(lowStockProducts.length, (idx) {
                                      final p = lowStockProducts[idx];
                                      final isOutOfStock = p.stock <= 0;
                                      return DataRow(
                                        cells: [
                                          DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                          DataCell(
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(p.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                                Text(p.category, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                                              ],
                                            ),
                                          ),
                                          DataCell(Text(p.code, style: const TextStyle(fontSize: 11))),
                                          DataCell(
                                            Text(
                                              '${p.stock} ${p.unit}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: isOutOfStock ? Colors.red : Colors.orange[800],
                                              ),
                                            ),
                                          ),
                                          DataCell(Text('${p.minStock} ${p.unit}', style: const TextStyle(fontSize: 11))),
                                          DataCell(Text(p.storageShelf, style: const TextStyle(fontSize: 11))),
                                          DataCell(
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: isOutOfStock ? Colors.red[50] : Colors.orange[50],
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                isOutOfStock ? 'HABIS' : 'KRITIS',
                                                style: TextStyle(
                                                  color: isOutOfStock ? Colors.red[700] : Colors.orange[800],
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
