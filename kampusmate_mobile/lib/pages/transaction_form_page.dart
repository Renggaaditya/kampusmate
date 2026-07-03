import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'category_form_page.dart';

class TransactionFormPage extends StatefulWidget {
  final Map<String, dynamic>? transaction;

  const TransactionFormPage({
    super.key,
    this.transaction,
  });

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _nominalController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingCategories = true;

  List<dynamic> _categories = [];

  String _selectedTipe = 'pengeluaran';
  int? _selectedKategoriId;
  DateTime _selectedDate = DateTime.now();

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  bool get _isEditMode => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final transaction = widget.transaction!;

      _selectedTipe = transaction['tipe']?.toString() ?? 'pengeluaran';
      _selectedKategoriId =
          int.tryParse(transaction['id_kategori']?.toString() ?? '');

      _nominalController.text = transaction['nominal']?.toString() ?? '';
      _catatanController.text = transaction['catatan']?.toString() ?? '';

      try {
        _selectedDate = DateTime.parse(transaction['tanggal'].toString());
      } catch (_) {
        _selectedDate = DateTime.now();
      }
    }

    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final result = await _authService.getKategoriKeuangan();

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];

      setState(() {
        if (data is List) {
          _categories = data;
        } else if (data is Map && data['data'] is List) {
          _categories = data['data'];
        } else {
          _categories = [];
        }

        final filtered = _filteredCategories;

        if (_selectedKategoriId == null && filtered.isNotEmpty) {
          _selectedKategoriId =
              int.tryParse(filtered.first['id_kategori'].toString());
        }

        _isLoadingCategories = false;
      });
    } else {
      setState(() {
        _isLoadingCategories = false;
      });

      _showMessage(result['message'] ?? 'Gagal memuat kategori.');
    }
  }

  List<dynamic> get _filteredCategories {
    return _categories.where((category) {
      final tipe = category['tipe']?.toString().toLowerCase();
      return tipe == _selectedTipe;
    }).toList();
  }

  String _formatDateForApi(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatDateForDisplay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  Future<void> _pickDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate == null) return;

    setState(() {
      _selectedDate = selectedDate;
    });
  }

  Future<void> _submitTransaction() async {
    final nominalText = _nominalController.text.trim();
    final catatan = _catatanController.text.trim();

    if (_selectedKategoriId == null) {
      _showMessage('Kategori wajib dipilih.');
      return;
    }

    if (nominalText.isEmpty) {
      _showMessage('Nominal wajib diisi.');
      return;
    }

    final nominal = double.tryParse(
      nominalText.replaceAll('.', '').replaceAll(',', '.'),
    );

    if (nominal == null || nominal <= 0) {
      _showMessage('Nominal tidak valid.');
      return;
    }

    if (catatan.isEmpty) {
      _showMessage('Catatan transaksi wajib diisi.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic> result;

    if (_isEditMode) {
      final idTransaksi =
          int.tryParse(widget.transaction?['id_transaksi']?.toString() ?? '');

      if (idTransaksi == null) {
        _showMessage('ID transaksi tidak ditemukan.');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      result = await _authService.updateTransaksiKeuangan(
        idTransaksi: idTransaksi,
        idKategori: _selectedKategoriId!,
        tipe: _selectedTipe,
        nominal: nominal,
        tanggal: _formatDateForApi(_selectedDate),
        catatan: catatan,
      );
    } else {
      result = await _authService.createTransaksiKeuangan(
        idKategori: _selectedKategoriId!,
        tipe: _selectedTipe,
        nominal: nominal,
        tanggal: _formatDateForApi(_selectedDate),
        catatan: catatan,
      );
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showMessage(
        result['message'] ??
            (_isEditMode
                ? 'Transaksi berhasil diperbarui.'
                : 'Transaksi berhasil ditambahkan.'),
      );

      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menyimpan transaksi.');
    }
  }

  void _changeTipe(String tipe) {
    setState(() {
      _selectedTipe = tipe;

      final filtered = _filteredCategories;

      if (filtered.isNotEmpty) {
        _selectedKategoriId =
            int.tryParse(filtered.first['id_kategori'].toString());
      } else {
        _selectedKategoriId = null;
      }
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditMode ? 'Edit Transaction' : 'Add Transaction';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: _isLoadingCategories
            ? Center(
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(title),
                    const SizedBox(height: 34),
                    const Text(
                      'Finance Record',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111111),
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Track your income and expenses.',
                      style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildTypeSelector(),
                    const SizedBox(height: 20),
                    _buildMainForm(),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitTransaction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditMode
                                    ? 'Update Transaction'
                                    : 'Save Transaction',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTopBar(String title) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context, false);
          },
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryColor,
            size: 24,
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _isLoading ? null : _submitTransaction,
          child: Text(
            'Save',
            style: TextStyle(
              fontSize: 15,
              color: primaryColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildTypeButton(
            label: 'Pengeluaran',
            value: 'pengeluaran',
            icon: Icons.arrow_upward_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTypeButton(
            label: 'Pemasukan',
            value: 'pemasukan',
            icon: Icons.arrow_downward_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildTypeButton({
    required String label,
    required String value,
    required IconData icon,
  }) {
    final isSelected = _selectedTipe == value;

    return GestureDetector(
      onTap: () => _changeTipe(value),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: isSelected ? Colors.white : const Color(0xFF111111),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _buildCategoryDropdown(),
          const SizedBox(height: 16),
          _buildTextInput(
            label: 'Nominal',
            hint: '50000',
            controller: _nominalController,
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
          ),
          _buildDateSelector(),
          const SizedBox(height: 16),
          _buildTextInput(
            label: 'Catatan',
            hint: 'Makan siang / uang bulanan',
            controller: _catatanController,
            icon: Icons.notes_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
  final categories = _filteredCategories;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Kategori',
        style: TextStyle(
          fontSize: 15,
          color: Color(0xFF555555),
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 8),

      Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: categories.isEmpty
            ? InkWell(
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryFormPage(
                        initialTipe: _selectedTipe,
                      ),
                    ),
                  );

                  if (result == true) {
                    await _loadCategories();
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Tambah kategori dulu',
                      style: TextStyle(
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
            : DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedKategoriId,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: categories.map((category) {
                    final id =
                        int.tryParse(category['id_kategori'].toString());

                    return DropdownMenuItem<int>(
                      value: id,
                      child: Text(
                        category['nama_kategori']?.toString() ?? 'Kategori',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedKategoriId = value;
                    });
                  },
                ),
              ),
      ),

      const SizedBox(height: 8),

      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryFormPage(
                  initialTipe: _selectedTipe,
                ),
              ),
            );

            if (result == true) {
              await _loadCategories();
            }
          },
          icon: Icon(
            Icons.add_rounded,
            color: primaryColor,
            size: 20,
          ),
          label: Text(
            'Tambah Kategori',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    ],
  );
}

  Widget _buildTextInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  icon,
                  color: primaryColor,
                ),
                hintText: hint,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 17,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tanggal',
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF555555),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickDate,
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_outlined,
                  color: primaryColor,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  _formatDateForDisplay(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}