import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditCustomerDialog({Customer? customer}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _CustomerFormDialog(
          customer: customer,
          onSaved: () {
            setState(() {});
          },
        );
      },
    );
  }

  void _deleteCustomer(Customer customer) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pelanggan'),
          content: Text('Apakah Anda yakin ingin menghapus pelanggan "${customer.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                globalAppState.removeCustomer(customer.id);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Pelanggan "${customer.name}" berhasil dihapus.')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Row(
          children: [
            Text(
              'Daftar Pelanggan',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(
              width: 0,
              height: 0,
              child: Opacity(
                opacity: 0,
                child: Text('Daftar Pelanggan (List)'),
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, size: 16, color: Colors.teal),
                  label: const Text('Import', style: TextStyle(color: Colors.teal)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.teal),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => _showAddEditCustomerDialog(),
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Pelanggan Baru', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: globalAppState,
        builder: (context, _) {
          final list = globalAppState.customers.where((c) {
            final q = _searchQuery.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                c.code.toLowerCase().contains(q) ||
                c.emrNumber.toLowerCase().contains(q) ||
                c.phone.contains(q);
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search & Filter Bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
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
                            hintText: 'Cari data...',
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.search, size: 16),
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Date created picker placeholder
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                          SizedBox(width: 6),
                          Text('Tanggal Dibuat', style: TextStyle(fontSize: 11, color: Colors.black54)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_drop_down, size: 14, color: Colors.grey),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.filter_alt_outlined, size: 14, color: Colors.grey),
                          SizedBox(width: 4),
                          Text('Filter (0)', style: TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),

              // Table Area
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: list.isEmpty
                      ? const Center(
                          child: Text('Data tidak ditemukan', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(Colors.grey[50]),
                              columnSpacing: 24,
                              columns: const [
                                DataColumn(label: Text('No.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Tanggal Dibuat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Nama Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('No. Rekam Medis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Kode Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('No. Telepon/HP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Tgl. Lahir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Alamat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Pekerjaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Asal Instansi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              ],
                              rows: List.generate(list.length, (idx) {
                                final c = list[idx];
                                return DataRow(
                                  cells: [
                                    DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                    DataCell(Text(c.dateCreated, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                                    DataCell(Text(c.emrNumber, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.code, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.phone.isEmpty ? '-' : c.phone, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.birthDate.isEmpty ? '-' : c.birthDate, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.address.isEmpty ? '-' : c.address, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.category, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.occupation.isEmpty ? '-' : c.occupation, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(c.institution.isEmpty ? '-' : c.institution, style: const TextStyle(fontSize: 11))),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          OutlinedButton(
                                            onPressed: () => _showAddEditCustomerDialog(customer: c),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              side: BorderSide(color: Colors.blue[300]!),
                                              minimumSize: Size.zero,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                            ),
                                            child: Text('Edit', style: TextStyle(fontSize: 10, color: Colors.blue[700])),
                                          ),
                                          const SizedBox(width: 6),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            onPressed: () => _deleteCustomer(c),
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CustomerFormDialog extends StatefulWidget {
  final Customer? customer;
  final VoidCallback onSaved;

  const _CustomerFormDialog({
    this.customer,
    required this.onSaved,
  });

  @override
  State<_CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<_CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _phoneController;
  late TextEditingController _nameController;
  late TextEditingController _emrController;
  late TextEditingController _codeController;
  late TextEditingController _emailController;
  late TextEditingController _nikController;
  late TextEditingController _birthPlaceController;
  late TextEditingController _birthDateController;
  late TextEditingController _addressController;
  late TextEditingController _occupationController;
  late TextEditingController _institutionController;
  late TextEditingController _insuranceNameController;
  late TextEditingController _insuranceNumController;

  String? _selectedProvince;
  String? _selectedGender;
  String _selectedCategory = 'Tidak Terkategori';
  bool _isMitra = false;

  final List<String> _provinces = ['Aceh', 'Sumatera Utara', 'Sumatera Barat', 'Riau', 'Jambi', 'Sumatera Selatan', 'Bengkulu', 'Lampung', 'Kepulauan Bangka Belitung', 'Kepulauan Riau', 'DKI Jakarta', 'Jawa Barat', 'Jawa Tengah', 'DI Yogyakarta', 'Jawa Timur', 'Banten', 'Bali', 'Nusa Tenggara Barat', 'Nusa Tenggara Timur', 'Kalimantan Barat', 'Kalimantan Tengah', 'Kalimantan Selatan', 'Kalimantan Timur', 'Kalimantan Utara', 'Sulawesi Utara', 'Sulawesi Tengah', 'Sulawesi Selatan', 'Sulawesi Tenggara', 'Gorontalo', 'Sulawesi Barat', 'Maluku', 'Maluku Utara', 'Papua', 'Papua Barat'];
  final List<String> _genders = ['Laki-laki', 'Perempuan'];
  final List<String> _categories = ['Tidak Terkategori', 'Umum', 'Member', 'Reseller'];

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _nameController = TextEditingController(text: c?.name ?? '');
    _emrController = TextEditingController(text: c?.emrNumber ?? '');
    _codeController = TextEditingController(text: c?.code ?? '');
    _emailController = TextEditingController(text: c?.email ?? '');
    _nikController = TextEditingController(text: c?.nik ?? '');
    _birthPlaceController = TextEditingController(text: c?.birthPlace ?? '');
    _birthDateController = TextEditingController(text: c?.birthDate ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
    _occupationController = TextEditingController(text: c?.occupation ?? '');
    _institutionController = TextEditingController(text: c?.institution ?? '');
    _insuranceNameController = TextEditingController(text: c?.insuranceName ?? '');
    _insuranceNumController = TextEditingController(text: c?.insuranceNumber ?? '');

    _selectedProvince = _provinces.contains(c?.province) ? c?.province : null;
    _selectedGender = _genders.contains(c?.gender) ? c?.gender : null;
    _selectedCategory = (c != null && _categories.contains(c.category)) ? c.category : 'Tidak Terkategori';
    _isMitra = c?.isMitra ?? false;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _emrController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _nikController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _occupationController.dispose();
    _institutionController.dispose();
    _insuranceNameController.dispose();
    _insuranceNumController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      final emr = _emrController.text.trim().isEmpty
          ? 'EMR${(globalAppState.customers.length + 150).toString().padLeft(6, '0')}'
          : _emrController.text.trim();
      final code = _codeController.text.trim().isEmpty
          ? 'CUS${(globalAppState.customers.length + 150).toString().padLeft(6, '0')}'
          : _codeController.text.trim();

      final now = DateTime.now();
      final dateStr = '${now.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      if (widget.customer == null) {
        // Create new
        final newCustomer = Customer(
          id: 'cust-${DateTime.now().millisecondsSinceEpoch}',
          dateCreated: dateStr,
          name: name,
          emrNumber: emr,
          code: code,
          phone: phone,
          email: _emailController.text.trim(),
          nik: _nikController.text.trim(),
          birthPlace: _birthPlaceController.text.trim(),
          birthDate: _birthDateController.text.trim(),
          province: _selectedProvince ?? '',
          address: _addressController.text.trim(),
          gender: _selectedGender ?? '',
          occupation: _occupationController.text.trim(),
          institution: _institutionController.text.trim(),
          category: _selectedCategory,
          isMitra: _isMitra,
          insuranceName: _insuranceNameController.text.trim(),
          insuranceNumber: _insuranceNumController.text.trim(),
        );
        globalAppState.addCustomer(newCustomer);
      } else {
        // Edit existing
        final updated = Customer(
          id: widget.customer!.id,
          dateCreated: widget.customer!.dateCreated,
          name: name,
          emrNumber: emr,
          code: code,
          phone: phone,
          email: _emailController.text.trim(),
          nik: _nikController.text.trim(),
          birthPlace: _birthPlaceController.text.trim(),
          birthDate: _birthDateController.text.trim(),
          province: _selectedProvince ?? '',
          address: _addressController.text.trim(),
          gender: _selectedGender ?? '',
          occupation: _occupationController.text.trim(),
          institution: _institutionController.text.trim(),
          category: _selectedCategory,
          isMitra: _isMitra,
          insuranceName: _insuranceNameController.text.trim(),
          insuranceNumber: _insuranceNumController.text.trim(),
        );
        globalAppState.updateCustomer(updated);
      }

      widget.onSaved();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Blue Header bar with title and 'X' close button
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E88E5),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.customer == null ? 'Tambah Pelanggan' : 'Edit Pelanggan',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Scrollable Form Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        controller: _phoneController,
                        label: 'No. Telepon',
                        hint: 'contoh: 021-2345xxx atau 081234567xxx',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _nameController,
                        label: 'Nama Pelanggan *',
                        isRequired: true,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _emrController,
                        label: 'No. Rekam Medis',
                        hint: 'Kosongkan untuk Otomatis',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _codeController,
                        label: 'Kode Pelanggan',
                        hint: 'Kosongkan untuk Otomatis',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _emailController,
                        label: 'E-mail',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _nikController,
                        label: 'Nomor Induk Kependudukan',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _birthPlaceController,
                        label: 'Tempat Lahir',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _birthDateController,
                        label: 'Tanggal Lahir (contoh: 15/06/2000)',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_today, size: 16),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              final d = date.day.toString().padLeft(2, '0');
                              final m = date.month.toString().padLeft(2, '0');
                              _birthDateController.text = '$d/$m/${date.year}';
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownField(
                        value: _selectedProvince,
                        label: 'Provinsi',
                        hint: 'Pilih Provinsi',
                        items: _provinces,
                        onChanged: (v) => setState(() => _selectedProvince = v),
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _addressController,
                        label: 'Alamat',
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownField(
                        value: _selectedGender,
                        label: 'Jenis Kelamin',
                        hint: 'Pilih jenis kelamin',
                        items: _genders,
                        onChanged: (v) => setState(() => _selectedGender = v),
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _occupationController,
                        label: 'Pekerjaan',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _institutionController,
                        label: 'Asal Instansi',
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownField(
                        value: _selectedCategory,
                        label: 'Kategori Pelanggan (untuk harga alternatif)',
                        hint: 'Tidak Terkategori',
                        items: _categories,
                        onChanged: (v) => setState(() => _selectedCategory = v ?? 'Tidak Terkategori'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: _isMitra,
                            onChanged: (v) => setState(() => _isMitra = v ?? false),
                          ),
                          const Expanded(
                            child: Text(
                              'Pelanggan ini adalah mitra',
                              style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _insuranceNameController,
                        label: 'Asuransi',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _insuranceNumController,
                        label: 'Nomor Asuransi',
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Sticky Bottom buttons bar
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[200]!)),
              ),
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
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool isRequired = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
            border: const OutlineInputBorder(),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            suffixIcon: suffixIcon,
          ),
          style: const TextStyle(fontSize: 12),
          validator: isRequired
              ? (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Kolom ini wajib diisi';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String label,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: value,
          hint: Text(hint, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          style: const TextStyle(fontSize: 12, color: Colors.black),
          items: items.map((val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text(val, style: const TextStyle(fontSize: 12)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
