import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'course_form_page.dart';
import 'dashboard_page.dart';


class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String _errorMessage = '';
  List<dynamic> _courses = [];

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final result = await _authService.getMataKuliah();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        final data = result['data'];

        if (data is List) {
          _courses = data;
        } else if (data is Map && data['data'] is List) {
          _courses = data['data'];
        } else {
          _courses = [];
        }

        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Gagal memuat mata kuliah.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateCourseForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CourseFormPage(),
      ),
    );

    if (result == true) {
      _loadCourses();
    }
  }

  Future<void> _openEditCourseForm(dynamic course) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseFormPage(
          course: Map<String, dynamic>.from(course),
        ),
      ),
    );

    if (result == true) {
      _loadCourses();
    }
  }

  Future<void> _deleteCourse(dynamic course) async {
    final id = course['id_mata_kuliah'];

    if (id == null) {
      _showMessage('ID mata kuliah tidak ditemukan.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Hapus Mata Kuliah'),
          content: Text(
            'Yakin ingin menghapus "${course['nama_mata_kuliah'] ?? 'mata kuliah ini'}"?',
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

    final result = await _authService.deleteMataKuliah(
      int.parse(id.toString()),
    );

    if (!mounted) return;

    if (result['success'] == true) {
      _showMessage(result['message'] ?? 'Mata kuliah berhasil dihapus.');
      _loadCourses();
    } else {
      _showMessage(result['message'] ?? 'Gagal menghapus mata kuliah.');
    }
  }

  String _safeText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  String _formatJam(dynamic value) {
    if (value == null) return '-';

    final text = value.toString();

    if (text.length >= 5) {
      return text.substring(0, 5);
    }

    return text;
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
    return Scaffold(
      backgroundColor: backgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateCourseForm,
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 32,
        ),
      ),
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
                    onRefresh: _loadCourses,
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
                          _buildSummaryCard(),
                          const SizedBox(height: 28),
                          _courses.isEmpty
                              ? _buildEmptyState()
                              : _buildCourseList(),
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
          size: 24,
        ),
      ),
      const SizedBox(width: 14),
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
        child: const Text(
          'Home',
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      const Spacer(),
      Text(
        'KampusMate',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: primaryColor,
          letterSpacing: -0.6,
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
          'Courses',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111111),
            letterSpacing: -0.8,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Manage your subjects and class schedule.',
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.menu_book_outlined,
              color: primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Mata Kuliah',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_courses.length} Mata Kuliah',
                  style: const TextStyle(
                    fontSize: 25,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.more_horiz,
            color: Colors.grey.shade700,
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daftar Mata Kuliah',
          style: TextStyle(
            fontSize: 24,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        ListView.separated(
          itemCount: _courses.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            final course = _courses[index];
            return _buildCourseCard(course);
          },
        ),
      ],
    );
  }

  Widget _buildCourseCard(dynamic course) {
    final namaMataKuliah = _safeText(
      course['nama_mata_kuliah'],
      'Tanpa Nama Mata Kuliah',
    );

    final namaDosen = _safeText(
      course['nama_dosen'],
      'Dosen belum diisi',
    );

    final hari = _safeText(
      course['hari'],
      'Hari belum diisi',
    );

    final jamMulai = _formatJam(course['jam_mulai']);
    final jamSelesai = _formatJam(course['jam_selesai']);

    final ruangan = _safeText(
      course['ruangan'],
      'Ruangan belum diisi',
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.62),
        borderRadius: BorderRadius.circular(18),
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
              color: softGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.school_outlined,
              color: primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaMataKuliah,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  namaDosen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildMiniChip(Icons.calendar_today_outlined, hari),
                    _buildMiniChip(
                      Icons.schedule_outlined,
                      '$jamMulai - $jamSelesai',
                    ),
                    _buildMiniChip(Icons.location_on_outlined, ruangan),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                await _openEditCourseForm(course);
              } else if (value == 'delete') {
                await _deleteCourse(course);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Hapus',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EFEB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: primaryColor,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cardColor,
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
              Icons.menu_book_outlined,
              color: primaryColor,
              size: 38,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada mata kuliah',
            style: TextStyle(
              fontSize: 22,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan mata kuliah pertama kamu agar jadwal dan tugas lebih teratur.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF444444),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _openCreateCourseForm,
            icon: const Icon(Icons.add),
            label: const Text('Tambah Mata Kuliah'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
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
              onPressed: _loadCourses,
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
}