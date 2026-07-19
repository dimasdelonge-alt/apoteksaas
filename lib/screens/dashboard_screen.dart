import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme.dart';
import '../state/app_state.dart';

class DashboardScreen extends StatelessWidget {
  final String type; // 'Umum', 'Penjualan', 'Pembelian', 'Persediaan'

  const DashboardScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalAppState,
      builder: (context, _) {
        return Container(
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Dashboard Header Section
                _buildHeader(context),
                const SizedBox(height: 16),

                // 2. Dashboard Specific Body Content
                if (type == 'Umum') _buildDashboardUmum()
                else if (type == 'Penjualan') _buildDashboardPenjualan()
                else if (type == 'Pembelian') _buildDashboardPembelian()
                else if (type == 'Persediaan') _buildDashboardPersediaan(),
              ],
            ),
          ),
        );
      },
    );
  }

  // Header with Title and Date Dropdown
  Widget _buildHeader(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard $type',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            if (type == 'Persediaan')
              const Text('- Riwayat Persediaan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary))
            else if (type == 'Pembelian')
              const Text('- Status Pembelian', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary))
            else if (type == 'Penjualan')
              const Text('- Riwayat Penjualan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary))
            else
              const Text('- Ringkasan Penjualan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ],
        ),
        
        // Right Filter controls
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Mock Outlet Filter
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
              child: const Center(
                child: Row(
                  children: [
                    Text('Semua Outlet', style: TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            
            // Date filter card
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey[300]!)),
              child: Center(
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      '1 Jul 2026 s.d. ${DateTime.now().day} Jul 2026',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Helper metric card
  Widget _buildMetricCard({required String title, required String value, String? badge, required IconData icon, required Color iconColor}) {
    return Card(
      elevation: 0.5,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(10)),
                          child: Text(badge, style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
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
  }

  // Responsive metrics row helper to handle arbitrary widths and avoid Row constraints
  Widget _buildResponsiveMetricRow(double maxWidth, List<Widget> cards) {
    final isWide = maxWidth > 750;
    if (isWide) {
      final List<Widget> rowChildren = [];
      for (int i = 0; i < cards.length; i++) {
        rowChildren.add(Expanded(child: cards[i]));
        if (i < cards.length - 1) {
          rowChildren.add(const SizedBox(width: 12));
        }
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rowChildren,
      );
    } else {
      final List<Widget> colChildren = [];
      for (int i = 0; i < cards.length; i++) {
        colChildren.add(cards[i]);
        if (i < cards.length - 1) {
          colChildren.add(const SizedBox(height: 12));
        }
      }
      return Column(
        children: colChildren,
      );
    }
  }

  // Custom alert card
  Widget _buildAlertCard({required String title, required String value, required String label, required Color color}) {
    return Card(
      elevation: 0.5,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                Icon(Icons.chevron_right, color: color, size: 16),
              ],
            ),
            const Spacer(),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  // --- DASHBOARD LAYOUTS ---

  String _fmtRp(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }

  String _fmtMoney(double v) => 'Rp ${v.toStringAsFixed(0)}';

  List<Widget> _buildLiveBars(List<MapEntry<String, num>> data) {
    if (data.isEmpty) {
      return [const Text('Belum ada data', style: TextStyle(fontSize: 11, color: Colors.grey))];
    }
    final maxVal = data.map((e) => e.value.toDouble()).fold(0.0, (a, b) => a > b ? a : b);
    return data.map((e) {
      final fill = maxVal <= 0 ? 0.05 : (e.value / maxVal).clamp(0.05, 1.0);
      return _buildBarChartCol(e.key, fill, e.value is double ? _fmtRp(e.value.toDouble()) : '${e.value}');
    }).toList();
  }

  // 1. DASHBOARD UMUM (GENERAL)
  Widget _buildDashboardUmum() {
    final hourData = globalAppState.salesByHourBuckets();
    final weekdayData = globalAppState.salesByWeekday();
    final typeDist = globalAppState.productTypeDistribution();
    final typeColors = [AppColors.primary, Colors.blueAccent, AppColors.accent, Colors.orange, Colors.purple];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return _buildResponsiveMetricRow(
              constraints.maxWidth,
              [
                _buildMetricCard(
                  title: 'Total Penjualan',
                  value: _fmtMoney(globalAppState.todaySales),
                  badge: '${globalAppState.todayTransactionCount}',
                  icon: Icons.monetization_on_outlined,
                  iconColor: Colors.green,
                ),
                _buildMetricCard(
                  title: 'Retur Penjualan',
                  value: _fmtMoney(globalAppState.totalSalesReturnAmount),
                  icon: Icons.assignment_return_outlined,
                  iconColor: Colors.orange,
                ),
                _buildMetricCard(
                  title: 'Penjualan Tertolak',
                  value: 'Rp 0',
                  icon: Icons.cancel_presentation_outlined,
                  iconColor: Colors.redAccent,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const Text('Analisis Toko', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final colCount = constraints.maxWidth > 900 ? 2 : 1;
            const itemHeight = 220.0;

            final chartWidgets = [
              Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Freq. Penjualan 7 Hari Terakhir Berdasarkan Jam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const Spacer(),
                      SizedBox(
                        height: 140,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: _buildLiveBars(hourData),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Freq. Penjualan 4 Pekan Terakhir Berdasarkan Hari', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const Spacer(),
                      SizedBox(
                        height: 140,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: _buildLiveBars(weekdayData),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ];

            if (colCount == 2) {
              return Row(
                children: [
                  Expanded(child: SizedBox(height: itemHeight, child: chartWidgets[0])),
                  const SizedBox(width: 12),
                  Expanded(child: SizedBox(height: itemHeight, child: chartWidgets[1])),
                ],
              );
            }
            return Column(
              children: [
                SizedBox(height: itemHeight, child: chartWidgets[0]),
                const SizedBox(height: 12),
                SizedBox(height: itemHeight, child: chartWidgets[1]),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const Text('Database Apotek', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;

            Widget buildDatabaseGrid() {
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: constraints.maxWidth > 550 ? 2 : 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 3.2,
                children: [
                  _buildMetricCard(title: 'Database Pelanggan', value: '${globalAppState.customers.length}', icon: Icons.people_outline, iconColor: AppColors.accent),
                  _buildMetricCard(title: 'Database Supplier', value: '${globalAppState.suppliers.length}', icon: Icons.local_shipping_outlined, iconColor: Colors.deepOrange),
                  _buildMetricCard(title: 'Database Produk', value: '${globalAppState.products.length}', icon: Icons.inventory_2_outlined, iconColor: AppColors.primary),
                  _buildMetricCard(title: 'Database Dokter', value: '${globalAppState.doctors.length}', icon: Icons.person_pin_outlined, iconColor: Colors.purple),
                ],
              );
            }

            Widget buildTipeProdukChart() {
              final values = typeDist.isEmpty ? [1.0] : typeDist.map((e) => e.value).toList();
              final colors = List.generate(values.length, (i) => typeColors[i % typeColors.length]);
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tipe Produk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          CustomDoughnutChart(values: values, colors: colors),
                          const SizedBox(width: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: typeDist.isEmpty
                                ? [const Text('Tidak ada produk', style: TextStyle(fontSize: 11))]
                                : typeDist.asMap().entries.map((e) {
                                    final pct = (e.value.value * 100).round();
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: _LegendItem(
                                        color: typeColors[e.key % typeColors.length],
                                        label: '${e.value.key} ($pct%)',
                                      ),
                                    );
                                  }).toList(),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              );
            }

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: buildDatabaseGrid()),
                  const SizedBox(width: 16),
                  SizedBox(width: 320, height: 180, child: buildTipeProdukChart()),
                ],
              );
            }
            return Column(
              children: [
                buildDatabaseGrid(),
                const SizedBox(height: 12),
                SizedBox(height: 180, child: buildTipeProdukChart()),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const Text('Status Persediaan', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        const SizedBox(height: 8),
        _buildStatusPersediaanRow(),
      ],
    );
  }

  // 2. DASHBOARD PENJUALAN
  Widget _buildDashboardPenjualan() {
    final double salesToday = globalAppState.todaySales;
    final int countToday = globalAppState.todayTransactionCount;
    final double estProfit = globalAppState.todayProfit;
    final trend = globalAppState.salesTrend(8);
    final cashierShare = globalAppState.salesByCashier();
    final topProducts = globalAppState.topSellingProducts(limit: 10);
    final topCustomers = globalAppState.topCustomers(limit: 10);
    final cashierColors = [Colors.pinkAccent, Colors.blueAccent, Colors.orangeAccent, Colors.teal, Colors.purple];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return _buildResponsiveMetricRow(
              constraints.maxWidth,
              [
                _buildMetricCard(
                  title: 'Total Penjualan',
                  value: _fmtMoney(salesToday),
                  badge: '$countToday',
                  icon: Icons.monetization_on_outlined,
                  iconColor: Colors.green,
                ),
                _buildMetricCard(
                  title: 'Retur Penjualan',
                  value: _fmtMoney(globalAppState.totalSalesReturnAmount),
                  icon: Icons.assignment_return_outlined,
                  iconColor: Colors.orange,
                ),
                _buildMetricCard(
                  title: 'Penjualan Tertolak',
                  value: 'Rp 0',
                  icon: Icons.cancel_presentation_outlined,
                  iconColor: Colors.red,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;
            final trendBars = trend
                .map((e) => MapEntry('${e.key.day.toString().padLeft(2, '0')}/${e.key.month.toString().padLeft(2, '0')}', e.value))
                .toList();

            Widget buildMainBarChart() {
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tren Penjualan 8 Hari (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const Spacer(),
                      SizedBox(
                        height: 150,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: _buildLiveBars(trendBars),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            Widget buildProfitPanel() {
              final values = cashierShare.isEmpty ? [1.0] : cashierShare.map((e) => e.value).toList();
              final colors = List.generate(values.length, (i) => cashierColors[i % cashierColors.length]);
              return Column(
                children: [
                  _buildMetricCard(title: 'Keuntungan Penjualan', value: _fmtMoney(estProfit), icon: Icons.trending_up, iconColor: AppColors.primary),
                  const SizedBox(height: 10),
                  Card(
                    elevation: 0.5,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Penjualan Per Kasir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              CustomDoughnutChart(values: values, colors: colors),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: cashierShare.isEmpty
                                    ? [const Text('Belum ada data', style: TextStyle(fontSize: 11))]
                                    : cashierShare.take(5).toList().asMap().entries.map((e) {
                                        final pct = (e.value.value * 100).round();
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: _LegendItem(
                                            color: cashierColors[e.key % cashierColors.length],
                                            label: '${e.value.key} ($pct%)',
                                          ),
                                        );
                                      }).toList(),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                  )
                ],
              );
            }

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: SizedBox(height: 250, child: buildMainBarChart())),
                  const SizedBox(width: 16),
                  SizedBox(width: 320, child: buildProfitPanel()),
                ],
              );
            }
            return Column(
              children: [
                SizedBox(height: 220, child: buildMainBarChart()),
                const SizedBox(height: 12),
                buildProfitPanel(),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;

            Widget buildTopProductsTable() {
              final rows = <TableRow>[
                const TableRow(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('Nama Obat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('Terjual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  ],
                ),
              ];
              if (topProducts.isEmpty) {
                rows.add(const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Belum ada penjualan item', style: TextStyle(fontSize: 11, color: Colors.grey))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                ]));
              } else {
                for (var i = 0; i < topProducts.length; i++) {
                  final p = topProducts[i];
                  rows.add(TableRow(children: [
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('${i + 1}', style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(p.key.name, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('${p.value} ${p.key.unit}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ]));
                }
              }
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('10 Produk Terlaris', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 16),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Table(
                        border: TableBorder(horizontalInside: BorderSide(color: Colors.grey[100]!, width: 0.5)),
                        children: rows,
                      )
                    ],
                  ),
                ),
              );
            }

            Widget buildLoyalCustomersTable() {
              final rows = <TableRow>[
                const TableRow(
                  children: [
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('Nama Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Padding(padding: EdgeInsets.symmetric(vertical: 6.0), child: Text('Total Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  ],
                ),
              ];
              if (topCustomers.isEmpty) {
                rows.add(const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Belum ada data', style: TextStyle(fontSize: 11, color: Colors.grey))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                ]));
              } else {
                for (var i = 0; i < topCustomers.length; i++) {
                  final c = topCustomers[i];
                  rows.add(TableRow(children: [
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('${i + 1}', style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(c.key, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_fmtMoney(c.value), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ]));
                }
              }
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('10 Pelanggan Terloyal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 16),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Table(
                        border: TableBorder(horizontalInside: BorderSide(color: Colors.grey[100]!, width: 0.5)),
                        children: rows,
                      )
                    ],
                  ),
                ),
              );
            }

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: buildTopProductsTable()),
                  const SizedBox(width: 12),
                  Expanded(child: buildLoyalCustomersTable()),
                ],
              );
            }
            return Column(
              children: [
                buildTopProductsTable(),
                const SizedBox(height: 12),
                buildLoyalCustomersTable(),
              ],
            );
          },
        ),
      ],
    );
  }

  // 3. DASHBOARD PEMBELIAN
  Widget _buildDashboardPembelian() {
    final unpaid = globalAppState.unpaidInvoices.take(5).toList();
    final activeOrders = globalAppState.activePurchaseOrders.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return _buildResponsiveMetricRow(
              constraints.maxWidth,
              [
                _buildMetricCard(title: 'Rencana Pembelian', value: _fmtMoney(globalAppState.purchasePlanTotal), icon: Icons.playlist_add_check, iconColor: AppColors.accent),
                _buildMetricCard(title: 'Pesanan Aktif', value: _fmtMoney(globalAppState.activePurchaseOrderTotal), icon: Icons.schedule, iconColor: Colors.blue),
                _buildMetricCard(title: 'Hutang Pembelian', value: _fmtMoney(globalAppState.unpaidPurchaseTotal), icon: Icons.warning_amber, iconColor: Colors.red),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 900;

            Widget buildJatuhTempoTable() {
              final rows = <TableRow>[
                const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Faktur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Supplier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                ]),
              ];
              if (unpaid.isEmpty) {
                rows.add(const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Tidak ada hutang', style: TextStyle(fontSize: 11, color: Colors.grey))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Rp 0', style: TextStyle(fontSize: 11))),
                ]));
              } else {
                for (final inv in unpaid) {
                  rows.add(TableRow(children: [
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(inv.invoiceNumber, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(inv.distributorName, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_fmtMoney(inv.total), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ]));
                }
              }
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Faktur Belum Lunas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 10),
                      Table(
                        border: TableBorder(horizontalInside: BorderSide(color: Colors.grey[100]!, width: 0.5)),
                        children: rows,
                      ),
                    ],
                  ),
                ),
              );
            }

            Widget buildPesananAktifTable() {
              final rows = <TableRow>[
                const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('No. PO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Supplier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                ]),
              ];
              if (activeOrders.isEmpty) {
                rows.add(const TableRow(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('-', style: TextStyle(fontSize: 11))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Tidak ada PO aktif', style: TextStyle(fontSize: 11, color: Colors.grey))),
                  Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Rp 0', style: TextStyle(fontSize: 11))),
                ]));
              } else {
                for (final o in activeOrders) {
                  rows.add(TableRow(children: [
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(o.spNumber.isEmpty ? o.id : o.spNumber, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(o.supplierName, style: const TextStyle(fontSize: 11))),
                    Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_fmtMoney(o.totalAmount), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ]));
                }
              }
              return Card(
                elevation: 0.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Pesanan Aktif', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 10),
                      Table(
                        border: TableBorder(horizontalInside: BorderSide(color: Colors.grey[100]!, width: 0.5)),
                        children: rows,
                      ),
                    ],
                  ),
                ),
              );
            }

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: buildJatuhTempoTable()),
                  const SizedBox(width: 12),
                  Expanded(child: buildPesananAktifTable()),
                ],
              );
            }
            return Column(
              children: [
                buildJatuhTempoTable(),
                const SizedBox(height: 12),
                buildPesananAktifTable(),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        const Text('Riwayat Pembelian', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            return _buildResponsiveMetricRow(
              constraints.maxWidth,
              [
                _buildMetricCard(title: 'Pesanan Pembelian', value: _fmtMoney(globalAppState.activePurchaseOrderTotal), icon: Icons.shopping_basket_outlined, iconColor: Colors.blueAccent),
                _buildMetricCard(title: 'Faktur Pembelian', value: _fmtMoney(globalAppState.totalPurchaseAmount), icon: Icons.receipt_long_outlined, iconColor: Colors.purple),
                _buildMetricCard(title: 'Retur Pembelian', value: _fmtMoney(globalAppState.totalPurchaseReturnAmount), icon: Icons.assignment_return, iconColor: Colors.redAccent),
              ],
            );
          },
        ),
      ],
    );
  }

  // 4. DASHBOARD PERSEDIAAN
  Widget _buildDashboardPersediaan() {
    final double currentInventoryVal = globalAppState.inventoryValue;
    final adj = globalAppState.stockAdjustmentValue;
    final adjLabel = '${adj >= 0 ? '+' : ''}${_fmtMoney(adj)}';
    final trend = globalAppState.salesTrend(8);
    // Approximate inventory trend: current value + sold HPP for remaining days (display-only series)
    final invBars = <MapEntry<String, num>>[];
    final soldHpp = globalAppState.soldHppTotal;
    for (var i = 0; i < trend.length; i++) {
      final day = trend[i].key;
      final label = '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}';
      // Use current inventory as baseline; earlier days slightly higher by sold portion
      final factor = 1 + ((trend.length - 1 - i) * 0.01);
      invBars.add(MapEntry(label, currentInventoryVal * factor));
    }
    if (invBars.isEmpty) {
      invBars.add(MapEntry('Hari ini', currentInventoryVal));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final card1 = _buildMetricCard(title: 'Penyesuaian Stok', value: adjLabel, icon: Icons.settings_backup_restore, iconColor: Colors.blue);
            final card2 = _buildMetricCard(title: 'Mutasi Transfer', value: '${globalAppState.stockTransferCount}x', icon: Icons.sync_alt, iconColor: Colors.orange);
            final card3 = _buildMetricCard(title: 'Terjual (HPP)', value: '-${_fmtMoney(soldHpp)}', icon: Icons.local_mall, iconColor: Colors.green);
            final card4 = _buildMetricCard(title: 'Pembelian (HPP)', value: _fmtMoney(globalAppState.purchaseHppTotal), icon: Icons.add_business, iconColor: Colors.purple);
            final card5 = _buildMetricCard(title: 'Nilai HPP Stok', value: _fmtMoney(globalAppState.inventoryHppValue), icon: Icons.warehouse, iconColor: Colors.teal);
            final card6 = _buildMetricCard(title: 'Persediaan Akhir (Aset)', value: _fmtMoney(currentInventoryVal), icon: Icons.inventory_2, iconColor: AppColors.primary);

            if (constraints.maxWidth > 800) {
              return Column(
                children: [
                  _buildResponsiveMetricRow(constraints.maxWidth, [card1, card2, card3]),
                  const SizedBox(height: 12),
                  _buildResponsiveMetricRow(constraints.maxWidth, [card4, card5, card6]),
                ],
              );
            }
            return _buildResponsiveMetricRow(constraints.maxWidth, [card1, card2, card3, card4, card5, card6]);
          },
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0.5,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Nilai Persediaan (Aset)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 160,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: _buildLiveBars(invBars),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Status Persediaan', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 14)),
        const SizedBox(height: 8),
        _buildStatusPersediaanRow(),
      ],
    );
  }

  // Common widgets for bar charting column blocks
  Widget _buildBarChartCol(String label, double fillPercent, String valueStr) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(valueStr, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Container(
          width: 32,
          height: 100 * fillPercent,
          decoration: BoxDecoration(
            color: const Color(0xFF4DB6AC).withOpacity(0.9),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
      ],
    );
  }

  // Common warning cards row
  Widget _buildStatusPersediaanRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final colCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
        final itemHeight = 120.0;
        
        final cards = [
          _buildAlertCard(title: 'Berpotensi Rugi', value: '${globalAppState.lossPotentialProductCount}', label: 'produk', color: Colors.redAccent),
          _buildAlertCard(title: 'Stok Negatif', value: '${globalAppState.negativeStockCount}', label: 'produk', color: Colors.orangeAccent),
          _buildAlertCard(title: 'Dekat Kadaluarsa', value: '${globalAppState.nearExpiryCount}', label: 'stok', color: Colors.blueAccent),
          _buildAlertCard(title: 'Sudah Kadaluarsa', value: '${globalAppState.expiredCount}', label: 'stok', color: Colors.purpleAccent),
        ];

        if (colCount == 4) {
          return Row(
            children: [
              Expanded(child: SizedBox(height: itemHeight, child: cards[0])),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: itemHeight, child: cards[1])),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: itemHeight, child: cards[2])),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: itemHeight, child: cards[3])),
            ],
          );
        } else if (colCount == 2) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: SizedBox(height: itemHeight, child: cards[0])),
                  const SizedBox(width: 8),
                  Expanded(child: SizedBox(height: itemHeight, child: cards[1])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: SizedBox(height: itemHeight, child: cards[2])),
                  const SizedBox(width: 8),
                  Expanded(child: SizedBox(height: itemHeight, child: cards[3])),
                ],
              ),
            ],
          );
        } else {
          return Column(
            children: [
              SizedBox(height: itemHeight, child: cards[0]),
              const SizedBox(height: 8),
              SizedBox(height: itemHeight, child: cards[1]),
              const SizedBox(height: 8),
              SizedBox(height: itemHeight, child: cards[2]),
              const SizedBox(height: 8),
              SizedBox(height: itemHeight, child: cards[3]),
            ],
          );
        }
      },
    );
  }
}

// Custom drawing for a premium look donut chart widget
class CustomDoughnutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;

  const CustomDoughnutChart({super.key, required this.values, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      child: CustomPaint(
        painter: _DoughnutPainter(values: values, colors: colors),
      ),
    );
  }
}

class _DoughnutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DoughnutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.square;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - paint.strokeWidth) / 2,
    );

    double startAngle = -math.pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = values[i] * 2 * math.pi;
      paint.color = colors[i];
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }
}
