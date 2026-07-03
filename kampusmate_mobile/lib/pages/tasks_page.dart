import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'courses_page.dart';
import 'task_form_page.dart';
import 'task_detail_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  String _errorMessage = '';
  List<dynamic> _tasks = [];

  String _selectedFilter = 'all';

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = Colors.white;
  final Color softGreen = const Color(0xFFD6EFE5);
  final Color softGray = const Color(0xFFF0ECEF);

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final result = await _authService.getTugas();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        final data = result['data'];

        if (data is List) {
          _tasks = data;
        } else if (data is Map && data['data'] is List) {
          _tasks = data['data'];
        } else {
          _tasks = [];
        }

        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Gagal memuat tugas.';
        _isLoading = false;
      });
    }
  }

  List<dynamic> get _filteredTasks {
    if (_selectedFilter == 'proses') {
      return _tasks.where((task) {
        final status = task['status']?.toString().toLowerCase();
        return status == 'proses';
      }).toList();
    }

    if (_selectedFilter == 'urgent') {
      return _tasks.where((task) {
        final prioritas = task['prioritas']?.toString().toLowerCase();
        return prioritas == 'tinggi';
      }).toList();
    }

    return _tasks;
  }

  String _safeText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  String _formatDate(dynamic value) {
    if (value == null) return '-';

    final text = value.toString();

    try {
      final date = DateTime.parse(text);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      if (text.length >= 10) {
        return text.substring(0, 10);
      }

      return text;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'belum':
        return 'Belum Mulai';
      case 'proses':
        return 'Sedang Dikerjakan';
      case 'selesai':
        return 'Selesai';
      case 'terlambat':
        return 'Terlambat';
      default:
        return status;
    }
  }

  double _progressValue(String status) {
    switch (status.toLowerCase()) {
      case 'belum':
        return 0.08;
      case 'proses':
        return 0.55;
      case 'selesai':
        return 1.0;
      case 'terlambat':
        return 0.35;
      default:
        return 0.1;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'tinggi':
        return const Color(0xFFFFD6D6);
      case 'sedang':
        return const Color(0xFFD6EFE5);
      case 'rendah':
        return const Color(0xFFE4E4EA);
      default:
        return const Color(0xFFE4E4EA);
    }
  }

  Color _priorityTextColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'tinggi':
        return Colors.red.shade700;
      case 'sedang':
        return primaryColor;
      case 'rendah':
        return Colors.grey.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _priorityLabel(String priority) {
    switch (priority.toLowerCase()) {
      case 'tinggi':
        return 'Tinggi';
      case 'sedang':
        return 'Sedang';
      case 'rendah':
        return 'Rendah';
      default:
        return priority;
    }
  }

  bool _isDueSoon(dynamic deadline) {
    if (deadline == null) return false;

    try {
      final date = DateTime.parse(deadline.toString());
      final now = DateTime.now();

      return date.difference(now).inDays <= 1 &&
          date.isAfter(now);
    } catch (_) {
      return false;
    }
  }

  bool _isLate(dynamic deadline, String status) {
    if (status.toLowerCase() == 'selesai') return false;

    try {
      final date = DateTime.parse(deadline.toString());
      final now = DateTime.now();

      return date.isBefore(now);
    } catch (_) {
      return false;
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
    final filteredTasks = _filteredTasks;

    return Scaffold(
      backgroundColor: backgroundColor,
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
                    onRefresh: _loadTasks,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),

                          const SizedBox(height: 42),

                          _buildTitleSection(),

                          const SizedBox(height: 26),

                          _buildFilters(),

                          const SizedBox(height: 32),

                          filteredTasks.isEmpty
                              ? _buildEmptyState()
                              : _buildTaskList(filteredTasks),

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
            Navigator.pop(context, true);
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
    final pendingCount = _tasks.where((task) {
      final status = task['status']?.toString().toLowerCase();
      return status == 'belum' || status == 'proses' || status == 'terlambat';
    }).length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Tasks',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$pendingCount tugas belum selesai',
                style: const TextStyle(
                  fontSize: 20,
                  color: Color(0xFF333333),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const TaskFormPage(),
    ),
  );

  if (result == true) {
    _loadTasks();
  }
},
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'Add Task',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterButton(
            label: 'All Tasks',
            value: 'all',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildFilterButton(
            label: 'In Progress',
            value: 'proses',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildFilterButton(
            label: 'Urgent',
            value: 'urgent',
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButton({
    required String label,
    required String value,
  }) {
    final isActive = _selectedFilter == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? primaryColor : softGray,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: isActive ? Colors.white : const Color(0xFF222222),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList(List<dynamic> tasks) {
    return ListView.separated(
      itemCount: tasks.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const SizedBox(height: 22),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _buildTaskCard(task);
      },
    );
  }

  Widget _buildTaskCard(dynamic task) {
    final judul = _safeText(
      task['judul_tugas'],
      'Tanpa Judul Tugas',
    );

    final prioritas = _safeText(
      task['prioritas'],
      'rendah',
    );

    final status = _safeText(
      task['status'],
      'belum',
    );

    final deadline = task['deadline'];

    final mataKuliah = _safeText(
      task['mata_kuliah']?['nama_mata_kuliah'],
      'Tanpa Mata Kuliah',
    ).toUpperCase();

    final isLate = _isLate(deadline, status);
    final isDueSoon = _isDueSoon(deadline);

    final dateText = isLate
        ? 'Terlambat'
        : isDueSoon
            ? 'Deadline Dekat'
            : _formatDate(deadline);

    final dateColor = isLate || isDueSoon ? Colors.red : const Color(0xFF2D3732);

    return GestureDetector(
     onTap: () async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TaskDetailPage(
        task: Map<String, dynamic>.from(task),
      ),
    ),
  );

  if (result == true) {
    _loadTasks();
  }
},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE2E6E3),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.025),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    mataKuliah,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 1.1,
                      color: primaryColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _priorityColor(prioritas),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _priorityLabel(prioritas),
                    style: TextStyle(
                      fontSize: 14,
                      color: _priorityTextColor(prioritas),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              judul,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 24,
                height: 1.12,
                color: Color(0xFF111111),
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 24),

            Wrap(
              spacing: 22,
              runSpacing: 12,
              children: [
                _buildInfoText(
                  icon: Icons.calendar_today_outlined,
                  text: dateText,
                  color: dateColor,
                ),
                _buildInfoText(
                  icon: status.toLowerCase() == 'selesai'
                      ? Icons.check_circle_outline
                      : Icons.pending_actions_outlined,
                  text: _statusLabel(status),
                  color: status.toLowerCase() == 'selesai'
                      ? primaryColor
                      : const Color(0xFF2D3732),
                ),
              ],
            ),

            const SizedBox(height: 30),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: _progressValue(status),
                minHeight: 6,
                backgroundColor: const Color(0xFFECE8EB),
                valueColor: AlwaysStoppedAnimation<Color>(
                  status.toLowerCase() == 'terlambat'
                      ? Colors.red
                      : primaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoText({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 22,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 17,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E6E3),
        ),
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
              Icons.check_circle_outline_rounded,
              color: primaryColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada tugas',
            style: TextStyle(
              fontSize: 22,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan tugas kuliah agar deadline lebih mudah dipantau.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF444444),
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
              onPressed: _loadTasks,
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
          _buildNavItem(Icons.check_circle_outline_rounded, 'Tasks', true),
          _buildNavItem(Icons.description_outlined, 'Notes', false),
          _buildNavItem(Icons.account_balance_wallet_outlined, 'Finance', false),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool active) {
  return GestureDetector(
    onTap: () async {
      if (active) return;

      if (label == 'Home') {
        if (Navigator.canPop(context)) {
          Navigator.pop(context, true);
        }
      } else if (label == 'Courses') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const CoursesPage(),
          ),
        );
      } else if (label == 'Notes') {
        _showMessage('Halaman Notes akan kita buat nanti.');
      } else if (label == 'Finance') {
        _showMessage('Halaman Finance akan kita buat nanti.');
      }
    },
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
  );
}
}