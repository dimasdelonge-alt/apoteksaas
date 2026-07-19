import 'package:flutter/material.dart';
import '../theme.dart';
import 'product_list_screen.dart';
import 'cashier_screen.dart';
import 'dashboard_screen.dart';
import 'purchase_invoice_screen.dart';
import 'category_screen.dart';
import 'unit_screen.dart';
import 'shelf_screen.dart';
import 'warehouse_screen.dart';
import 'customer_category_screen.dart';
import 'service_type_screen.dart';
import 'queue_type_screen.dart';
import 'lab_product_screen.dart';
import 'examination_item_screen.dart';
import 'tax_screen.dart';
import 'purchase_plan_screen.dart';
import 'purchase_order_screen.dart';
import 'purchase_return_screen.dart';
import 'customer_screen.dart';
import 'salesman_screen.dart';
import 'doctor_screen.dart';
import 'supplier_screen.dart';
import 'defecta_screen.dart';
import 'expiry_screen.dart';
import 'stock_opname_screen.dart';
import 'stock_adjustment_screen.dart';
import 'stock_transfer_screen.dart';
import 'finance_screen.dart';
import 'reports_screen.dart';
import 'sales_history_screen.dart';
import 'sales_return_screen.dart';
import 'rejected_sales_screen.dart';
import 'sales_order_screen.dart';
import 'qris_payment_screen.dart';

