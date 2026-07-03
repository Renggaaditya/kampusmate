import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'courses_page.dart';
import 'dashboard_page.dart';
import 'tasks_page.dart';
import 'note_form_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _errorMessage = '';
  String _selectedFilter = 'all';

  List<dynamic> _notes = [];

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color softGreen = const Color(0xFFD6EFE5);
  final Color softGray = const Color(0xFFF0ECEF);

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final result = await _authService.getCatatan();

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];

      setState(() {
        if (data is List) {
          _notes = data;
        } else if (data is Map && data['data'] is List) {
          _notes = data['data'];
        } else {
          _notes = [];
        }

        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Gagal memuat catatan.';
        _isLoading = false;
      });
    }
  }

  List<dynamic> get _filteredNotes {
    final query = _searchController.text.trim().toLowerCase();

    return _notes.where((note) {
      final title = note['judul_catatan']?.toString().toLowerCase() ?? '';
      final content = note['isi_catatan']?.toString().toLowerCase() ?? '';
      final courseName =
          note['mata_kuliah']?['nama_mata_kuliah']?.toString().toLowerCase() ??
              '';

      final isFavorite = _isFavorite(note['is_favorite']);

      final matchSearch = query.isEmpty ||
          title.contains(query) ||
          content.contains(query) ||
          courseName.contains(query);

      final matchFilter = _selectedFilter == 'all' ||
          (_selectedFilter == 'favorite' && isFavorite);

      return matchSearch && matchFilter;
    }).toList();
  }

  bool _isFavorite(dynamic value) {
    return value == true ||
        value == 1 ||
        value.toString() == '1' ||
        value.toString().toLowerCase() == 'true';
  }

  Future<void> _toggleFavorite(dynamic note) async {
    final id = int.tryParse(note['id_catatan']?.toString() ?? '');

    if (id == null) {
      _showMessage('ID catatan tidak ditemukan.');
      return;
    }

    final result = await _authService.toggleFavoriteCatatan(id);

    if (result['success'] == true) {
      _loadNotes();
    } else {
      _showMessage(result['message'] ?? 'Gagal memperbarui favorite.');
    }
  }

  Future<void> _deleteNote(dynamic note) async {
    final id = int.tryParse(note['id_catatan']?.toString() ?? '');

    if (id == null) {
      _showMessage('ID catatan tidak ditemukan.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Hapus Catatan'),
          content: Text(
            'Yakin ingin menghapus "${note['judul_catatan'] ?? 'catatan ini'}"?',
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

    final result = await _authService.deleteCatatan(id);

    if (result['success'] == true) {
      _showMessage(result['message'] ?? 'Catatan berhasil dihapus.');
      _loadNotes();
    } else {
      _showMessage(result['message'] ?? 'Gagal menghapus catatan.');
    }
  }

  String _safeText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  String _shortContent(dynamic value) {
    final text = _safeText(value, 'Tidak ada isi catatan.');

    if (text.length <= 120) return text;

    return '${text.substring(0, 120)}...';
  }

  String _formatUpdatedAt(dynamic value) {
    if (value == null) return 'Baru saja';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 1) return 'Baru saja';
      if (diff.inMinutes < 60) return 'Updated ${diff.inMinutes}m ago';
      if (diff.inHours < 24) return 'Updated ${diff.inHours}h ago';
      if (diff.inDays < 7) return 'Updated ${diff.inDays}d ago';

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

      return 'Updated ${date.day} ${months[date.month - 1]}';
    } catch (_) {
      return 'Updated recently';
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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredNotes = _filteredNotes;

    return Scaffold(
      backgroundColor: backgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const NoteFormPage(),
    ),
  );

  if (result == true) {
    _loadNotes();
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
                    onRefresh: _loadNotes,
                    color: primaryColor,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 34),
                          _buildSearchBox(),
                          const SizedBox(height: 26),
                          _buildFilters(),
                          const SizedBox(height: 28),
                          filteredNotes.isEmpty
                              ? _buildEmptyState()
                              : _buildNoteList(filteredNotes),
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

  Widget _buildSearchBox() {
    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: softGray,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) {
          setState(() {});
        },
        style: const TextStyle(
          fontSize: 18,
          color: Color(0xFF111111),
        ),
        decoration: InputDecoration(
          icon: Icon(
            Icons.search_rounded,
            color: Colors.grey.shade700,
            size: 32,
          ),
          hintText: 'Search your notes...',
          hintStyle: const TextStyle(
            fontSize: 18,
            color: Color(0xFF6F7585),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        _buildFilterButton(
          label: 'All Notes',
          value: 'all',
        ),
        const SizedBox(width: 12),
        _buildFilterButton(
          label: 'Favorite',
          value: 'favorite',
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
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 24),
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

  Widget _buildNoteList(List<dynamic> notes) {
    return ListView.separated(
      itemCount: notes.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const SizedBox(height: 18),
      itemBuilder: (context, index) {
        final note = notes[index];
        return _buildNoteCard(note);
      },
    );
  }

  Widget _buildNoteCard(dynamic note) {
    final title = _safeText(
      note['judul_catatan'],
      'Tanpa Judul',
    );

    final content = _shortContent(
      note['isi_catatan'],
    );

    final courseName = _safeText(
      note['mata_kuliah']?['nama_mata_kuliah'],
      'Tanpa Mata Kuliah',
    ).toUpperCase();

    final favorite = _isFavorite(note['is_favorite']);

    final updatedAt = _formatUpdatedAt(
      note['updated_at'] ?? note['created_at'],
    );

    return GestureDetector(
      onLongPress: () => _deleteNote(note),
      onTap: () async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => NoteFormPage(
        note: Map<String, dynamic>.from(note),
      ),
    ),
  );

  if (result == true) {
    _loadNotes();
  }
},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(28, 26, 28, 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: softGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    courseName,
                    style: const TextStyle(
                      fontSize: 13,
                      letterSpacing: 0.8,
                      color: Color(0xFF213C32),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _toggleFavorite(note),
                  child: Icon(
                    favorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: favorite ? Colors.red : const Color(0xFF52645B),
                    size: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 27,
                height: 1.12,
                color: Color(0xFF111111),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                height: 1.35,
                color: Color(0xFF303030),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 20,
                  color: Colors.grey.shade700,
                ),
                const SizedBox(width: 6),
                Text(
                  updatedAt,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.description_outlined,
              color: primaryColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada catatan',
            style: TextStyle(
              fontSize: 22,
              color: Color(0xFF111111),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan catatan kuliah agar materi lebih mudah diingat.',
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
              onPressed: _loadNotes,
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
          _buildNavItem(Icons.description_outlined, 'Notes', true),
          _buildNavItem(Icons.account_balance_wallet_outlined, 'Finance', false),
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
        } else if (label == 'Finance') {
          _showMessage('Halaman Finance akan kita buat nanti.');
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