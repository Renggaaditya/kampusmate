import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class NoteFormPage extends StatefulWidget {
  final Map<String, dynamic>? note;

  const NoteFormPage({
    super.key,
    this.note,
  });

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingCourses = true;
  bool _isFavorite = false;

  List<dynamic> _courses = [];
  int? _selectedMataKuliahId;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF3F0F2);
  final Color softGreen = const Color(0xFFD6EFE5);

  bool get _isEditMode => widget.note != null;

  @override
  void initState() {
    super.initState();
    _loadCourses();

    if (_isEditMode) {
      final note = widget.note!;

      _titleController.text = note['judul_catatan']?.toString() ?? '';
      _contentController.text = note['isi_catatan']?.toString() ?? '';

      _selectedMataKuliahId =
          int.tryParse(note['id_mata_kuliah']?.toString() ?? '');

      _isFavorite = _parseBool(note['is_favorite']);
    }
  }

  bool _parseBool(dynamic value) {
    return value == true ||
        value == 1 ||
        value.toString() == '1' ||
        value.toString().toLowerCase() == 'true';
  }

void _insertTextAtCursor(String textToInsert) {

  final text = _contentController.text;

  final selection = _contentController.selection;

  if (!selection.isValid) {

    _contentController.text += textToInsert;

    _contentController.selection = TextSelection.fromPosition(

      TextPosition(offset: _contentController.text.length),

    );

    setState(() {});

    return;

  }

  final start = selection.start;

  final end = selection.end;

  final newText = text.replaceRange(start, end, textToInsert);

  _contentController.text = newText;

  _contentController.selection = TextSelection.fromPosition(

    TextPosition(offset: start + textToInsert.length),

  );

  setState(() {});

}

void _makeBold() {

  final text = _contentController.text;

  final selection = _contentController.selection;

  if (!selection.isValid || selection.start == selection.end) {

    _insertTextAtCursor('**teks tebal**');

    return;

  }

  final selectedText = text.substring(selection.start, selection.end);

  final newText = text.replaceRange(

    selection.start,

    selection.end,

    '**$selectedText**',

  );

  _contentController.text = newText;

  _contentController.selection = TextSelection.fromPosition(

    TextPosition(offset: selection.start + selectedText.length + 4),

  );

  setState(() {});

}

void _addBulletPoint() {

  _insertTextAtCursor('\n- ');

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

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (_selectedMataKuliahId == null) {
      _showMessage('Mata kuliah wajib dipilih.');
      return;
    }

    if (title.isEmpty) {
      _showMessage('Judul catatan wajib diisi.');
      return;
    }

    if (title.length < 3) {
      _showMessage('Judul catatan minimal 3 karakter.');
      return;
    }

    if (content.isEmpty) {
      _showMessage('Isi catatan wajib diisi.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic> result;

    if (_isEditMode) {
      final idCatatan =
          int.tryParse(widget.note?['id_catatan']?.toString() ?? '');

      if (idCatatan == null) {
        _showMessage('ID catatan tidak ditemukan.');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      result = await _authService.updateCatatan(
        idCatatan: idCatatan,
        idMataKuliah: _selectedMataKuliahId!,
        judulCatatan: title,
        isiCatatan: content,
        isFavorite: _isFavorite,
      );
    } else {
      result = await _authService.createCatatan(
        idMataKuliah: _selectedMataKuliahId!,
        judulCatatan: title,
        isiCatatan: content,
        isFavorite: _isFavorite,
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
                ? 'Catatan berhasil diperbarui.'
                : 'Catatan berhasil ditambahkan.'),
      );

      Navigator.pop(context, true);
    } else {
      _showMessage(result['message'] ?? 'Gagal menyimpan catatan.');
    }
  }

  int _wordCount() {
    final text = _contentController.text.trim();

    if (text.isEmpty) return 0;

    return text.split(RegExp(r'\s+')).length;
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
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = _isEditMode ? 'Edit Note' : 'Add Note';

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
                    _buildTopBar(pageTitle),
                    const SizedBox(height: 30),
                    _buildTitleInput(),
                    const SizedBox(height: 16),
                    _buildCourseFavoriteCard(),
                    const SizedBox(height: 24),
                    _buildCategoryPreview(),
                    const SizedBox(height: 18),
                    _buildContentInput(),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveNote,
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
                                _isEditMode ? 'Update Note' : 'Save Note',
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

  Widget _buildTopBar(String title) {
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
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            color: Color(0xFF111111),
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _isLoading ? null : _saveNote,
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

  Widget _buildTitleInput() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _titleController,
        style: const TextStyle(
          fontSize: 22,
          color: Color(0xFF111111),
          fontWeight: FontWeight.w800,
        ),
        decoration: const InputDecoration(
          hintText: 'Enter note title...',
          hintStyle: TextStyle(
            fontSize: 22,
            color: Color(0xFF9B9B9B),
            fontWeight: FontWeight.w800,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildCourseFavoriteCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: softGreen,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.school_outlined,
                    color: primaryColor,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildCourseDropdown(),
                ),
              ],
            ),
          ),
          Container(
            height: 1,
            color: const Color(0xFFE3DFE3),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                const Icon(
                  Icons.star_border_rounded,
                  color: Color(0xFF111111),
                  size: 28,
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Add to Favorites',
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF111111),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Switch(
                  value: _isFavorite,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    setState(() {
                      _isFavorite = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseDropdown() {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: _selectedMataKuliahId,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        items: _courses.map((course) {
          final id = int.tryParse(course['id_mata_kuliah'].toString());

          return DropdownMenuItem<int>(
            value: id,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'COURSE',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF5D6368),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  course['nama_mata_kuliah']?.toString() ?? 'Select Course',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        selectedItemBuilder: (context) {
          return _courses.map((course) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'COURSE',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF5D6368),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  course['nama_mata_kuliah']?.toString() ?? 'Select Course',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            );
          }).toList();
        },
        onChanged: (value) {
          setState(() {
            _selectedMataKuliahId = value;
          });
        },
      ),
    );
  }

  Widget _buildCategoryPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NOTE CATEGORY',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF5D6368),
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildCategoryChip('Lecture'),
            _buildCategoryChip('Research'),
            _buildCategoryChip('Summary'),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFD5D8D6),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          color: Color(0xFF333333),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildContentInput() {
    return Container(
      width: double.infinity,
      height: 310,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE3DFE3),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: _contentController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (_) {
                setState(() {});
              },
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF111111),
                height: 1.4,
              ),
              decoration: const InputDecoration(
                hintText: 'Start typing your notes here...',
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6F7585),
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          Container(
            height: 1,
            color: const Color(0xFFE3DFE3),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
  onTap: _addBulletPoint,
  child: Icon(
    Icons.format_list_bulleted_rounded,
    color: Colors.grey.shade700,
    size: 22,
  ),
),
const SizedBox(width: 20),
GestureDetector(
  onTap: _makeBold,
  child: Icon(
    Icons.format_bold_rounded,
    color: Colors.grey.shade700,
    size: 22,
  ),
),
              const Spacer(),
              Text(
                '${_wordCount()} words',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF5D6368),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}