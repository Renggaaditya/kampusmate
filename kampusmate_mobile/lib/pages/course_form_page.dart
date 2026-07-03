import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class CourseFormPage extends StatefulWidget {
  final Map<String, dynamic>? course;

  const CourseFormPage({
    super.key,
    this.course,
  });

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _namaMataKuliahController =
      TextEditingController();
  final TextEditingController _namaDosenController = TextEditingController();
  final TextEditingController _ruanganController = TextEditingController();

  String _selectedHari = 'Senin';
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  String _selectedColor = '#2196F3';

  bool _isLoading = false;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  final List<String> _hariList = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  final List<Map<String, dynamic>> _colorOptions = [
    {
      'label': 'Biru',
      'value': '#2196F3',
      'color': Color(0xFF2196F3),
    },
    {
      'label': 'Hijau',
      'value': '#4CAF50',
      'color': Color(0xFF4CAF50),
    },
    {
      'label': 'Ungu',
      'value': '#9C27B0',
      'color': Color(0xFF9C27B0),
    },
    {
      'label': 'Oranye',
      'value': '#FF9800',
      'color': Color(0xFFFF9800),
    },
    {
      'label': 'Merah',
      'value': '#F44336',
      'color': Color(0xFFF44336),
    },
  ];

  bool get _isEditMode => widget.course != null;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final course = widget.course!;

      _namaMataKuliahController.text =
          course['nama_mata_kuliah']?.toString() ?? '';
      _namaDosenController.text = course['nama_dosen']?.toString() ?? '';
      _ruanganController.text = course['ruangan']?.toString() ?? '';

      _selectedHari = course['hari']?.toString() ?? 'Senin';
      _selectedColor = course['warna_label']?.toString() ?? '#2196F3';

      _jamMulai = _parseTimeOfDay(course['jam_mulai']?.toString());
      _jamSelesai = _parseTimeOfDay(course['jam_selesai']?.toString());
    }
  }

  TimeOfDay? _parseTimeOfDay(String? time) {
    if (time == null || time.isEmpty) return null;

    final parts = time.split(':');

    if (parts.length < 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null) return null;

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTimeForApi(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');

  return '$hour:$minute';
}

  String _formatTimeForDisplay(TimeOfDay? time) {
    if (time == null) return 'Pilih jam';

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  Future<void> _pickTime({
    required bool isStartTime,
  }) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: isStartTime
          ? (_jamMulai ?? const TimeOfDay(hour: 8, minute: 0))
          : (_jamSelesai ?? const TimeOfDay(hour: 10, minute: 0)),
    );

    if (selectedTime == null) return;

    setState(() {
      if (isStartTime) {
        _jamMulai = selectedTime;
      } else {
        _jamSelesai = selectedTime;
      }
    });
  }

  Future<void> _submitCourse() async {
    final namaMataKuliah = _namaMataKuliahController.text.trim();
    final namaDosen = _namaDosenController.text.trim();
    final ruangan = _ruanganController.text.trim();

    if (namaMataKuliah.isEmpty) {
      _showMessage('Nama mata kuliah wajib diisi.');
      return;
    }

    if (namaMataKuliah.length < 3) {
      _showMessage('Nama mata kuliah minimal 3 karakter.');
      return;
    }

    if (namaDosen.isEmpty) {
      _showMessage('Nama dosen wajib diisi.');
      return;
    }

    if (_jamMulai == null) {
      _showMessage('Jam mulai wajib dipilih.');
      return;
    }

    if (_jamSelesai == null) {
      _showMessage('Jam selesai wajib dipilih.');
      return;
    }

    final mulaiMenit = (_jamMulai!.hour * 60) + _jamMulai!.minute;
    final selesaiMenit = (_jamSelesai!.hour * 60) + _jamSelesai!.minute;

    if (selesaiMenit <= mulaiMenit) {
      _showMessage('Jam selesai harus lebih besar dari jam mulai.');
      return;
    }

    if (ruangan.isEmpty) {
      _showMessage('Ruangan wajib diisi.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic> result;

    if (_isEditMode) {
      final id = widget.course?['id_mata_kuliah'];

      if (id == null) {
        _showMessage('ID mata kuliah tidak ditemukan.');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      result = await _authService.updateMataKuliah(
        idMataKuliah: int.parse(id.toString()),
        namaMataKuliah: namaMataKuliah,
        namaDosen: namaDosen,
        hari: _selectedHari,
        jamMulai: _formatTimeForApi(_jamMulai!),
        jamSelesai: _formatTimeForApi(_jamSelesai!),
        ruangan: ruangan,
        warnaLabel: _selectedColor,
      );
    } else {
      result = await _authService.createMataKuliah(
        namaMataKuliah: namaMataKuliah,
        namaDosen: namaDosen,
        hari: _selectedHari,
        jamMulai: _formatTimeForApi(_jamMulai!),
        jamSelesai: _formatTimeForApi(_jamSelesai!),
        ruangan: ruangan,
        warnaLabel: _selectedColor,
      );
    }

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
      _showMessage(
        result['message'] ??
            (_isEditMode
                ? 'Mata kuliah berhasil diperbarui.'
                : 'Mata kuliah berhasil ditambahkan.'),
      );

      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menyimpan mata kuliah.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _namaMataKuliahController.dispose();
    _namaDosenController.dispose();
    _ruanganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditMode ? 'Edit Course' : 'Add Course';
    final subtitle = _isEditMode
        ? 'Update your course information.'
        : 'Create a new subject for your schedule.';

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

              _buildSectionCard(
                children: [
                  _buildTextInput(
                    label: 'Nama Mata Kuliah',
                    hint: 'Pemrograman Mobile Lintas Platform',
                    controller: _namaMataKuliahController,
                    icon: Icons.menu_book_outlined,
                  ),
                  _buildTextInput(
                    label: 'Nama Dosen',
                    hint: 'Mochammad Agus Idris',
                    controller: _namaDosenController,
                    icon: Icons.person_outline,
                  ),
                  _buildHariDropdown(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTimeSelector(
                          label: 'Jam Mulai',
                          value: _formatTimeForDisplay(_jamMulai),
                          onTap: () {
                            _pickTime(isStartTime: true);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTimeSelector(
                          label: 'Jam Selesai',
                          value: _formatTimeForDisplay(_jamSelesai),
                          onTap: () {
                            _pickTime(isStartTime: false);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _buildTextInput(
                    label: 'Ruangan',
                    hint: 'Lab Komputer',
                    controller: _ruanganController,
                    icon: Icons.location_on_outlined,
                    bottomMargin: 0,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildColorSection(),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitCourse,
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
                          _isEditMode ? 'Update Course' : 'Save Course',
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
          'Courses',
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

  Widget _buildSectionCard({
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildTextInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    double bottomMargin = 14,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin),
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
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF111111),
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  icon,
                  color: const Color(0xFF5A5F6B),
                  size: 22,
                ),
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFF6F7585),
                  fontSize: 16,
                ),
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

  Widget _buildHariDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hari',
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
            child: DropdownButton<String>(
              value: _selectedHari,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: _hariList.map((hari) {
                return DropdownMenuItem<String>(
                  value: hari,
                  child: Text(
                    hari,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedHari = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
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
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  color: primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: value == 'Pilih jam'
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

  Widget _buildColorSection() {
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
            'Warna Label',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _colorOptions.map((item) {
              final isSelected = _selectedColor == item['value'];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = item['value'];
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? softGreen : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? primaryColor : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: item['color'],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item['label'],
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? primaryColor
                              : const Color(0xFF333333),
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}