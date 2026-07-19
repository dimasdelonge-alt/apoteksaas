import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class SalesReturnScreen extends StatefulWidget {
  const SalesReturnScreen({super.key});

  @override
  State<SalesReturnScreen> createState() => _SalesReturnScreenState();
}

class _SalesReturnScreenState extends State<SalesReturnScreen> {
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

  void _showCreateReturnDialog() {
    final receipts = globalAppState.transactionHistory.where((t) => t.items.isNotEmpty && !t.isCancelled).toList();
    if (receipts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada penjualan dengan item yang bisa diretur. Lakukan transaksi di Kasir dulu.')),
      );
      return;
    }

    TransactionReceipt? selectedReceipt = receipts.first;
    final Map<String, int> returnQtys = {};
    final reasonController = TextEditingController();
    String refundMethod = 'Tunai';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void initQtys(TransactionReceipt r) {
              returnQtys.clear();
              for (final item in r.items) {
                returnQtys[item.product.code] = 0;
              }
            }

            if (returnQtys.isEmpty && selectedReceipt != null) {
              initQtys(selectedReceipt!);
            }

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SizedBox(
                width: 560,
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
                          const Text('Buat Retur Penjualan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          InkWell(onTap: () => Navigator.pop(ctx), child: const Icon(Icons.close, color: Colors.white)),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Pilih Struk Penjualan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: selectedReceipt?.id,
                              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                              items: receipts.map((r) {
                                return DropdownMenuItem(
                                  value: r.id,
                                  child: Text('${r.id} — Rp ${r.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                                );
                              }).toList(),
                              onChanged: (id) {
                                setDialogState(() {
                                  selectedReceipt = receipts.firstWhere((r) => r.id == id);
                                  initQtys(selectedReceipt!);
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            if (selectedReceipt != null) ...[
                              const Text('Item yang diretur', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ...selectedReceipt!.items.map((item) {
                                final maxQty = item.quantity;
                                final qty = returnQtys[item.product.code] ?? 0;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text('${item.product.name}\nMax: $maxQty ${item.product.unit}', style: const TextStyle(fontSize: 11)),
                                      ),
                                      SizedBox(
                                        width: 80,
                                        child: TextFormField(
                                          initialValue: qty.toString(),
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, labelText: 'Qty'),
                                          style: const TextStyle(fontSize: 12),
                                          onChanged: (v) {
                                            final n = int.tryParse(v) ?? 0;
                                            setDialogState(() {
                                              returnQtys[item.product.code] = n.clamp(0, maxQty);
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: reasonController,
                              decoration: const InputDecoration(labelText: 'Alasan retur', border: OutlineInputBorder(), isDense: true),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: refundMethod,
                              decoration: const InputDecoration(labelText: 'Metode refund', border: OutlineInputBorder(), isDense: true),
                              items: const [
                                DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                                DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                                DropdownMenuItem(value: 'Transfer Bank', child: Text('Transfer Bank')),
                              ],
                              onChanged: (v) => setDialogState(() => refundMethod = v ?? 'Tunai'),
                            ),
                          ],
                        ),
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
                              if (selectedReceipt == null) return;
                              final items = <SalesReturnItem>[];
                              for (final item in selectedReceipt!.items) {
                                final q = returnQtys[item.product.code] ?? 0;
                                if (q > 0) {
                                  items.add(SalesReturnItem(
                                    product: item.product,
                                    quantity: q,
                                    unitPrice: item.product.sellingPrice,
                                  ));
                                }
                              }
                              if (items.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Isi qty retur minimal 1 item.')),
                                );
                                return;
                              }
                              final ok = globalAppState.addSalesReturn(
                                originalReceiptId: selectedReceipt!.id,
                                items: items,
                                reason: reasonController.text.trim(),
                                refundMethod: refundMethod,
                              );
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ok ? 'Retur penjualan berhasil.' : 'Gagal membuat retur (qty melebihi penjualan).'),
                                  backgroundColor: ok ? Colors.green : Colors.red,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                            child: const Text('Simpan Retur', style: TextStyle(color: Colors.white)),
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
        final returns = globalAppState.salesReturns.where((r) {
          final q = _searchQuery.toLowerCase();
          if (q.isEmpty) return true;
          return r.id.toLowerCase().contains(q) ||
              r.originalReceiptId.toLowerCase().contains(q) ||
              r.customerName.toLowerCase().contains(q);
        }).toList();

        final total = returns.fold(0.0, (s, r) => s + r.totalAmount);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Retur Penjualan',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: _showCreateReturnDialog,
                  icon: const Icon(Icons.add, size: 14, color: Colors.white),
                  label: const Text('Buat Retur', style: TextStyle(color: Colors.white)),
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
                            hintText: 'Cari data retur...',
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
                  child: returns.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_return_outlined, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Belum ada retur penjualan', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                                DataColumn(label: Text('No. Retur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Struk Asal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Refund', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              ],
                              rows: returns.map((r) {
                                final itemLabel = r.items.isEmpty
                                    ? '-'
                                    : '${r.items.first.quantity} x ${r.items.first.product.name}';
                                return DataRow(cells: [
                                  DataCell(Text(_formatDate(r.returnDate), style: const TextStyle(fontSize: 11))),
                                  DataCell(Text(r.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                  DataCell(Text(r.originalReceiptId, style: const TextStyle(fontSize: 11))),
                                  DataCell(Text(itemLabel, style: const TextStyle(fontSize: 11))),
                                  DataCell(Text('Rp ${r.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red))),
                                  DataCell(Text(r.refundMethod, style: const TextStyle(fontSize: 11))),
                                ]);
                              }).toList(),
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
                    const Text('Total Retur Penjualan : ', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    Text('Rp ${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                    const SizedBox(width: 24),
                    const Text('Jumlah Transaksi Retur : ', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    Text('${returns.length}x', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
