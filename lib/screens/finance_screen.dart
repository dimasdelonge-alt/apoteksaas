import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class FinanceScreen extends StatefulWidget {
  final int initialTab;
  const FinanceScreen({super.key, this.initialTab = 0});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void didUpdateWidget(covariant FinanceScreen oldWidget) {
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

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AddCashTransactionDialog(
        onSaved: () {
          setState(() {});
        },
      ),
    );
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
              'Modul Keuangan Apotek',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: _showAddTransactionDialog,
                  icon: const Icon(Icons.add_box, size: 16, color: Colors.white),
                  label: const Text('Catat Kas Masuk/Keluar', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Kas & Bank'),
                Tab(text: 'Jurnal Transaksi'),
                Tab(text: 'Laporan Laba Rugi'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildKasBankTab(),
              _buildJurnalTab(),
              _buildLabaRugiTab(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKasBankTab() {
    final accounts = globalAppState.cashAccounts;
    final transactions = globalAppState.cashTransactions;

    final totalBalance = accounts.fold<double>(0, (sum, a) => sum + a.balance);
    final totalInflow = transactions.where((tx) => tx.type == 'Masuk').fold<double>(0, (sum, tx) => sum + tx.amount);
    final totalOutflow = transactions.where((tx) => tx.type == 'Keluar').fold<double>(0, (sum, tx) => sum + tx.amount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row of Summary Widgets
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'TOTAL SALDO KAS & BANK',
                  'Rp ${totalBalance.toStringAsFixed(0)}',
                  Icons.account_balance_wallet,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'TOTAL KAS MASUK',
                  'Rp ${totalInflow.toStringAsFixed(0)}',
                  Icons.arrow_downward,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'TOTAL KAS KELUAR',
                  'Rp ${totalOutflow.toStringAsFixed(0)}',
                  Icons.arrow_upward,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Accounts Grid Header
          const Text(
            'Daftar Rekening & Buku Kas',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),

          // Accounts Cards Row
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
            ),
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final acc = accounts[index];
              return Card(
                color: Colors.white,
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(acc.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${acc.balance.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 4),
                          const Text('Aktif & Sinkron', style: TextStyle(fontSize: 9, color: Colors.grey)),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: Colors.white,
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJurnalTab() {
    final transactions = globalAppState.cashTransactions;

    if (transactions.isEmpty) {
      return const Center(
        child: Text('Belum ada riwayat transaksi jurnal kas.', style: TextStyle(color: Colors.grey)),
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
                DataColumn(label: Text('Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Akun Kas / Bank', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Tipe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Jumlah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                DataColumn(label: Text('Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
              ],
              rows: List.generate(transactions.length, (idx) {
                final tx = transactions[idx];
                final isInflow = tx.type == 'Masuk';
                return DataRow(
                  cells: [
                    DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                    DataCell(Text(tx.dateCreated, style: const TextStyle(fontSize: 11))),
                    DataCell(Text(tx.accountName, style: const TextStyle(fontSize: 11))),
                    DataCell(Text(tx.category, style: const TextStyle(fontSize: 11))),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isInflow ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tx.type.toUpperCase(),
                          style: TextStyle(
                            color: isInflow ? Colors.green[800] : Colors.red[800],
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        'Rp ${tx.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isInflow ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ),
                    DataCell(Text(tx.note.isEmpty ? '-' : tx.note, style: const TextStyle(fontSize: 11))),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabaRugiTab() {
    // Dynamic financial logic
    final transactions = globalAppState.cashTransactions;
    final receipts = globalAppState.transactionHistory;

    // 1. Revenue: total cashier sales
    final double salesRevenue = receipts.fold<double>(0, (sum, r) => sum + r.total);

    // 2. Cost of Goods Sold (HPP): HPP of all items sold
    // We compute this from receipts.
    // Each receipt has items list.
    // But since ReceiptItem has product, we can multiply item.purchasePrice * item.quantity.
    // Let's compute it.
    double totalHpp = 0.0;
    for (var r in receipts) {
      for (var item in r.items) {
        totalHpp += item.product.purchasePrice * item.quantity;
      }
    }

    // 3. Gross Profit
    final double grossProfit = salesRevenue - totalHpp;

    // 4. Expenses: operational expenses from cashTransactions (where type == 'Keluar')
    final double operationalExpenses = transactions
        .where((tx) => tx.type == 'Keluar')
        .fold<double>(0, (sum, tx) => sum + tx.amount);

    // 5. Net Profit
    final double netProfit = grossProfit - operationalExpenses;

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
                      'LAPORAN LABA RUGI APOTEK',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                    ),
                  ),
                  const Center(
                    child: Text(
                      'Periode Berjalan (Real-time)',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(thickness: 1.5),
                  const SizedBox(height: 16),

                  // Income Section
                  const Text('PENDAPATAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueAccent)),
                  const SizedBox(height: 8),
                  _buildReportLine('Pendapatan Penjualan Obat & Alkes', salesRevenue),
                  const SizedBox(height: 8),
                  _buildReportLine('Total Pendapatan Bersih', salesRevenue, isTotal: true),
                  const SizedBox(height: 16),

                  // COGS Section
                  const Text('HARGA POKOK PENJUALAN (HPP)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange)),
                  const SizedBox(height: 8),
                  _buildReportLine('HPP Obat Terjual', totalHpp),
                  const SizedBox(height: 8),
                  _buildReportLine('Total Beban HPP', totalHpp, isTotal: true),
                  const SizedBox(height: 16),

                  // Gross Profit Section
                  _buildReportLine('LABA KOTOR', grossProfit, isHeader: true),
                  const SizedBox(height: 20),

                  // Operating Expense Section
                  const Text('PENGELUARAN OPERASIONAL & BIAYA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.redAccent)),
                  const SizedBox(height: 8),

                  // Dynamic expenses categories
                  ..._buildGroupedExpenses(transactions),

                  const SizedBox(height: 8),
                  _buildReportLine('Total Biaya Operasional', operationalExpenses, isTotal: true),
                  const SizedBox(height: 20),

                  // Net Profit Section
                  const Divider(thickness: 2),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'LABA (RUGI) BERSIH',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      Text(
                        'Rp ${netProfit.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: netProfit >= 0 ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildGroupedExpenses(List<CashTransaction> transactions) {
    final expTransactions = transactions.where((tx) => tx.type == 'Keluar').toList();
    if (expTransactions.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Belum ada biaya operasional tercatat', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey)),
              Text('Rp 0', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        )
      ];
    }

    final Map<String, double> categories = {};
    for (var tx in expTransactions) {
      categories[tx.category] = (categories[tx.category] ?? 0.0) + tx.amount;
    }

    return categories.entries.map((e) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(e.key, style: const TextStyle(fontSize: 11, color: Colors.black87)),
            Text('Rp ${e.value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: Colors.black87)),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildReportLine(String label, double value, {bool isTotal = false, bool isHeader = false}) {
    final style = TextStyle(
      fontSize: isHeader ? 13 : 11,
      fontWeight: (isTotal || isHeader) ? FontWeight.bold : FontWeight.normal,
      color: isHeader ? Colors.black87 : (isTotal ? Colors.black87 : Colors.black54),
    );

    return Container(
      decoration: BoxDecoration(
        border: isTotal ? Border(top: BorderSide(color: Colors.grey[300]!, width: 1)) : null,
      ),
      padding: EdgeInsets.symmetric(vertical: isTotal ? 6 : 4),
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

class _AddCashTransactionDialog extends StatefulWidget {
  final VoidCallback onSaved;
  const _AddCashTransactionDialog({required this.onSaved});

  @override
  State<_AddCashTransactionDialog> createState() => _AddCashTransactionDialogState();
}

class _AddCashTransactionDialogState extends State<_AddCashTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  CashAccount? _selectedAccount;
  String _selectedType = 'Keluar'; // Masuk, Keluar
  String _selectedCategory = 'Biaya Listrik & Air';
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  final List<String> _incomeCategories = ['Penerimaan Lain', 'Investasi Modal', 'Kelebihan Kas'];
  final List<String> _expenseCategories = ['Biaya Listrik & Air', 'Biaya ATK', 'Biaya Sewa', 'Gaji Karyawan', 'Biaya Keamanan', 'Biaya Lainnya'];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    if (globalAppState.cashAccounts.isNotEmpty) {
      _selectedAccount = globalAppState.cashAccounts.first;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _selectedAccount != null) {
      final amount = double.parse(_amountController.text.trim());
      
      if (_selectedType == 'Keluar' && amount > _selectedAccount!.balance) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saldo ${_selectedAccount!.name} tidak cukup! Saldo saat ini: Rp ${_selectedAccount!.balance.toStringAsFixed(0)}'), backgroundColor: Colors.red),
        );
        return;
      }

      final now = DateTime.now();
      final dateStr = '${now.day.toString().padLeft(2, '0')} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final tx = CashTransaction(
        id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
        dateCreated: dateStr,
        accountId: _selectedAccount!.id,
        accountName: _selectedAccount!.name,
        type: _selectedType,
        category: _selectedCategory,
        amount: amount,
        note: _noteController.text.trim(),
      );

      globalAppState.addCashTransaction(tx);
      widget.onSaved();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaksi kas sebesar Rp ${amount.toStringAsFixed(0)} berhasil dicatat.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentCategories = _selectedType == 'Masuk' ? _incomeCategories : _expenseCategories;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E88E5),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Catat Transaksi Kas & Bank',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 18),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pilih Rekening / Buku Kas *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<CashAccount>(
                      value: _selectedAccount,
                      isExpanded: true,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      items: globalAppState.cashAccounts.map((a) {
                        return DropdownMenuItem(value: a, child: Text('${a.name} (Saldo: Rp ${a.balance.toStringAsFixed(0)})', style: const TextStyle(fontSize: 12)));
                      }).toList(),
                      onChanged: (acc) {
                        if (acc != null) {
                          setState(() {
                            _selectedAccount = acc;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Jenis Transaksi *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedType,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: const [
                                  DropdownMenuItem(value: 'Keluar', child: Text('Uang Keluar / Beban (-)', style: TextStyle(fontSize: 12, color: Colors.red))),
                                  DropdownMenuItem(value: 'Masuk', child: Text('Uang Masuk / Inflow (+)', style: TextStyle(fontSize: 12, color: Colors.green))),
                                ],
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _selectedType = v;
                                      _selectedCategory = v == 'Masuk' ? _incomeCategories.first : _expenseCategories.first;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kategori *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              DropdownButtonFormField<String>(
                                value: _selectedCategory,
                                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                items: currentCategories.map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12)));
                                }).toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _selectedCategory = v;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Nominal Jumlah (Rupiah) *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, prefixText: 'Rp '),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                        final numVal = double.tryParse(v);
                        if (numVal == null || numVal <= 0) return 'Harus angka positif';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Catatan Keterangan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true, hintText: 'Contoh: Bayar air PAM bulan Juni'),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: Colors.grey[50],
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[600],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
