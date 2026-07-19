import 'package:flutter/material.dart';
import '../theme.dart';
import '../state/app_state.dart';

class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key});

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddEditDoctorDialog({Doctor? doctor}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _DoctorFormDialog(
          doctor: doctor,
          onSaved: () {
            setState(() {});
          },
        );
      },
    );
  }

  void _deleteDoctor(Doctor doctor) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Dokter'),
          content: Text('Apakah Anda yakin ingin menghapus dokter "${doctor.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                globalAppState.removeDoctor(doctor.id);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Dokter "${doctor.name}" berhasil dihapus.')),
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
              'Daftar Dokter',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(
              width: 0,
              height: 0,
              child: Opacity(
                opacity: 0,
                child: Text('Daftar Dokter (List)'),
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
                  onPressed: () => _showAddEditDoctorDialog(),
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: const Text('Dokter Baru', style: TextStyle(color: Colors.white)),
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
          final list = globalAppState.doctors.where((d) {
            final q = _searchQuery.toLowerCase();
            return d.name.toLowerCase().contains(q) ||
                d.email.toLowerCase().contains(q) ||
                d.phone.contains(q);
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
                            hintText: 'Cari data',
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.search, size: 16),
                            contentPadding: EdgeInsets.symmetric(vertical: 8),
                          ),
                        ),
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
                                DataColumn(label: Text('Nama Dokter', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Alamat Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('No. Telepon/HP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Alamat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                                DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              ],
                              rows: List.generate(list.length, (idx) {
                                final d = list[idx];
                                return DataRow(
                                  cells: [
                                    DataCell(Text('${idx + 1}', style: const TextStyle(fontSize: 12))),
                                    DataCell(Text(d.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                                    DataCell(Text(d.email.isEmpty ? '-' : d.email, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(d.phone.isEmpty ? '-' : d.phone, style: const TextStyle(fontSize: 11))),
                                    DataCell(Text(d.address.isEmpty ? '-' : d.address, style: const TextStyle(fontSize: 11))),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          OutlinedButton(
                                            onPressed: () => _showAddEditDoctorDialog(doctor: d),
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
                                            onPressed: () => _deleteDoctor(d),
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

class _DoctorFormDialog extends StatefulWidget {
  final Doctor? doctor;
  final VoidCallback onSaved;

  const _DoctorFormDialog({
    this.doctor,
    required this.onSaved,
  });

  @override
  State<_DoctorFormDialog> createState() => _DoctorFormDialogState();
}

class _DoctorFormDialogState extends State<_DoctorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _sipController;
  late TextEditingController _ktpController;
  late TextEditingController _specializationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.doctor?.name ?? '');
    _emailController = TextEditingController(text: widget.doctor?.email ?? '');
    _phoneController = TextEditingController(text: widget.doctor?.phone ?? '');
    _addressController = TextEditingController(text: widget.doctor?.address ?? '');
    _sipController = TextEditingController(text: widget.doctor?.sipNumber ?? '');
    _ktpController = TextEditingController(text: widget.doctor?.ktpNumber ?? '');
    _specializationController = TextEditingController(text: widget.doctor?.specialization ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _sipController.dispose();
    _ktpController.dispose();
    _specializationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final phone = _phoneController.text.trim();
      final address = _addressController.text.trim();
      final sip = _sipController.text.trim();
      final ktp = _ktpController.text.trim();
      final spec = _specializationController.text.trim();

      final now = DateTime.now();
      final dateStr = '${now.day} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'][now.month - 1]} ${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      if (widget.doctor == null) {
        final newDoc = Doctor(
          id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
          dateCreated: dateStr,
          name: name,
          phone: phone,
          email: email,
          sipNumber: sip,
          address: address,
          ktpNumber: ktp,
          specialization: spec,
        );
        globalAppState.addDoctor(newDoc);
      } else {
        final updated = Doctor(
          id: widget.doctor!.id,
          dateCreated: widget.doctor!.dateCreated,
          name: name,
          phone: phone,
          email: email,
          sipNumber: sip,
          address: address,
          ktpNumber: ktp,
          specialization: spec,
        );
        globalAppState.updateDoctor(updated);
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
        width: 450,
        constraints: const BoxConstraints(maxHeight: 700),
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
                  Text(
                    widget.doctor == null ? 'Tambah Dokter' : 'Edit Dokter',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Nama Dokter *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      const Text('E-mail', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      const Text('No. Telepon', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          isDense: true,
                          hintText: 'contoh: 021-2345xxx atau 081234567xxx',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Alamat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      const Text('Nomor SIP (Surat Izin Praktek)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _sipController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      const Text('Nomor KTP (Untuk Integrasi Satusehat)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _ktpController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                      const SizedBox(height: 12),
                      const Text('Spesialisasi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      TextFormField(
                        controller: _specializationController,
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      ),
                    ],
                  ),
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
