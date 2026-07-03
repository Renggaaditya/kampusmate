import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class BudgetFormPage extends StatefulWidget {
  final Map<String, dynamic>? budgetData;

  const BudgetFormPage({
    super.key,
    this.budgetData,
  });

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _nominalController = TextEditingController();

  bool _isLoading = false;

  late int _selectedMonth;
  late int _selectedYear;
  int? _idAnggaran;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);

  final List<Map<String, dynamic>> _months = const [
    {'value': 1, 'label': 'Januari'},
    {'value': 2, 'label': 'Februari'},
    {'value': 3, 'label': 'Maret'},
    {'value': 4, 'label': 'April'},
    {'value': 5, 'label': 'Mei'},
    {'value': 6, 'label': 'Juni'},
    {'value': 7, 'label': 'Juli'},
    {'value': 8, 'label': 'Agustus'},
    {'value': 9, 'label': 'September'},
    {'value': 10, 'label': 'Oktober'},
    {'value': 11, 'label': 'November'},
    {'value': 12, 'label': 'Desember'},
  ];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _idAnggaran = int.tryParse(
      widget.budgetData?['id_anggaran']?.toString() ??
          widget.budgetData?['id']?.toString() ??
          '',
    );

    _selectedMonth = int.tryParse(
          widget.budgetData?['bulan']?.toString() ?? '',
        ) ??
        now.month;

    _selectedYear = int.tryParse(
          widget.budgetData?['tahun']?.toString() ?? '',
        ) ??
        now.year;

    final currentBudget = widget.budgetData?['nominal_anggaran'] ??
        widget.budgetData?['anggaran'] ??
        widget.budgetData?['total_anggaran'];

    if (currentBudget != null && currentBudget.toString() != '0') {
      _nominalController.text = currentBudget.toString();
    }
  }

  String _formatMonthName(int month) {
    final selected = _months.firstWhere(
      (item) => item['value'] == month,
      orElse: () => {'value': month, 'label': 'Bulan'},
    );

    return selected['label'].toString();
  }

  Future<void> _saveBudget() async {
    final nominalText = _nominalController.text.trim();

    if (nominalText.isEmpty) {
      _showMessage('Nominal anggaran wajib diisi.');
      return;
    }

    final nominal = double.tryParse(
      nominalText.replaceAll('.', '').replaceAll(',', '.'),
    );

    if (nominal == null || nominal <= 0) {
      _showMessage('Nominal anggaran tidak valid.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic> result;

    if (_idAnggaran != null) {
      result = await _authService.updateAnggaranBulanan(
        idAnggaran: _idAnggaran!,
        bulan: _selectedMonth,
        tahun: _selectedYear,
        nominalAnggaran: nominal,
      );
    } else {
      result = await _authService.createAnggaranBulanan(
        bulan: _selectedMonth,
        tahun: _selectedYear,
        nominalAnggaran: nominal,
      );
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showMessage(
        result['message'] ??
            (_idAnggaran != null
                ? 'Anggaran berhasil diperbarui.'
                : 'Anggaran berhasil disimpan.'),
      );

      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menyimpan anggaran.');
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
    _nominalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final years = List.generate(
      11,
      (index) => DateTime.now().year - 5 + index,
    );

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
              Text(
                _idAnggaran != null ? 'Update Budget' : 'Monthly Budget',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Set your monthly spending limit.',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 32),
              _buildSummaryPreview(),
              const SizedBox(height: 22),
              _buildFormCard(years),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveBudget,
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
                          _idAnggaran != null
                              ? 'Update Budget'
                              : 'Save Budget',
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
          'Budget',
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _isLoading ? null : _saveBudget,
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

  Widget _buildSummaryPreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.savings_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Budget Period',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_formatMonthName(_selectedMonth)} $_selectedYear',
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(List<int> years) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _buildMonthDropdown(),
          const SizedBox(height: 16),
          _buildYearDropdown(years),
          const SizedBox(height: 16),
          _buildNominalInput(),
        ],
      ),
    );
  }

  Widget _buildMonthDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bulan',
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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedMonth,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: _months.map((month) {
                return DropdownMenuItem<int>(
                  value: month['value'],
                  child: Text(
                    month['label'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedMonth = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildYearDropdown(List<int> years) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tahun',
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
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedYear,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: years.map((year) {
                return DropdownMenuItem<int>(
                  value: year,
                  child: Text(
                    year.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedYear = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNominalInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nominal Anggaran',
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
            controller: _nominalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.payments_outlined,
                color: primaryColor,
              ),
              hintText: 'Contoh: 500000',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 17,
              ),
            ),
          ),
        ),
      ],
    );
  }
}