import '../state/app_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSidebarCollapsed = false;
  bool _isDashboardExpanded = true;
  bool _isPembelianExpanded = false;
  bool _isMasterDataExpanded = false;
  bool _isPersediaanExpanded = false;
  bool _isKeuanganExpanded = false;
  bool _isLaporanExpanded = false;
  bool _isPenjualanExpanded = false;
  bool _isKontakExpanded = false;
  String _selectedMenu = 'Dashboard Umum';
  final _searchController = TextEditingController();

  // Sidebar Menu Items
  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Home', 'icon': Icons.home, 'hasSubmenu': false},
    {'title': 'Dashboard', 'icon': Icons.dashboard, 'hasSubmenu': true},
    {'title': 'Penjualan', 'icon': Icons.shopping_cart, 'hasSubmenu': true},
    {'title': 'Pelayanan Klinik', 'icon': Icons.local_hospital, 'hasSubmenu': true},
    {'title': 'Pelayanan Apotek', 'icon': Icons.medical_services, 'hasSubmenu': true},
    {'title': 'Persediaan', 'icon': Icons.inventory, 'hasSubmenu': true},
    {'title': 'Pembelian', 'icon': Icons.shopping_bag, 'hasSubmenu': true},
    {'title': 'Kondinyasi', 'icon': Icons.handshake, 'hasSubmenu': true},
    {'title': 'Program Promo', 'icon': Icons.discount, 'hasSubmenu': true},
    {'title': 'Keuangan', 'icon': Icons.account_balance_wallet, 'hasSubmenu': true},
    {'title': 'Kontak', 'icon': Icons.contacts, 'hasSubmenu': true},
    {'title': 'Laporan', 'icon': Icons.analytics, 'hasSubmenu': true},
    {'title': 'Analisis', 'icon': Icons.bar_chart, 'hasSubmenu': true},
    {'title': 'Manajemen Pengguna', 'icon': Icons.people, 'hasSubmenu': true},
    {'title': 'Pengaturan', 'icon': Icons.settings, 'hasSubmenu': true},
    {'title': 'Jualan Online', 'icon': Icons.language, 'hasSubmenu': true},
    {'title': 'Whatsapp Tools', 'icon': Icons.message, 'hasSubmenu': true, 'isBeta': true},
    {'title': 'Multi Outlet', 'icon': Icons.store, 'hasSubmenu': true},
    {'title': 'Master Data', 'icon': Icons.storage, 'hasSubmenu': true},
    {'title': 'Pusat Bantuan', 'icon': Icons.help, 'hasSubmenu': true},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildActiveBody() {
    switch (_selectedMenu) {
      case 'Penjualan':
      case 'Kasir':
        return const CashierScreen();
      case 'Pesanan Penjualan':
        return const SalesOrderScreen();
      case 'Daftar Penjualan':
        return const SalesHistoryScreen();
      case 'Retur Penjualan':
        return const SalesReturnScreen();
      case 'Penjualan Tertolak':
        return const RejectedSalesScreen();
      case 'QRIS':
        return const QrisPaymentScreen();
      case 'Persediaan':
      case 'Daftar Produk':
      case 'Master Produk':
        return const ProductListScreen();
      case 'Master Kategori':
        return const CategoryScreen();
      case 'Master Satuan':
        return const UnitScreen();
      case 'Master Rak':
        return const ShelfScreen();
      case 'Master Gudang':
        return const WarehouseScreen();
      case 'Master Kategori Pelanggan':
        return const CustomerCategoryScreen();
      case 'Jenis Pelayanan':
        return const ServiceTypeScreen();
      case 'Jenis Antrian':
        return const QueueTypeScreen();
      case 'Produk Lab':
        return const LabProductScreen();
      case 'Master Item Pemeriksaan':
        return const ExaminationItemScreen();
      case 'Master Pajak':
        return const TaxScreen();
      case 'Rencana Pembelian':
        return const PurchasePlanScreen();
      case 'Pesanan Pembelian':
        return const PurchaseOrderScreen();
      case 'Faktur Pembelian':
        return const PurchaseInvoiceScreen();
      case 'Retur Pembelian':
        return const PurchaseReturnScreen();
      case 'Pelanggan':
        return const CustomerScreen();
      case 'Sales/Pelayan':
        return const SalesmanScreen();
      case 'Dokter':
        return const DoctorScreen();
      case 'Supplier':
        return const SupplierScreen();
      case 'Defecta':
        return const DefectaScreen();
      case 'Stok Kadaluarsa':
        return const ExpiryScreen();
      case 'Stok Opname':
        return const StockOpnameScreen();
      case 'Penyesuaian Stok':
        return const StockAdjustmentScreen();
      case 'Perpindahan Stok':
        return const StockTransferScreen();
      case 'Kas & Bank':
        return const FinanceScreen(initialTab: 0);
      case 'Jurnal Transaksi':
        return const FinanceScreen(initialTab: 1);
      case 'Laba Rugi':
        return const FinanceScreen(initialTab: 2);
      case 'Laporan Penjualan':
        return const ReportsScreen(initialTab: 0);
      case 'Laporan Pembelian':
        return const ReportsScreen(initialTab: 1);
      case 'Kartu Stok':
        return const ReportsScreen(initialTab: 2);
      case 'Laporan Pajak':
        return const ReportsScreen(initialTab: 3);
      case 'Dashboard Umum':
        return const DashboardScreen(type: 'Umum');
      case 'Dashboard Penjualan':
        return const DashboardScreen(type: 'Penjualan');
      case 'Dashboard Pembelian':
        return const DashboardScreen(type: 'Pembelian');
      case 'Dashboard Persediaan':
        return const DashboardScreen(type: 'Persediaan');
      case 'Home':
      default:
        // Placeholder check for un-implemented submenus
        if (_selectedMenu.startsWith('Master ') ||
            _selectedMenu.contains('Pembelian') ||
            _selectedMenu == 'Pelayanan Klinik' ||
            _selectedMenu == 'Pelayanan Apotek' ||
            _selectedMenu == 'Kondinyasi' ||
            _selectedMenu == 'Program Promo' ||
            _selectedMenu == 'Keuangan' ||
            _selectedMenu == 'Laporan' ||
            _selectedMenu == 'Analisis' ||
            _selectedMenu == 'Manajemen Pengguna' ||
            _selectedMenu == 'Pengaturan') {
          return _buildPlaceholderView(_selectedMenu);
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Cards Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 900 ? 2 : 1;
                  if (columns == 2) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: buildWelcomeCard()),
                        const SizedBox(width: 16),
                        Expanded(child: buildPromoBannerCard()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        buildWelcomeCard(),
                        const SizedBox(height: 16),
                        buildPromoBannerCard(),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
              
              // Bottom Logs Row (Activities and Update Log)
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 900 ? 2 : 1;
                  if (columns == 2) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: buildRecentActivityCard()),
                        const SizedBox(width: 16),
                        Expanded(child: buildUpdateLogCard()),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        buildRecentActivityCard(),
                        const SizedBox(height: 16),
                        buildUpdateLogCard(),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 1024;

    Widget buildSidebar() {
      return Container(
        width: _isSidebarCollapsed ? 70 : 260,
        color: AppColors.sidebarBackground,
        child: Column(
          children: [
            // Profile Area
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.white10, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.store, color: AppColors.primary, size: 24),
                  ),
                  if (!_isSidebarCollapsed) ...[
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Apotek Saya',
                            style: TextStyle(
                              color: AppColors.sidebarTextSelected,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'id: apotek',
                            style: TextStyle(
                              color: AppColors.sidebarText,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Search Bar (if not collapsed)
            if (!_isSidebarCollapsed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari fitur disini',
                      hintStyle: TextStyle(color: AppColors.sidebarText.withOpacity(0.5)),
                      prefixIcon: Icon(Icons.search, size: 18, color: AppColors.sidebarText.withOpacity(0.7)),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ),
            
            // Menu List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isDashboard = item['title'] == 'Dashboard';
                  final isPembelian = item['title'] == 'Pembelian';
                  final isMasterData = item['title'] == 'Master Data';
                  final isPersediaan = item['title'] == 'Persediaan';
                  final isKeuangan = item['title'] == 'Keuangan';
                  final isLaporan = item['title'] == 'Laporan';
                  final isPenjualan = item['title'] == 'Penjualan';
                  final isKontak = item['title'] == 'Kontak';
                  
                  Widget buildMenuItem(String title, IconData icon, bool hasChevron, {double paddingLeft = 16.0, VoidCallback? customTap, Widget? badge}) {
                    final isSelected = _selectedMenu == title;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: customTap ?? () {
                          setState(() {
                            _selectedMenu = title;
                          });
                        },
                        hoverColor: AppColors.sidebarHover,
                        child: Container(
                          height: 40,
                          padding: EdgeInsets.only(left: paddingLeft, right: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.sidebarSelected : Colors.transparent,
                            border: isSelected 
                                ? const Border(left: BorderSide(color: AppColors.accent, width: 4.0))
                                : null,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                size: 18,
                                color: isSelected ? AppColors.sidebarTextSelected : AppColors.sidebarText,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? AppColors.sidebarTextSelected : AppColors.sidebarText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (badge != null && !_isSidebarCollapsed) ...[
                                badge,
                                const SizedBox(width: 4),
                              ],
                              if (hasChevron && !_isSidebarCollapsed)
                                Icon(
                                  isDashboard && _isDashboardExpanded
                                      ? Icons.expand_less
                                      : isPembelian && _isPembelianExpanded
                                          ? Icons.expand_less
                                          : isMasterData && _isMasterDataExpanded
                                              ? Icons.expand_less
                                              : isPersediaan && _isPersediaanExpanded
                                                  ? Icons.expand_less
                                                  : isKeuangan && _isKeuanganExpanded
                                                      ? Icons.expand_less
                                                      : isLaporan && _isLaporanExpanded
                                                          ? Icons.expand_less
                                                          : isPenjualan && _isPenjualanExpanded
                                                              ? Icons.expand_less
                                                              : isKontak && _isKontakExpanded
                                                                  ? Icons.expand_less
                                                                  : Icons.chevron_right,
                                  size: 14,
                                  color: AppColors.sidebarText.withOpacity(0.5),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  if (isDashboard) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Dashboard', Icons.dashboard, true, customTap: () {
                          setState(() {
                            _isDashboardExpanded = !_isDashboardExpanded;
                            if (_isDashboardExpanded) {
                              _selectedMenu = 'Dashboard Umum';
                            } else {
                              _selectedMenu = 'Dashboard';
                            }
                          });
                        }),
                        if (_isDashboardExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Dashboard Umum', Icons.insights, false, paddingLeft: 32.0),
                          buildMenuItem('Dashboard Penjualan', Icons.trending_up, false, paddingLeft: 32.0),
                          buildMenuItem('Dashboard Pembelian', Icons.shopping_bag_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Dashboard Persediaan', Icons.inventory_2_outlined, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isPembelian) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Pembelian', Icons.shopping_bag, true, customTap: () {
                          setState(() {
                            _isPembelianExpanded = !_isPembelianExpanded;
                            if (_isPembelianExpanded) {
                              _selectedMenu = 'Faktur Pembelian';
                            } else {
                              _selectedMenu = 'Pembelian';
                            }
                          });
                        }),
                        if (_isPembelianExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem(
                            'Rencana Pembelian',
                            Icons.playlist_add_check,
                            false,
                            paddingLeft: 32.0,
                            badge: ListenableBuilder(
                              listenable: globalAppState,
                              builder: (context, _) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFF4DB6AC).withOpacity(0.8), borderRadius: BorderRadius.circular(10)),
                                  child: Text('${globalAppState.purchasePlans.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                );
                              },
                            ),
                          ),
                          buildMenuItem('Pesanan Pembelian', Icons.schedule, false, paddingLeft: 32.0),
                          buildMenuItem('Faktur Pembelian', Icons.receipt_long_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Retur Pembelian', Icons.assignment_return_outlined, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isPersediaan) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Persediaan', Icons.inventory, true, customTap: () {
                          setState(() {
                            _isPersediaanExpanded = !_isPersediaanExpanded;
                            if (_isPersediaanExpanded) {
                              _selectedMenu = 'Daftar Produk';
                            } else {
                              _selectedMenu = 'Persediaan';
                            }
                          });
                        }),
                        if (_isPersediaanExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Daftar Produk', Icons.inventory_2_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Defecta', Icons.warning_amber_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Stok Kadaluarsa', Icons.running_with_errors_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Stok Opname', Icons.fact_check_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Penyesuaian Stok', Icons.tune_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Perpindahan Stok', Icons.swap_horiz_outlined, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isMasterData) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Master Data', Icons.storage, true, customTap: () {
                          setState(() {
                            _isMasterDataExpanded = !_isMasterDataExpanded;
                            if (_isMasterDataExpanded) {
                              _selectedMenu = 'Master Produk';
                            } else {
                              _selectedMenu = 'Master Data';
                            }
                          });
                        }),
                        if (_isMasterDataExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Master Produk', Icons.inventory_2_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Kategori', Icons.category_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Satuan', Icons.straighten_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Rak', Icons.grid_view_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Gudang', Icons.warehouse_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Kategori Pelanggan', Icons.people_outline, false, paddingLeft: 32.0),
                          buildMenuItem('Jenis Pelayanan', Icons.assignment_ind_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Jenis Antrian', Icons.format_list_numbered_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Produk Lab', Icons.biotech_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Item Pemeriksaan', Icons.checklist_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Master Pajak', Icons.percent_outlined, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isKeuangan) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Keuangan', Icons.account_balance_wallet, true, customTap: () {
                          setState(() {
                            _isKeuanganExpanded = !_isKeuanganExpanded;
                            if (_isKeuanganExpanded) {
                              _selectedMenu = 'Kas & Bank';
                            } else {
                              _selectedMenu = 'Keuangan';
                            }
                          });
                        }),
                        if (_isKeuanganExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Kas & Bank', Icons.account_balance, false, paddingLeft: 32.0),
                          buildMenuItem('Jurnal Transaksi', Icons.receipt_long, false, paddingLeft: 32.0),
                          buildMenuItem('Laba Rugi', Icons.show_chart, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isLaporan) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Laporan', Icons.analytics, true, customTap: () {
                          setState(() {
                            _isLaporanExpanded = !_isLaporanExpanded;
                            if (_isLaporanExpanded) {
                              _selectedMenu = 'Laporan Penjualan';
                            } else {
                              _selectedMenu = 'Laporan';
                            }
                          });
                        }),
                        if (_isLaporanExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Laporan Penjualan', Icons.point_of_sale, false, paddingLeft: 32.0),
                          buildMenuItem('Laporan Pembelian', Icons.shopping_bag, false, paddingLeft: 32.0),
                          buildMenuItem('Kartu Stok', Icons.view_headline, false, paddingLeft: 32.0),
                          buildMenuItem('Laporan Pajak', Icons.percent, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  if (isPenjualan) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Penjualan', Icons.shopping_cart, true, customTap: () {
                          setState(() {
                            _isPenjualanExpanded = !_isPenjualanExpanded;
                            if (_isPenjualanExpanded) {
                              _selectedMenu = 'Kasir';
                            } else {
                              _selectedMenu = 'Penjualan';
                            }
                          });
                        }),
                        if (_isPenjualanExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Kasir', Icons.point_of_sale, false, paddingLeft: 32.0),
                          buildMenuItem('Pesanan Penjualan', Icons.assignment_outlined, false, paddingLeft: 32.0, badge: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                            child: const Text('BETA', style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                          )),
                          buildMenuItem('Daftar Penjualan', Icons.receipt_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Retur Penjualan', Icons.assignment_return_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Penjualan Tertolak', Icons.sms_failed_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('QRIS', Icons.qr_code_scanner_outlined, false, paddingLeft: 32.0, badge: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                            child: const Text('BETA', style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                          )),
                        ],
                      ],
                    );
                  }

                  if (isKontak) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        buildMenuItem('Kontak', Icons.contacts, true, customTap: () {
                          setState(() {
                            _isKontakExpanded = !_isKontakExpanded;
                            if (_isKontakExpanded) {
                              _selectedMenu = 'Pelanggan';
                            } else {
                              _selectedMenu = 'Kontak';
                            }
                          });
                        }),
                        if (_isKontakExpanded && !_isSidebarCollapsed) ...[
                          buildMenuItem('Pelanggan', Icons.person_outline, false, paddingLeft: 32.0),
                          buildMenuItem('Supplier', Icons.local_shipping_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Dokter', Icons.medical_services_outlined, false, paddingLeft: 32.0),
                          buildMenuItem('Sales/Pelayan', Icons.badge_outlined, false, paddingLeft: 32.0),
                        ],
                      ],
                    );
                  }

                  // Render default menu item
                  final isSelected = _selectedMenu == item['title'];
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedMenu = item['title'];
                        });
                      },
                      hoverColor: AppColors.sidebarHover,
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.sidebarSelected : Colors.transparent,
                          border: isSelected 
                              ? const Border(left: BorderSide(color: AppColors.accent, width: 4.0))
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item['icon'],
                              size: 20,
                              color: isSelected ? AppColors.sidebarTextSelected : AppColors.sidebarText,
                            ),
                            if (!_isSidebarCollapsed) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item['title'],
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? AppColors.sidebarTextSelected : AppColors.sidebarText,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (item['isBeta'] == true)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'BETA',
                                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              if (item['hasSubmenu'] == true)
                                Icon(
                                  Icons.chevron_right,
                                  size: 14,
                                  color: AppColors.sidebarText.withOpacity(0.5),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Sidebar Footer Actions (Billing, Help, Subscription Status, etc.)
            if (!_isSidebarCollapsed) ...[
              const Divider(color: Colors.white10, height: 1),
              Container(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Billing / Panduan
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {},
                            child: const Row(
                              children: [
                                Icon(Icons.payment, color: Colors.amber, size: 16),
                                SizedBox(width: 6),
                                Text('Billing', style: TextStyle(color: Colors.white, fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {},
                            child: const Row(
                              children: [
                                Icon(Icons.menu_book, color: Colors.blueAccent, size: 16),
                                SizedBox(width: 6),
                                Text('Panduan', style: TextStyle(color: Colors.white, fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Subscription Promo/Info card
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.orangeAccent.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('354 hari sisa', style: TextStyle(color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                                child: const Text('Paket Premium', style: TextStyle(color: Colors.black87, fontSize: 8, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text('Hingga 27/06/2027 18:05', style: TextStyle(color: Colors.white70, fontSize: 9)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Play Store Badges
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Center(
                              child: Text('Google Play', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Center(
                              child: Text('App Store', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Version Label
                    const Center(
                      child: Text(
                        'Versi: (v3.59.5-bbda0e3)',
                        style: TextStyle(color: Colors.white38, fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      );
    }

    return Scaffold(
      drawer: !isDesktop ? Drawer(child: buildSidebar()) : null,
      body: Row(
        children: [
          // Permanent sidebar on Desktop
          if (isDesktop) buildSidebar(),
          
          // Main content area
          Expanded(
            child: Column(
              children: [
                // Top Header Panel
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  color: Colors.white,
                  child: Row(
                    children: [
                      // Sidebar toggler / Hamburger
                      IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () {
                          if (isDesktop) {
                            setState(() {
                              _isSidebarCollapsed = !_isSidebarCollapsed;
                            });
                          } else {
                            Scaffold.of(context).openDrawer();
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      
                      // Session & User Info (Responsive layout)
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final showDetails = constraints.maxWidth > 400;
                            return Row(
                              children: [
                                if (showDetails) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Kode Sesi: B260708-1',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                const Flexible(
                                  child: Text(
                                    'Pengguna: Admin',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      // Header Right Actions
                      Row(
                        children: [
                          // Tanya AI Button
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.smart_toy, size: 14, color: AppColors.primary),
                            label: const Text('Tanya AI', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary.withOpacity(0.08),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          const SizedBox(width: 8),
                          
                          // Notification Icon with Badge
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_none_outlined, color: AppColors.textPrimary),
                                onPressed: () {},
                              ),
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: const Text(
                                    '6',
                                    style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              )
                            ],
                          ),
                          
                          // WhatsApp Contact
                          IconButton(
                            icon: const Icon(Icons.chat_bubble_outline, color: Colors.green),
                            onPressed: () {},
                          ),
                          
                          // Help Button
                          IconButton(
                            icon: const Icon(Icons.help_outline, color: AppColors.textSecondary),
                            onPressed: () {},
                          ),
                          
                          // Refresh Button
                          IconButton(
                            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                            onPressed: () {},
                          ),
                          
                          // Logout Button
                          IconButton(
                            icon: const Icon(Icons.logout, color: Colors.redAccent),
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/login');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Dashboard Body Content
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: _buildActiveBody(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Welcome banner/card
  Widget buildWelcomeCard() {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Admin 👋',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Selamat datang di Aplikasi Apotek SaaS. Mulai isi master data dan transaksi dari menu samping.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        child: const Text('Panduan Aplikasi', style: TextStyle(fontSize: 12, color: Colors.white)),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        child: const Text('Perlu Bantuan?', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Robo mascot placeholder drawing
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.android, size: 64, color: AppColors.secondary),
            ),
          ],
        ),
      ),
    );
  }

  // Right banner
  Widget buildPromoBannerCard() {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kelola apotek lebih mudah',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kelola stok, penjualan, dan laporan apotek dalam satu aplikasi',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'NEW: Buat Video',
                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const Text(
                    'Buat video dan dapatkan saldo e-wallet.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Custom QR drawing representation
            Container(
              width: 80,
              height: 80,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                children: const [
                  // Fake QR block pixels
                  ColoredBox(color: Colors.black),
                  ColoredBox(color: Colors.transparent),
                  ColoredBox(color: Colors.black),
                  ColoredBox(color: Colors.black),
                  ColoredBox(color: Colors.black),
                  ColoredBox(color: Colors.transparent),
                  ColoredBox(color: Colors.transparent),
                  ColoredBox(color: Colors.black),
                  ColoredBox(color: Colors.black),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Recent Activity Log Card
  Widget buildRecentActivityCard() {
    final List<Map<String, String>> activities = [
      {'waktu': '08-07-2026 12:15', 'aktivitas': 'Buka Sesi Baru'},
      {'waktu': '05-07-2026 20:56', 'aktivitas': 'Buka Sesi Baru'},
    ];

    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Aktivitas Terakhir Akun Anda',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary.withOpacity(0.7)),
              ],
            ),
            const SizedBox(height: 12),
            Table(
              border: TableBorder(
                horizontalInside: BorderSide(color: Colors.grey[200]!, width: 0.5),
              ),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(3),
              },
              children: [
                // Header row
                const TableRow(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('Waktu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('Aktivitas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  ],
                ),
                // Data rows
                ...List.generate(activities.length, (index) {
                  final act = activities[index];
                  return TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text(act['waktu']!, style: const TextStyle(fontSize: 12))),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text(act['aktivitas']!, style: const TextStyle(fontSize: 12, color: Colors.blue))),
                    ],
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Update Log Card
  Widget buildUpdateLogCard() {
    final List<Map<String, String>> updates = [
      {'tgl': '2026-06-18', 'update': 'Brosur Sales Tercecer? Catat Semua Penawaran Harga Supplier Langsung di Sistem!'},
      {'tgl': '2026-06-15', 'update': 'Faktur Fisik Hilang? Tenang, Fotonya Aman di Sistem!'},
      {'tgl': '2026-06-11', 'update': 'Stok Gudang Berantakan? Kini Admin Bisa Kunci Gudang Penjualannya!'},
      {'tgl': '2026-06-11', 'update': 'Penjualan Tertunda di Kasir Langsung Tersimpan Ke Server atau Tidak? Atur di Konfigurasi!'},
    ];

    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Aplikasi',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: updates.length,
              separatorBuilder: (context, index) => Divider(color: Colors.grey[100], height: 1),
              itemBuilder: (context, index) {
                final upd = updates[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${index + 1}', style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 8),
                      Text(upd['tgl']!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          upd['update']!,
                          style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 16, color: AppColors.textSecondary),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderView(String title) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: AppColors.primary.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Fitur $title Sedang Dalam Pengembangan',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Modul ini akan segera tersedia pada update berikutnya.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
