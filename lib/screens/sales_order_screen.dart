import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class SalesOrderScreen extends StatefulWidget {
  const SalesOrderScreen({super.key});

  @override
  State<SalesOrderScreen> createState() => _SalesOrderScreenState();
}

class _SalesOrderScreenState extends State<SalesOrderScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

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

  void _showCreateOrderDialog() {
    final products = globalAppState.products.where((p) => p.stock > 0).toList();
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada produk berstok untuk dipesan.')),
      );
      return;
    }

    final customerController = TextEditingController();
    final notesController = TextEditingController();
    Product selectedProduct = products.first;
    int qty = 1;
    final List<SalesOrderItem> lines = [];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SizedBox(
                width: 520,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Pesanan Penjualan Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          InkWell(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, color: Colors.white)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: customerController,
                            decoration: const InputDecoration(labelText: 'Nama pelanggan', border: OutlineInputBorder(), isDense: true),
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<Product>(
                                  value: selectedProduct,
                                  decoration: const InputDecoration(labelText: 'Produk', border: OutlineInputBorder(), isDense: true),
                                  items: products.map((p) {
                                    return DropdownMenuItem(
                                      value: p,
                                      child: Text('${p.name} (stok ${p.stock})', style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                                    );
                                  }).toList(),
                                  onChanged: (p) {
                                    if (p != null) setDialogState(() => selectedProduct = p);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 70,
                                child: TextFormField(
                                  initialValue: '1',
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'Qty', border: OutlineInputBorder(), isDense: true),
                                  style: const TextStyle(fontSize: 12),
                                  onChanged: (v) => qty = int.tryParse(v) ?? 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  final q = qty.clamp(1, selectedProduct.stock);
                                  setDialogState(() {
                                    final existing = lines.indexWhere((l) => l.product.code == selectedProduct.code);
                                    if (existing >= 0) {
                                      lines[existing].quantity += q;
                                    } else {
                                      lines.add(SalesOrderItem(
                                        product: selectedProduct,
                                        quantity: q,
                                        unitPrice: selectedProduct.sellingPrice,
                                      ));
                                    }
                                  });
                                },
                                child: const Text('Tambah'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (lines.isEmpty)
                            const Text('Belum ada item', style: TextStyle(color: Colors.grey, fontSize: 12))
                          else
                            ...lines.map((l) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(l.product.name, style: const TextStyle(fontSize: 12)),
                                  subtitle: Text('${l.quantity} x Rp ${l.unitPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11)),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                    onPressed: () => setDialogState(() => lines.remove(l)),
                                  ),
                                )),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: notesController,
                            decoration: const InputDecoration(labelText: 'Catatan', border: OutlineInputBorder(), isDense: true),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              if (lines.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tambahkan minimal 1 item.')),
                                );
                                return;
                              }
                              final now = DateTime.now();
                              globalAppState.addSalesOrder(SalesOrder(
                                id: 'SO-${now.millisecondsSinceEpoch}',
                                orderDate: now,
                                customerName: customerController.text.trim(),
                                status: 'Dikonfirmasi',
                                items: List.from(lines),
                                notes: notesController.text.trim(),
                              ));
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pesanan penjualan disimpan.')),
                              );
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final orders = globalAppState.salesOrders.where((o) {
          final q = _searchQuery.toLowerCase();
          if (q.isEmpty) return true;
          return o.id.toLowerCase().contains(q) ||
              o.customerName.toLowerCase().contains(q) ||
              o.status.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Pesanan Penjualan (Sales Orders)',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: _showCreateOrderDialog,
                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                  label: const Text('Pesanan Baru', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[600]),
                ),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12.0),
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
                            hintText: 'Cari nomor pesanan...',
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
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: orders.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_bag_outlined, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Belum ada pesanan penjualan tercatat', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                              columns: const [
                                DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('No. Pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Aksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              ],
                              rows: orders.map((o) {
                                final itemLabel = o.items.isEmpty ? '-' : '${o.items.length} item';
                                return DataRow(cells: [
                                  DataCell(Text(_formatDate(o.orderDate), style: const TextStyle(fontSize: 11))),
                                  DataCell(Text(o.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                  DataCell(Text(o.customerName.isEmpty ? '-' : o.customerName, style: const TextStyle(fontSize: 11))),
                                  DataCell(Text(itemLabel, style: const TextStyle(fontSize: 11))),
                                  DataCell(Text('Rp ${o.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                  DataCell(Text(o.status, style: const TextStyle(fontSize: 11))),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (o.status != 'Selesai' && o.status != 'Dibatalkan')
                                          TextButton(
                                            onPressed: () {
                                              final ok = globalAppState.loadSalesOrderToCart(o.id);
                                              if (ok) {
                                                globalAppState.updateSalesOrderStatus(o.id, 'Selesai');
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Item dimuat ke keranjang Kasir. Buka menu Kasir untuk checkout.')),
                                                );
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Gagal memuat ke kasir (stok kosong atau status tidak valid).')),
                                                );
                                              }
                                            },
                                            child: const Text('Ke Kasir', style: TextStyle(fontSize: 10)),
                                          ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                          onPressed: () => globalAppState.removeSalesOrder(o.id),
                                        ),
                                      ],
                                    ),
                                  ),
                                ]);
                              }).toList(),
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
