import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'courses_page.dart';
import 'dashboard_page.dart';
import 'notes_page.dart';
import 'tasks_page.dart';
import 'transaction_form_page.dart';
import 'budget_form_page.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String _errorMessage = '';

  Map<String, dynamic>? _transaksiSummary;
  Map<String, dynamic>? _anggaranSummary;
  List<dynamic> _transactions = [];

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  @override
  void initState() {
    super.initState();
    _loadFinanceData();
  }

  Future<void> _loadFinanceData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final transaksiSummaryResult = await _authService.getTransaksiSummary();
    final anggaranSummaryResult = await _authService.getAnggaranSummary();
    final transaksiResult = await _authService.getTransaksiKeuangan();

    if (!mounted) return;

    if (transaksiSummaryResult['success'] == true ||
        anggaranSummaryResult['success'] == true ||
        transaksiResult['success'] == true) {
      setState(() {
        final transaksiSummaryData = transaksiSummaryResult['data'];
        final anggaranSummaryData = anggaranSummaryResult['data'];
        final transaksiData = transaksiResult['data'];

        _transaksiSummary = transaksiSummaryData is Map<String, dynamic>
            ? transaksiSummaryData
            : {};

        _anggaranSummary = anggaranSummaryData is Map<String, dynamic>
            ? anggaranSummaryData
            : {};

        if (transaksiData is List) {
          _transactions = transaksiData;
        } else if (transaksiData is Map && transaksiData['data'] is List) {
          _transactions = transaksiData['data'];
        } else {
          _transactions = [];
        }

        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = transaksiSummaryResult['message'] ??
            anggaranSummaryResult['message'] ??
            transaksiResult['message'] ??
            'Gagal memuat data keuangan.';
        _isLoading = false;
      });
    }
  }

  double _toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  String _formatCurrency(dynamic value) {
    final number = _toDouble(value);

    return 'Rp ${number.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        )}';
  }

  String _safeText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      return '$day/$month/$year';
    } catch (_) {
      return value.toString();
    }
  }

  String _statusAnggaranLabel(String value) {
    switch (value.toLowerCase()) {
      case 'aman':
        return 'Aman';
      case 'hampir_habis':
        return 'Hampir Habis';
      case 'habis':
        return 'Habis';
      default:
        return 'Belum Ada Anggaran';
    }
  }

  Color _statusAnggaranColor(String value) {
    switch (value.toLowerCase()) {
      case 'aman':
        return primaryColor;
      case 'hampir_habis':
        return Colors.orange;
      case 'habis':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _deleteTransaction(dynamic transaction) async {
    final id = int.tryParse(transaction['id_transaksi']?.toString() ?? '');

    if (id == null) {
      _showMessage('ID transaksi tidak ditemukan.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Hapus Transaksi'),
          content: Text(
            'Yakin ingin menghapus transaksi "${transaction['catatan'] ?? 'ini'}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Hapus',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final result = await _authService.deleteTransaksiKeuangan(id);

    if (!mounted) return;

    if (result['success'] == true) {
      _showMessage(result['message'] ?? 'Transaksi berhasil dihapus.');
      _loadFinanceData();
    } else {
      _showMessage(result['message'] ?? 'Gagal menghapus transaksi.');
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
  Widget build(BuildContext context) {
    final totalPemasukan = _transaksiSummary?['total_pemasukan'] ?? 0;
    final totalPengeluaran = _transaksiSummary?['total_pengeluaran'] ?? 0;
    final saldo = _transaksiSummary?['saldo'] ?? 0;

    final nominalAnggaran =
        _anggaranSummary?['nominal_anggaran'] ?? _anggaranSummary?['anggaran'] ?? 0;

    final sisaAnggaran = _anggaranSummary?['sisa_anggaran'] ?? 0;

    final persentaseAnggaran = _anggaranSummary?['persentase_anggaran'] ?? 0;

    final rawStatusAnggaran =
        _safeText(_anggaranSummary?['status_anggaran'], 'belum');

    final statusAnggaran =
        _toDouble(nominalAnggaran) <= 0 ? 'belum' : rawStatusAnggaran;

    final progressValue =
        (_toDouble(persentaseAnggaran) / 100).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: backgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TransactionFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadFinanceData();
          }
        },
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 34,
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              )
            : _errorMessage.isNotEmpty
                ? _buildErrorState()
                : RefreshIndicator(
                    color: primaryColor,
                    onRefresh: _loadFinanceData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 34),
                          _buildTitleSection(),
                          const SizedBox(height: 28),
                          _buildBalanceCard(
                            saldo: saldo,
                            totalPemasukan: totalPemasukan,
                            totalPengeluaran: totalPengeluaran,
                          ),
                          const SizedBox(height: 22),
                          _buildBudgetCard(
                            nominalAnggaran: nominalAnggaran,
                            sisaAnggaran: sisaAnggaran,
                            persentaseAnggaran: persentaseAnggaran,
                            statusAnggaran: statusAnggaran,
                            progressValue: progressValue,
                          ),
                          const SizedBox(height: 30),
                          _buildTransactionSection(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const DashboardPage(),
              ),
              (route) => false,
            );
          },
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryColor,
            size: 28,
          ),
        ),
        const SizedBox(width: 18),
        Text(
          'KampusMate',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: primaryColor,
            letterSpacing: -0.8,
          ),
        ),
        const Spacer(),
        CircleAvatar(
          radius: 24,
          backgroundColor: softGreen,
          child: Icon(
            Icons.person_outline,
            color: primaryColor,
            size: 25,
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Finance',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111111),
            letterSpacing: -0.8,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Track your income, expenses, and monthly budget.',
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard({
    required dynamic saldo,
    required dynamic totalPemasukan,
    required dynamic totalPengeluaran,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saldo Bulanan',
            style: TextStyle(
              fontSize: 17,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _formatCurrency(saldo),
            style: const TextStyle(
              fontSize: 36,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: _buildMoneyMiniCard(
                  label: 'Pemasukan',
                  value: _formatCurrency(totalPemasukan),
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMoneyMiniCard(
                  label: 'Pengeluaran',
                  value: _formatCurrency(totalPengeluaran),
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoneyMiniCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard({
    required dynamic nominalAnggaran,
    required dynamic sisaAnggaran,
    required dynamic persentaseAnggaran,
    required String statusAnggaran,
    required double progressValue,
  }) {
    final statusLabel = _statusAnggaranLabel(statusAnggaran);
    final statusColor = _statusAnggaranColor(statusAnggaran);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Anggaran Bulanan',
                style: TextStyle(
                  fontSize: 20,
                  color: Color(0xFF111111),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 13,
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildBudgetInfo(
                  label: 'Total Anggaran',
                  value: _formatCurrency(nominalAnggaran),
                ),
              ),
              Expanded(
                child: _buildBudgetInfo(
                  label: 'Sisa',
                  value: _formatCurrency(sisaAnggaran),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                '${persentaseAnggaran.toString()}% terpakai',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BudgetFormPage(
                        budgetData: _anggaranSummary,
                      ),
                    ),
                  );

                  if (result == true && mounted) {
                    _loadFinanceData();
                  }
                },
                child: Text(
                  'Atur Anggaran',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 10,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetInfo({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF666666),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Transaksi Terbaru',
              style: TextStyle(
                fontSize: 24,
                color: Color(0xFF111111),
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                _showMessage('Lihat semua transaksi nanti kita buat.');
              },
              child: Text(
                'View All',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _transactions.isEmpty
            ? _buildEmptyTransaction()
            : ListView.separated(
                itemCount: _transactions.length > 5 ? 5 : _transactions.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final transaction = _transactions[index];
                  return _buildTransactionCard(transaction);
                },
              ),
      ],
    );
  }

  Widget _buildTransactionCard(dynamic transaction) {
    final tipe = _safeText(transaction['tipe'], 'pengeluaran');
    final nominal = transaction['nominal'] ?? 0;
    final tanggal = _formatDate(transaction['tanggal']);
    final catatan = _safeText(transaction['catatan'], 'Tanpa catatan');

    final kategori = _safeText(
      transaction['kategori_keuangan']?['nama_kategori'] ??
          transaction['kategori']?['nama_kategori'],
      tipe == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran',
    );

    final isIncome = tipe.toLowerCase() == 'pemasukan';

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionFormPage(
              transaction: Map<String, dynamic>.from(transaction),
            ),
          ),
        );

        if (result == true && mounted) {
          _loadFinanceData();
        }
      },
      onLongPress: () {
        _deleteTransaction(transaction);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E6E3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isIncome ? softGreen : const Color(0xFFFFE0E0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: isIncome ? primaryColor : Colors.red,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kategori,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF111111),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$catatan • $tanggal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF666666),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${isIncome ? '+' : '-'}${_formatCurrency(nominal)}',
              style: TextStyle(
                fontSize: 15,
                color: isIncome ? primaryColor : Colors.red,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTransaction() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: primaryColor,
              size: 38,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada transaksi',
            style: TextStyle(
              fontSize: 22,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan transaksi pemasukan atau pengeluaran pertamamu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 72,
              color: primaryColor,
            ),
            const SizedBox(height: 18),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _loadFinanceData,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEF1),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'Home', false),
          _buildNavItem(Icons.menu_book_outlined, 'Courses', false),
          _buildNavItem(Icons.check_circle_outline_rounded, 'Tasks', false),
          _buildNavItem(Icons.description_outlined, 'Notes', false),
          _buildNavItem(Icons.account_balance_wallet_outlined, 'Finance', true),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool active) {
    return InkWell(
      onTap: () {
        if (active) return;

        if (label == 'Home') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const DashboardPage(),
            ),
            (route) => false,
          );
        } else if (label == 'Courses') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const CoursesPage(),
            ),
          );
        } else if (label == 'Tasks') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const TasksPage(),
            ),
          );
        } else if (label == 'Notes') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const NotesPage(),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 70,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: active ? primaryColor : const Color(0xFF5D6368),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: active ? primaryColor : const Color(0xFF5D6368),
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}