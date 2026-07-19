import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  final _searchController = TextEditingController();
  final _discountController = TextEditingController();
  final _cashReceivedController = TextEditingController();
  
  String _searchQuery = '';
  double _cashReceived = 0.0;

  @override
  void dispose() {
    _searchController.dispose();
    _discountController.dispose();
    _cashReceivedController.dispose();
    super.dispose();
  }

  void _handleCheckout() {
    if (globalAppState.cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang belanja kosong!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (globalAppState.selectedPaymentMethod == 'Tunai' && _cashReceived < globalAppState.cartTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Uang tunai yang diterima kurang dari total belanja!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Capture values for receipt dialog
    final itemsPurchased = List<CartItem>.from(globalAppState.cart);
    final totalCost = globalAppState.cartTotal;
    final changeMoney = _cashReceived - totalCost;
    final payMethod = globalAppState.selectedPaymentMethod;

    final success = globalAppState.checkout();
    if (success) {
      // Clear controllers
      _discountController.clear();
      _cashReceivedController.clear();
      setState(() {
        _cashReceived = 0.0;
      });

      // Show Transaction Receipt Dialog
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Transaksi Berhasil', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: Container(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Struk Digital Pembelian:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  
                  // List items
                  ...itemsPurchased.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.product.name} x${item.quantity}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('Rp ${(item.subtotal).toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  )),
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  // Total & Pay details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Belanja:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('Rp ${totalCost.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Metode Bayar:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(payMethod, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (payMethod == 'Tunai') ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tunai Diterima:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        Text('Rp ${_cashReceived.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kembalian:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                        Text('Rp ${changeMoney.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 12)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ],
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi Gagal! Stok obat di database tidak mencukupi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        final filteredProducts = globalAppState.products.where((p) {
          final query = _searchQuery.toLowerCase();
          return p.name.toLowerCase().contains(query) || p.code.toLowerCase().contains(query);
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              final leftWidth = isWide ? constraints.maxWidth - 380 : constraints.maxWidth;

              // Product list panel widget
              Widget buildProductSelectionPanel() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Search card
                    Card(
                      elevation: 1,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                          decoration: const InputDecoration(
                            hintText: 'Cari obat berdasarkan nama atau barcode SKU...',
                            hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Grid layout of products
                    Expanded(
                      child: filteredProducts.isEmpty
                          ? const Center(child: Text('Obat tidak ditemukan.', style: TextStyle(color: AppColors.textSecondary)))
                          : GridView.builder(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: leftWidth > 700 ? 3 : (leftWidth > 450 ? 2 : 1),
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 1.45,
                              ),
                              itemCount: filteredProducts.length,
                              itemBuilder: (context, index) {
                                final product = filteredProducts[index];
                                final isOutOfStock = product.stock <= 0;
                                
                                return Card(
                                  elevation: 1,
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(color: Colors.grey[200]!, width: 0.5),
                                  ),
                                  child: InkWell(
                                    onTap: isOutOfStock ? null : () => globalAppState.addToCart(product),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Badge Category
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.primary.withOpacity(0.08),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              product.category,
                                              style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            product.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Rp ${product.sellingPrice.toStringAsFixed(0)}',
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                                              ),
                                              Text(
                                                isOutOfStock ? 'Habis' : 'Stok: ${product.stock} ${product.unit}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: isOutOfStock ? Colors.red : AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              }

              // Cart transaction panel widget
              Widget buildCartPanel() {
                return Card(
                  elevation: 4,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.shopping_cart_outlined, color: AppColors.primary, size: 20),
                            SizedBox(width: 8),
                            Text('Keranjang Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),

                        // Cart items list
                        Expanded(
                          child: globalAppState.cart.isEmpty
                              ? const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_shopping_cart, size: 40, color: Colors.grey),
                                      SizedBox(height: 8),
                                      Text('Klik obat di sebelah kiri', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: globalAppState.cart.length,
                                  separatorBuilder: (context, index) => Divider(color: Colors.grey[100]!, height: 1),
                                  itemBuilder: (context, index) {
                                    final item = globalAppState.cart[index];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary)),
                                                Text('Rp ${item.product.sellingPrice.toStringAsFixed(0)} / ${item.product.unit}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                              ],
                                            ),
                                          ),
                                          
                                          // Counter controls
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.remove_circle_outline, size: 18, color: AppColors.primary),
                                                onPressed: () => globalAppState.updateCartQuantity(item.product, item.quantity - 1),
                                              ),
                                              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                              IconButton(
                                                icon: const Icon(Icons.add_circle_outline, size: 18, color: AppColors.primary),
                                                onPressed: () => globalAppState.updateCartQuantity(item.product, item.quantity + 1),
                                              ),
                                            ],
                                          ),
                                          
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                                            onPressed: () => globalAppState.removeFromCart(item.product),
                                          )
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const Divider(height: 1),
                        const SizedBox(height: 10),

                        // Subtotal, discount & tax section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal:', style: TextStyle(fontSize: 12)),
                            Text('Rp ${globalAppState.cartSubtotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Diskon (Rp):', style: TextStyle(fontSize: 12)),
                            SizedBox(
                              width: 100,
                              height: 28,
                              child: TextField(
                                controller: _discountController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 12),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  hintText: '0',
                                ),
                                onChanged: (val) {
                                  final disc = double.tryParse(val) ?? 0.0;
                                  globalAppState.discount = disc;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('PPN (11%):', style: TextStyle(fontSize: 12)),
                            Text('Rp ${globalAppState.cartTax.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Grand Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('Rp ${globalAppState.cartTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Payment selector
                        const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: globalAppState.selectedPaymentMethod,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                          items: ['Tunai', 'QRIS', 'Transfer Bank'].map((method) => DropdownMenuItem(value: method, child: Text(method, style: const TextStyle(fontSize: 12)))).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              globalAppState.selectedPaymentMethod = val;
                            }
                          },
                        ),
                        const SizedBox(height: 10),

                        // Cash input section if Tunai selected
                        if (globalAppState.selectedPaymentMethod == 'Tunai') ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Uang Diterima:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              SizedBox(
                                width: 140,
                                height: 32,
                                child: TextField(
                                  controller: _cashReceivedController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    hintText: 'Nominal tunai',
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      _cashReceived = double.tryParse(val) ?? 0.0;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Kembalian:', style: TextStyle(fontSize: 12)),
                              Text(
                                _cashReceived >= globalAppState.cartTotal
                                    ? 'Rp ${(_cashReceived - globalAppState.cartTotal).toStringAsFixed(0)}'
                                    : 'Rp 0',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Pay Button
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _handleCheckout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Bayar / Simpan Transaksi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Responsive wide vs narrow structure
              if (isWide) {
                return Row(
                  children: [
                    Expanded(child: buildProductSelectionPanel()),
                    const SizedBox(width: 16),
                    SizedBox(width: 360, child: buildCartPanel()),
                  ],
                );
              } else {
                // Mobile / tablet: produk di atas, keranjang di bawah (scrollable area)
                final cartHeight = (constraints.maxHeight * 0.48).clamp(280.0, 420.0);
                return Column(
                  children: [
                    Expanded(flex: 1, child: buildProductSelectionPanel()),
                    const SizedBox(height: 8),
                    SizedBox(height: cartHeight, child: buildCartPanel()),
                  ],
                );
              }
            },
          ),
        );
      },
    );
  }
}
