import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_page.dart';
import 'courses_page.dart';
import 'tasks_page.dart';
import 'notes_page.dart';
import 'finance_page.dart';

import 'course_form_page.dart';
import 'task_form_page.dart';
import 'note_form_page.dart';
import 'transaction_form_page.dart';
import 'category_form_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String _errorMessage = '';

  Map<String, dynamic>? _dashboardData;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);
  final Color softGray = const Color(0xFFE1E1E8);

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final result = await _authService.getDashboard();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _dashboardData = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Gagal memuat dashboard.';
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  String _formatCurrency(dynamic value) {
    final number = double.tryParse(value?.toString() ?? '0') ?? 0;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      floatingActionButton: _buildAddMenuButton(),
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
                    onRefresh: _loadDashboard,
                    color: primaryColor,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 42),
                          _buildGreeting(),
                          const SizedBox(height: 34),
                          _buildAcademicSummary(),
                          const SizedBox(height: 34),
                          _buildFinancialOverview(),
                          const SizedBox(height: 34),
                          _buildUpcomingTasks(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildAddMenuButton() {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'course') {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CourseFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadDashboard();
          }
        } else if (value == 'task') {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TaskFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadDashboard();
          }
        } else if (value == 'note') {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NoteFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadDashboard();
          }
        } else if (value == 'transaction') {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TransactionFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadDashboard();
          }
        } else if (value == 'category') {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CategoryFormPage(),
            ),
          );

          if (result == true && mounted) {
            _loadDashboard();
          }
        }
      },
      offset: const Offset(0, -330),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      color: Colors.white,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'course',
          child: _buildAddMenuItem(
            icon: Icons.menu_book_outlined,
            title: 'Tambah Mata Kuliah',
            subtitle: 'Buat jadwal mata kuliah baru',
          ),
        ),
        PopupMenuItem(
          value: 'task',
          child: _buildAddMenuItem(
            icon: Icons.check_circle_outline_rounded,
            title: 'Tambah Tugas',
            subtitle: 'Buat tugas atau deadline baru',
          ),
        ),
        PopupMenuItem(
          value: 'note',
          child: _buildAddMenuItem(
            icon: Icons.description_outlined,
            title: 'Tambah Catatan',
            subtitle: 'Tulis catatan kuliah baru',
          ),
        ),
        PopupMenuItem(
          value: 'transaction',
          child: _buildAddMenuItem(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Tambah Transaksi',
            subtitle: 'Catat pemasukan atau pengeluaran',
          ),
        ),
        PopupMenuItem(
          value: 'category',
          child: _buildAddMenuItem(
            icon: Icons.category_outlined,
            title: 'Tambah Kategori',
            subtitle: 'Buat kategori keuangan baru',
          ),
        ),
      ],
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          color: primaryColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }

  Widget _buildAddMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return SizedBox(
      width: 260,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF666666),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'KampusMate',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: primaryColor,
            letterSpacing: -0.8,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _logout,
          child: CircleAvatar(
            radius: 24,
            backgroundColor: softGreen,
            child: Icon(
              Icons.person_outline,
              color: primaryColor,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    final user = _dashboardData?['user'];
    final profile = user?['profile'];

    final namaLengkap = _safeText(
      profile?['nama_lengkap'] ?? user?['name'],
      'Mahasiswa',
    );

    final namaDepan = namaLengkap.split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, $namaDepan',
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111111),
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ready to organize your academic day?',
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildAcademicSummary() {
    final akademik = _dashboardData?['akademik'];

    final jumlahMataKuliah = akademik?['jumlah_mata_kuliah'] ?? 0;
    final tugasBelumSelesai = akademik?['tugas_belum_selesai'] ?? 0;
    final tugasTerlambat = akademik?['tugas_terlambat'] ?? 0;

    final deadline = akademik?['deadline_terdekat'];

    final judulDeadline = _safeText(
      deadline?['judul_tugas'],
      'Belum ada deadline',
    );

    final mataKuliahDeadline = _safeText(
      deadline?['mata_kuliah']?['nama_mata_kuliah'],
      'Tugas',
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.menu_book_outlined,
                iconBackground: softGreen,
                label: 'Total Mata Kuliah',
                value: jumlahMataKuliah.toString(),
                badge: 'LIVE',
                badgeColor: primaryColor,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.check_circle_outline_rounded,
                iconBackground: softGray,
                label: 'Tugas Pending',
                value: tugasBelumSelesai.toString(),
                badge: tugasTerlambat > 0 ? '$tugasTerlambat terlambat' : null,
                badgeColor: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.50,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF9CB2A7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'DEADLINE',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF23372F),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  mataKuliahDeadline,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black.withOpacity(0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  judulDeadline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.1,
                    color: Color(0xFF20352C),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconBackground,
    required String label,
    required String value,
    String? badge,
    Color? badgeColor,
  }) {
    return Container(
      height: 178,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 28,
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              right: 0,
              top: 8,
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 14,
                  color: badgeColor ?? primaryColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          Positioned(
            left: 0,
            bottom: 28,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF222222),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                color: Color(0xFF111111),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverview() {
    final keuangan = _dashboardData?['keuangan'];

    final saldo = keuangan?['saldo'] ?? 0;
    final totalPengeluaran = keuangan?['total_pengeluaran'] ?? 0;
    final sisaAnggaran = keuangan?['sisa_anggaran'] ?? 0;
    final persentaseAnggaran = keuangan?['persentase_anggaran'] ?? 0;

    final statusAnggaran = _safeText(
      keuangan?['status_anggaran'],
      'belum ada anggaran',
    );

    final progressValue =
        ((double.tryParse(persentaseAnggaran.toString()) ?? 0) / 100)
            .clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Financial Overview',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111111),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FinancePage(),
                  ),
                );

                if (mounted) {
                  _loadDashboard();
                }
              },
              child: Icon(
                Icons.more_horiz,
                color: Colors.grey.shade700,
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(30, 30, 30, 28),
          decoration: BoxDecoration(
            color: const Color(0xFFE7E4E6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saldo Bulanan',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _formatCurrency(saldo),
                style: const TextStyle(
                  fontSize: 38,
                  color: Color(0xFF111111),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Pengeluaran Bulanan',
                style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _formatCurrency(totalPengeluaran),
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 34),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Status Anggaran (${persentaseAnggaran.toString()}% used)',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    _formatCurrency(sisaAnggaran),
                    style: TextStyle(
                      fontSize: 14,
                      color: primaryColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 10,
                  backgroundColor: Colors.white,
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Status: $statusAnggaran',
                style: TextStyle(
                  fontSize: 14,
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingTasks() {
    final akademik = _dashboardData?['akademik'];

    final deadline = akademik?['deadline_terdekat'];
    final catatanTerbaru = akademik?['catatan_terbaru'];

    final List<dynamic> notes = catatanTerbaru is List ? catatanTerbaru : [];

    final taskTitle = _safeText(
      deadline?['judul_tugas'],
      'Belum ada tugas terdekat',
    );

    final taskCourse = _safeText(
      deadline?['mata_kuliah']?['nama_mata_kuliah'],
      'Tidak ada mata kuliah',
    );

    final taskDeadline = _safeText(
      deadline?['deadline'],
      '-',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Upcoming Tasks',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111111),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TasksPage(),
                  ),
                );

                if (mounted) {
                  _loadDashboard();
                }
              },
              child: Text(
                'View All',
                style: TextStyle(
                  fontSize: 16,
                  color: primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildTaskCard(
          icon: Icons.code_rounded,
          iconBackground: softGreen,
          title: taskTitle,
          subtitle: '$taskCourse • $taskDeadline',
        ),
        const SizedBox(height: 14),
        if (notes.isNotEmpty)
          _buildTaskCard(
            icon: Icons.note_alt_outlined,
            iconBackground: softGray,
            title: _safeText(notes.first['judul_catatan'], 'Catatan terbaru'),
            subtitle: _safeText(
              notes.first['mata_kuliah']?['nama_mata_kuliah'],
              'Catatan KampusMate',
            ),
          )
        else
          _buildTaskCard(
            icon: Icons.note_alt_outlined,
            iconBackground: softGray,
            title: 'Belum ada catatan terbaru',
            subtitle: 'Tambahkan catatan kuliahmu nanti',
          ),
      ],
    );
  }

  Widget _buildTaskCard({
    required IconData icon,
    required Color iconBackground,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFBFC8C3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 34,
            color: Color(0xFF66716B),
          ),
        ],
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
          _buildNavItem(Icons.home_outlined, 'Home', true),
          _buildNavItem(Icons.menu_book_outlined, 'Courses', false),
          _buildNavItem(Icons.check_circle_outline_rounded, 'Tasks', false),
          _buildNavItem(Icons.description_outlined, 'Notes', false),
          _buildNavItem(Icons.account_balance_wallet_outlined, 'Finance', false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool active) {
    return InkWell(
      onTap: () async {
        if (active) return;

        if (label == 'Courses') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CoursesPage(),
            ),
          );

          if (mounted) {
            _loadDashboard();
          }
        } else if (label == 'Tasks') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TasksPage(),
            ),
          );

          if (mounted) {
            _loadDashboard();
          }
        } else if (label == 'Notes') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const NotesPage(),
            ),
          );

          if (mounted) {
            _loadDashboard();
          }
        } else if (label == 'Finance') {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FinancePage(),
            ),
          );

          if (mounted) {
            _loadDashboard();
          }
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
              onPressed: _loadDashboard,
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

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}