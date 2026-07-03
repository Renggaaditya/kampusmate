import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'task_form_page.dart';

class TaskDetailPage extends StatefulWidget {
  final Map<String, dynamic> task;

  const TaskDetailPage({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _checklistController = TextEditingController();

  bool _isLoading = true;
  bool _isAdding = false;

  List<dynamic> _checklists = [];

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  int? get _idTugas {
    return int.tryParse(widget.task['id_tugas']?.toString() ?? '');
  }

  Future<void> _loadChecklist() async {
    final idTugas = _idTugas;

    if (idTugas == null) {
      _showMessage('ID tugas tidak ditemukan.');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await _authService.getChecklistTugas(idTugas);

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];

      setState(() {
        if (data is List) {
          _checklists = data;
        } else if (data is Map && data['data'] is List) {
          _checklists = data['data'];
        } else {
          _checklists = [];
        }

        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });

      _showMessage(result['message'] ?? 'Gagal memuat checklist.');
    }
  }

  Future<void> _addChecklist() async {
    final idTugas = _idTugas;
    final text = _checklistController.text.trim();

    if (idTugas == null) {
      _showMessage('ID tugas tidak ditemukan.');
      return;
    }

    if (text.isEmpty) {
      _showMessage('Isi checklist wajib diisi.');
      return;
    }

    setState(() {
      _isAdding = true;
    });

    final result = await _authService.createChecklist(
      idTugas: idTugas,
      isiChecklist: text,
    );

    if (!mounted) return;

    setState(() {
      _isAdding = false;
    });

    if (result['success'] == true) {
      _checklistController.clear();
      _showMessage(result['message'] ?? 'Checklist berhasil ditambahkan.');
      _loadChecklist();
    } else {
      _showMessage(result['message'] ?? 'Gagal menambahkan checklist.');
    }
  }

  Future<void> _toggleChecklist(dynamic checklist) async {
  final id = int.tryParse(checklist['id_checklist']?.toString() ?? '');

  if (id == null) {
    _showMessage('ID checklist tidak ditemukan.');
    return;
  }

  final rawStatus = checklist['status_selesai'];

  final isDone = rawStatus == true ||
      rawStatus == 1 ||
      rawStatus.toString() == '1' ||
      rawStatus.toString().toLowerCase() == 'true';

  final result = await _authService.updateStatusChecklist(
    idChecklist: id,
    statusSelesai: !isDone,
  );

  if (result['success'] == true) {
    _loadChecklist();
  } else {
    _showMessage(result['message'] ?? 'Gagal memperbarui checklist.');
  }
}

  Future<void> _deleteChecklist(dynamic checklist) async {
    final id = int.tryParse(checklist['id_checklist']?.toString() ?? '');

    if (id == null) {
      _showMessage('ID checklist tidak ditemukan.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Hapus Checklist'),
          content: Text(
            'Yakin ingin menghapus "${checklist['isi_checklist'] ?? 'checklist ini'}"?',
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

    final result = await _authService.deleteChecklist(id);

    if (result['success'] == true) {
      _showMessage(result['message'] ?? 'Checklist berhasil dihapus.');
      _loadChecklist();
    } else {
      _showMessage(result['message'] ?? 'Gagal menghapus checklist.');
    }
  }

  Future<void> _openEditTask() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormPage(
          task: Map<String, dynamic>.from(widget.task),
        ),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  String _safeText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return '-';

    final text = value.toString();

    try {
      final date = DateTime.parse(text);

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day/$month/$year $hour:$minute';
    } catch (_) {
      return text;
    }
  }

  String _priorityLabel(String value) {
    switch (value.toLowerCase()) {
      case 'tinggi':
        return 'Penting';
      case 'sedang':
        return 'Normal';
      case 'rendah':
        return 'Ringan';
      default:
        return value;
    }
  }

  String _statusLabel(String value) {
    switch (value.toLowerCase()) {
      case 'belum':
        return 'Belum';
      case 'proses':
        return 'Proses';
      case 'selesai':
        return 'Selesai';
      case 'terlambat':
        return 'Terlambat';
      default:
        return value;
    }
  }

  double get _progressChecklist {
    if (_checklists.isEmpty) return 0;

    final done = _checklists.where((item) {
      final status = item['status_selesai'];

      return status == true ||
          status == 1 ||
          status.toString() == '1' ||
          status.toString().toLowerCase() == 'true';
    }).length;

    return done / _checklists.length;
  }

  int get _doneChecklistCount {
    return _checklists.where((item) {
      final status = item['status_selesai'];

      return status == true ||
          status == 1 ||
          status.toString() == '1' ||
          status.toString().toLowerCase() == 'true';
    }).length;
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
    _checklistController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _safeText(widget.task['judul_tugas'], 'Detail Tugas');
    final description = _safeText(widget.task['deskripsi'], '-');
    final courseName = _safeText(
      widget.task['mata_kuliah']?['nama_mata_kuliah'],
      'Tanpa Mata Kuliah',
    );
    final deadline = _formatDateTime(widget.task['deadline']);
    final reminder = _formatDateTime(widget.task['reminder_at']);
    final priority = _priorityLabel(
      _safeText(widget.task['prioritas'], 'sedang'),
    );
    final status = _statusLabel(
      _safeText(widget.task['status'], 'belum'),
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: _loadChecklist,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBar(),
                const SizedBox(height: 34),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111111),
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  courseName,
                  style: TextStyle(
                    fontSize: 17,
                    color: primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 28),
                _buildDetailCard(
                  description: description,
                  deadline: deadline,
                  reminder: reminder,
                  priority: priority,
                  status: status,
                ),
                const SizedBox(height: 24),
                _buildChecklistSection(),
              ],
            ),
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
            Navigator.pop(context, true);
          },
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Text(
          'Tasks',
          style: TextStyle(
            fontSize: 15,
            color: primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: _openEditTask,
          icon: Icon(
            Icons.edit_outlined,
            color: primaryColor,
          ),
          label: Text(
            'Edit',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required String description,
    required String deadline,
    required String reminder,
    required String priority,
    required String status,
  }) {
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
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF111111),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildInfoChip(Icons.event_outlined, deadline),
              _buildInfoChip(Icons.notifications_none_rounded, reminder),
              _buildInfoChip(Icons.flag_outlined, priority),
              _buildInfoChip(Icons.task_alt_outlined, status),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: primaryColor,
            size: 18,
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistSection() {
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
          _buildChecklistHeader(),
          const SizedBox(height: 18),
          _buildAddChecklistInput(),
          const SizedBox(height: 18),
          _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: primaryColor,
                  ),
                )
              : _checklists.isEmpty
                  ? _buildEmptyChecklist()
                  : _buildChecklistList(),
        ],
      ),
    );
  }

  Widget _buildChecklistHeader() {
    final percentage = (_progressChecklist * 100).toStringAsFixed(0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Checklist Tugas',
          style: TextStyle(
            fontSize: 22,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$_doneChecklistCount dari ${_checklists.length} selesai',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF555555),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: LinearProgressIndicator(
            value: _progressChecklist,
            minHeight: 8,
            backgroundColor: Colors.white,
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$percentage% selesai',
          style: TextStyle(
            fontSize: 13,
            color: primaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildAddChecklistInput() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              controller: _checklistController,
              decoration: InputDecoration(
                hintText: 'Tambah checklist...',
                prefixIcon: Icon(
                  Icons.add_task_outlined,
                  color: primaryColor,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 54,
          width: 54,
          child: ElevatedButton(
            onPressed: _isAdding ? null : _addChecklist,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isAdding
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistList() {
    return ListView.separated(
      itemCount: _checklists.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final checklist = _checklists[index];
        return _buildChecklistItem(checklist);
      },
    );
  }

  Widget _buildChecklistItem(dynamic checklist) {
    final text = _safeText(checklist['isi_checklist'], 'Checklist');
    final rawStatus = checklist['status_selesai'];

    final isDone = rawStatus == true ||
        rawStatus == 1 ||
        rawStatus.toString() == '1' ||
        rawStatus.toString().toLowerCase() == 'true';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _toggleChecklist(checklist),
            child: Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isDone ? primaryColor : Colors.grey,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: isDone ? Colors.grey : const Color(0xFF111111),
                decoration: isDone ? TextDecoration.lineThrough : null,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _deleteChecklist(checklist),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChecklist() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Belum ada checklist. Tambahkan langkah kecil agar tugas lebih mudah diselesaikan.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Color(0xFF555555),
          height: 1.4,
        ),
      ),
    );
  }
}