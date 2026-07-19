import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class ExaminationItemScreen extends StatefulWidget {
  const ExaminationItemScreen({super.key});

  @override
  State<ExaminationItemScreen> createState() => _ExaminationItemScreenState();
}

class _ExaminationItemScreenState extends State<ExaminationItemScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final valueController = TextEditingController(); // For range/numeric values
    final unitController = TextEditingController();
    String selectedRefType = 'Berdasarkan Label';

    // List of label rows
    final List<Map<String, String>> labelRows = [
      {'label': '', 'status': 'Normal'}
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Container(
                width: 480,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Examination Item',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.close, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Form Body
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Kode *',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: codeController,
                                decoration: const InputDecoration(
                                  hintText: 'Masukkan kode',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) return 'Kode wajib diisi';
                                  if (globalAppState.examinationItems.any((e) => e.code.toLowerCase() == val.trim().toLowerCase())) {
                                    return 'Kode sudah terdaftar';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),

                              const Text(
                                'Nama *',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: nameController,
                                decoration: const InputDecoration(
                                  hintText: 'Masukkan nama',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama wajib diisi' : null,
                              ),
                              const SizedBox(height: 12),

                              const Text(
                                'Tipe Referensi *',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: selectedRefType,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'Berdasarkan Label', child: Text('Berdasarkan Label')),
                                  DropdownMenuItem(value: 'Berdasarkan Nilai', child: Text('Berdasarkan Nilai')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setDialogState(() {
                                      selectedRefType = val;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),

                              // Dynamic section based on selectedRefType
                              if (selectedRefType == 'Berdasarkan Label') ...[
                                ...List.generate(labelRows.length, (index) {
                                  final row = labelRows[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            decoration: const InputDecoration(
                                              hintText: 'Masukkan label',
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            onChanged: (val) => row['label'] = val,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: DropdownButtonFormField<String>(
                                            value: row['status'],
                                            decoration: const InputDecoration(
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            items: const [
                                              DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                                              DropdownMenuItem(value: 'Positif', child: Text('Positif')),
                                              DropdownMenuItem(value: 'Negatif', child: Text('Negatif')),
                                              DropdownMenuItem(value: 'Tidak Normal', child: Text('Tidak Normal')),
                                            ],
                                            onChanged: (val) {
                                              if (val != null) row['status'] = val;
                                            },
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                          onPressed: () {
                                            if (labelRows.length > 1) {
                                              setDialogState(() {
                                                labelRows.removeAt(index);
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setDialogState(() {
                                      labelRows.add({'label': '', 'status': 'Normal'});
                                    });
                                  },
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Tambah Label Baru'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.cyan[600],
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ] else ...[
                                const Text(
                                  'Nilai Referensi *',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: valueController,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: 70 - 140',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  validator: (val) => (selectedRefType == 'Berdasarkan Nilai' && (val == null || val.trim().isEmpty)) ? 'Nilai referensi wajib diisi' : null,
                                ),
                                const SizedBox(height: 12),

                                const Text(
                                  'Satuan Unit',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: unitController,
                                  decoration: const InputDecoration(
                                    hintText: 'Contoh: mg/dL, g/dL',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Footer Actions
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                String refVal = '';
                                if (selectedRefType == 'Berdasarkan Label') {
                                  refVal = labelRows
                                      .where((r) => r['label']!.trim().isNotEmpty)
                                      .map((r) => '${r['label']} (${r['status']})')
                                      .join(' / ');
                                  if (refVal.isEmpty) refVal = 'Normal';
                                } else {
                                  refVal = valueController.text.trim();
                                }

                                final newItem = ExaminationItem(
                                  code: codeController.text.trim().toUpperCase(),
                                  name: nameController.text.trim(),
                                  referenceType: selectedRefType,
                                  referenceValue: refVal,
                                  unit: selectedRefType == 'Berdasarkan Nilai' ? unitController.text.trim() : '',
                                  lastUpdated: DateTime.now().toString().substring(0, 16),
                                );

                                globalAppState.addExaminationItem(newItem);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Item pemeriksaan "${newItem.name}" berhasil ditambahkan!'),
                                    backgroundColor: AppColors.accent,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal[600],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text('Simpan'),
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
        final filteredItems = globalAppState.examinationItems.where((e) {
          final query = _searchQuery.toLowerCase();
          return e.name.toLowerCase().contains(query) || e.code.toLowerCase().contains(query);
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            title: const Text(
              'Master Item Pemeriksaan',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ElevatedButton.icon(
                  onPressed: _showAddDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Item Pemeriksaan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Input Card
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
                      hintText: 'Cari data...',
                      border: InputBorder.none,
                      icon: Icon(Icons.search, color: AppColors.textSecondary),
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
                      child: filteredItems.isEmpty
                          ? const Center(
                              child: Text(
                                'Data tidak ditemukan',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            )
                          : Column(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.vertical,
                                    child: Container(
                                      width: double.infinity,
                                      child: DataTable(
                                        headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                                        columns: const [
                                          DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Kode', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Nama', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Nilai Referensi', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Satuan Unit', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Terakhir diperbarui', style: TextStyle(fontWeight: FontWeight.bold))),
                                          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                                        ],
                                        rows: List<DataRow>.generate(filteredItems.length, (index) {
                                          final item = filteredItems[index];
                                          return DataRow(
                                            cells: [
                                              DataCell(Text('${index + 1}')),
                                              DataCell(Text(item.code, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                                              DataCell(Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                                              DataCell(Text(item.referenceValue)),
                                              DataCell(Text(item.unit.isEmpty ? '-' : item.unit)),
                                              DataCell(Text(item.lastUpdated)),
                                              DataCell(
                                                Row(
                                                  children: [
                                                    OutlinedButton(
                                                      onPressed: () {},
                                                      style: OutlinedButton.styleFrom(
                                                        side: const BorderSide(color: AppColors.primary),
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                        minimumSize: Size.zero,
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                      ),
                                                      child: const Text('Edit', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    IconButton(
                                                      onPressed: () {
                                                        showDialog(
                                                          context: context,
                                                          builder: (context) {
                                                            return AlertDialog(
                                                              title: const Text('Hapus Item Pemeriksaan'),
                                                              content: Text('Apakah Anda yakin ingin menghapus "${item.name}"?'),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed: () => Navigator.pop(context),
                                                                  child: const Text('Batal'),
                                                                ),
                                                                ElevatedButton(
                                                                  onPressed: () {
                                                                    globalAppState.removeExaminationItem(item.code);
                                                                    Navigator.pop(context);
                                                                  },
                                                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                                  child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                                                                ),
                                                              ],
                                                            );
                                                          },
                                                        );
                                                      },
                                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                                      padding: EdgeInsets.zero,
                                                      constraints: const BoxConstraints(),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Bottom Panel: "Item Pemeriksaan"
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Item Pemeriksaan',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Jumlah Item', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          Text(
                            ': ${globalAppState.examinationItems.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
      },
    );
  }
}
