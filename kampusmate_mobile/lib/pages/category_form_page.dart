import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class CategoryFormPage extends StatefulWidget {
  final String initialTipe;

  const CategoryFormPage({
    super.key,
    this.initialTipe = 'pengeluaran',
  });

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _namaKategoriController =
      TextEditingController();

  bool _isLoading = false;
  late String _selectedTipe;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);

  @override
  void initState() {
    super.initState();
    _selectedTipe = widget.initialTipe;
  }

  Future<void> _saveCategory() async {
    final namaKategori = _namaKategoriController.text.trim();

    if (namaKategori.isEmpty) {
      _showMessage('Nama kategori wajib diisi.');
      return;
    }

    if (namaKategori.length < 3) {
      _showMessage('Nama kategori minimal 3 karakter.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await _authService.createKategoriKeuangan(
      namaKategori: namaKategori,
      tipe: _selectedTipe,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showMessage(result['message'] ?? 'Kategori berhasil ditambahkan.');
      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menambahkan kategori.');
    }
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
    _namaKategoriController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 34),
              const Text(
                'Add Category',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create a category for income or expense.',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 32),
              _buildTypeSelector(),
              const SizedBox(height: 22),
              _buildFormCard(),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveCategory,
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
                      : const Text(
                          'Save Category',
                          style: TextStyle(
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

  Widget _buildTopBar() {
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
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _isLoading ? null : _saveCategory,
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
      onTap: () {
        setState(() {
          _selectedTipe = value;
        });
      },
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

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nama Kategori',
            style: TextStyle(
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
              controller: _namaKategoriController,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.category_outlined,
                  color: primaryColor,
                ),
                hintText: _selectedTipe == 'pengeluaran'
                    ? 'Contoh: Makan, Transport, Kuota'
                    : 'Contoh: Uang Bulanan, Beasiswa',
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
}