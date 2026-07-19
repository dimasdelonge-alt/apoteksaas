import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class ExpiryScreen extends StatefulWidget {
  const ExpiryScreen({super.key});

  @override
  State<ExpiryScreen> createState() => _ExpiryScreenState();
}

class _ExpiryScreenState extends State<ExpiryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final now = DateTime.now();

        // Expired products (expiry date has passed)
        final expiredProducts = globalAppState.products.where((p) {
          if (p.expiryDate.isEmpty) return false;
          final exp = DateTime.tryParse(p.expiryDate);
          if (exp == null) return false;
          if (!exp.isBefore(now)) return false;
          final query = _searchQuery.toLowerCase();
          return p.name.toLowerCase().contains(query) || p.code.toLowerCase().contains(query);
        }).toList();

        // Near Expiry products (within 90 days)
        final nearExpiryProducts = globalAppState.products.where((p) {
          if (p.expiryDate.isEmpty) return false;
          final exp = DateTime.tryParse(p.expiryDate);
          if (exp == null) return false;
          if (exp.isBefore(now)) return false;
          final diff = exp.difference(now).inDays;
          if (diff > 90) return false;
          final query = _searchQuery.toLowerCase();
          return p.name.toLowerCase().contains(query) || p.code.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Stok Kadaluarsa & ED',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Sudah Kadaluarsa (Expired)'),
                Tab(text: 'Mendekati Kadaluarsa (< 90 Hari)'),
              ],
            ),
          ),
          body: Column(
            children: [
              // Search bar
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
                      hintText: 'Cari obat berdasarkan nama...',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, size: 16),
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 1),

              // Tab contents
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildProductList(expiredProducts, isExpired: true),
                    _buildProductList(nearExpiryProducts, isExpired: false),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductList(List<Product> list, {required bool isExpired}) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          isExpired
              ? 'Bersih! Tidak ada obat yang kedaluwarsa di rak.'
              : 'Aman! Tidak ada obat yang mendekati kedaluwarsa.',
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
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
                DataColumn(label: Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('SKU (Kode)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Rak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Tanggal ED (Kadaluarsa)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
              ],
              rows: List.generate(list.length, (idx) {
                final p = list[idx];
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
                    DataCell(Text(p.storageShelf, style: const TextStyle(fontSize: 11))),
                    DataCell(Text('${p.stock} ${p.unit}', style: const TextStyle(fontSize: 11))),
                    DataCell(Text(p.expiryDate, style: const TextStyle(fontSize: 11))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isExpired ? Colors.red[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isExpired ? 'EXPIRED' : 'DEKAT ED',
                          style: TextStyle(
                            color: isExpired ? Colors.red[700] : Colors.orange[800],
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
    );
  }
}
