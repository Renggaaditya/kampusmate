import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class TaskFormPage extends StatefulWidget {
  final Map<String, dynamic>? task;

  const TaskFormPage({
    super.key,
    this.task,
  });

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingCourses = true;

  List<dynamic> _courses = [];
  int? _selectedMataKuliahId;

  DateTime? _deadlineDate;
  TimeOfDay? _deadlineTime;

  DateTime? _reminderDate;
  TimeOfDay? _reminderTime;

  String _selectedPrioritas = 'sedang';
  String _selectedStatus = 'belum';

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  bool get _isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    _loadCourses();

    if (_isEditMode) {
      final task = widget.task!;

      _judulController.text = task['judul_tugas']?.toString() ?? '';
      _deskripsiController.text = task['deskripsi']?.toString() ?? '';

      _selectedMataKuliahId =
          int.tryParse(task['id_mata_kuliah']?.toString() ?? '');

      _selectedPrioritas = task['prioritas']?.toString() ?? 'sedang';
      _selectedStatus = task['status']?.toString() ?? 'belum';

      _setDateTimeFromString(task['deadline']?.toString(), isReminder: false);
      _setDateTimeFromString(task['reminder_at']?.toString(), isReminder: true);
    }
  }

  Future<void> _loadCourses() async {
    final result = await _authService.getMataKuliah();

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];

      setState(() {
        if (data is List) {
          _courses = data;
        } else if (data is Map && data['data'] is List) {
          _courses = data['data'];
        } else {
          _courses = [];
        }

        if (_selectedMataKuliahId == null && _courses.isNotEmpty) {
          _selectedMataKuliahId =
              int.tryParse(_courses.first['id_mata_kuliah'].toString());
        }

        _isLoadingCourses = false;
      });
    } else {
      setState(() {
        _isLoadingCourses = false;
      });

      _showMessage(result['message'] ?? 'Gagal memuat mata kuliah.');
    }
  }

  void _setDateTimeFromString(String? value, {required bool isReminder}) {
    if (value == null || value.isEmpty) return;

    try {
      final dateTime = DateTime.parse(value);

      if (isReminder) {
        _reminderDate = dateTime;
        _reminderTime = TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
      } else {
        _deadlineDate = dateTime;
        _deadlineTime = TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
      }
    } catch (_) {}
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pilih tanggal';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Pilih jam';

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _formatDateTimeForApi(DateTime date, TimeOfDay time) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$year-$month-$day $hour:$minute:00';
  }

  Future<void> _pickDate({required bool isReminder}) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isReminder
          ? (_reminderDate ?? DateTime.now())
          : (_deadlineDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (selectedDate == null) return;

    setState(() {
      if (isReminder) {
        _reminderDate = selectedDate;
      } else {
        _deadlineDate = selectedDate;
      }
    });
  }

  Future<void> _pickTime({required bool isReminder}) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: isReminder
          ? (_reminderTime ?? const TimeOfDay(hour: 8, minute: 0))
          : (_deadlineTime ?? const TimeOfDay(hour: 23, minute: 59)),
    );

    if (selectedTime == null) return;

    setState(() {
      if (isReminder) {
        _reminderTime = selectedTime;
      } else {
        _deadlineTime = selectedTime;
      }
    });
  }

  Future<void> _submitTask() async {
    final judul = _judulController.text.trim();
    final deskripsi = _deskripsiController.text.trim();

    if (_selectedMataKuliahId == null) {
      _showMessage('Mata kuliah wajib dipilih.');
      return;
    }

    if (judul.isEmpty) {
      _showMessage('Judul tugas wajib diisi.');
      return;
    }

    if (judul.length < 3) {
      _showMessage('Judul tugas minimal 3 karakter.');
      return;
    }

    if (deskripsi.isEmpty) {
      _showMessage('Deskripsi tugas wajib diisi.');
      return;
    }

    if (_deadlineDate == null) {
      _showMessage('Tanggal deadline wajib dipilih.');
      return;
    }

    if (_deadlineTime == null) {
      _showMessage('Jam deadline wajib dipilih.');
      return;
    }

    String? reminderAt;

    if (_reminderDate != null && _reminderTime != null) {
      reminderAt = _formatDateTimeForApi(_reminderDate!, _reminderTime!);
    }

    final deadline = _formatDateTimeForApi(_deadlineDate!, _deadlineTime!);

    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic> result;

    if (_isEditMode) {
      final idTugas = int.tryParse(widget.task?['id_tugas'].toString() ?? '');

      if (idTugas == null) {
        _showMessage('ID tugas tidak ditemukan.');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      result = await _authService.updateTugas(
        idTugas: idTugas,
        idMataKuliah: _selectedMataKuliahId!,
        judulTugas: judul,
        deskripsi: deskripsi,
        deadline: deadline,
        prioritas: _selectedPrioritas,
        status: _selectedStatus,
        reminderAt: reminderAt,
      );
    } else {
      result = await _authService.createTugas(
        idMataKuliah: _selectedMataKuliahId!,
        judulTugas: judul,
        deskripsi: deskripsi,
        deadline: deadline,
        prioritas: _selectedPrioritas,
        status: _selectedStatus,
        reminderAt: reminderAt,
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
                ? 'Tugas berhasil diperbarui.'
                : 'Tugas berhasil ditambahkan.'),
      );

      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menyimpan tugas.');
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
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
    final title = _isEditMode ? 'Edit Task' : 'Add Task';
    final subtitle =
        _isEditMode ? 'Update your assignment.' : 'Create a new assignment.';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: _isLoadingCourses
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
                    _buildTopBar(),
                    const SizedBox(height: 34),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111111),
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildMainForm(),
                    const SizedBox(height: 20),
                    _buildOptionSection(),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitTask,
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
                                _isEditMode ? 'Update Task' : 'Save Task',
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
          _buildCourseDropdown(),
          const SizedBox(height: 16),
          _buildTextInput(
            label: 'Judul Tugas',
            hint: 'Membuat laporan REST API',
            controller: _judulController,
            icon: Icons.task_alt_outlined,
          ),
          _buildDescriptionInput(),
          Row(
            children: [
              Expanded(
                child: _buildDateSelector(
                  label: 'Tanggal Deadline',
                  value: _formatDate(_deadlineDate),
                  onTap: () => _pickDate(isReminder: false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateSelector(
                  label: 'Jam Deadline',
                  value: _formatTime(_deadlineTime),
                  onTap: () => _pickTime(isReminder: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildDateSelector(
                  label: 'Tanggal Reminder',
                  value: _formatDate(_reminderDate),
                  onTap: () => _pickDate(isReminder: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateSelector(
                  label: 'Jam Reminder',
                  value: _formatTime(_reminderTime),
                  onTap: () => _pickTime(isReminder: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCourseDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mata Kuliah',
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
              value: _selectedMataKuliahId,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: _courses.map((course) {
                final id = int.tryParse(course['id_mata_kuliah'].toString());

                return DropdownMenuItem<int>(
                  value: id,
                  child: Text(
                    course['nama_mata_kuliah']?.toString() ?? 'Mata Kuliah',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedMataKuliahId = value;
                });
              },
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

  Widget _buildDescriptionInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _deskripsiController,
              maxLines: 4,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.notes_outlined,
                  color: primaryColor,
                ),
                hintText: 'Tuliskan detail tugas...',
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

  Widget _buildDateSelector({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final isPlaceholder = value == 'Pilih tanggal' || value == 'Pilih jam';

    return Column(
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
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_outlined,
                  color: primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: isPlaceholder
                          ? const Color(0xFF6F7585)
                          : const Color(0xFF111111),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionSection() {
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
          _buildPrioritySelector(),
          const SizedBox(height: 20),
          _buildStatusSelector(),
        ],
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prioritas',
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF555555),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildChoiceChip('rendah', 'Ringan'),
            const SizedBox(width: 10),
            _buildChoiceChip('sedang', 'Normal'),
            const SizedBox(width: 10),
            _buildChoiceChip('tinggi', 'Penting'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF555555),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildStatusChip('belum', 'Belum'),
            _buildStatusChip('proses', 'Proses'),
            _buildStatusChip('selesai', 'Selesai'),
            _buildStatusChip('terlambat', 'Terlambat'),
          ],
        ),
      ],
    );
  }

  Widget _buildChoiceChip(String value, String label) {
    final isSelected = _selectedPrioritas == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPrioritas = value;
          });
        },
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? softGreen : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? primaryColor : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? primaryColor : const Color(0xFF333333),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String value, String label) {
    final isSelected = _selectedStatus == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStatus = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected ? softGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? primaryColor : const Color(0xFF333333),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}