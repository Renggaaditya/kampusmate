import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _jurusanController = TextEditingController();
  final TextEditingController _kampusController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();

  int _selectedSemester = 1;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _agreeTerms = false;

  final Color primaryColor = const Color(0xFF4F6F61);
  final Color backgroundColor = const Color(0xFFFAF7FA);
  final Color cardColor = const Color(0xFFF0ECEF);

  Future<void> _register() async {
    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final nim = _nimController.text.trim();
    final jurusan = _jurusanController.text.trim();
    final kampus = _kampusController.text.trim();
    final noHp = _noHpController.text.trim();

    if (nama.isEmpty) {
      _showMessage('Nama lengkap wajib diisi.');
      return;
    }

    if (nama.length < 3) {
      _showMessage('Nama lengkap minimal 3 karakter.');
      return;
    }

    if (email.isEmpty) {
      _showMessage('Email wajib diisi.');
      return;
    }

    if (!_isValidEmail(email)) {
      _showMessage('Format email tidak valid. Contoh: nama@email.com');
      return;
    }

    if (password.isEmpty) {
      _showMessage('Password wajib diisi.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password minimal 6 karakter.');
      return;
    }

    if (noHp.isEmpty) {
      _showMessage('Nomor HP wajib diisi.');
      return;
    }

    if (!_isValidPhone(noHp)) {
      _showMessage('Nomor HP tidak valid. Gunakan angka 10-15 digit.');
      return;
    }

    if (kampus.isEmpty) {
      _showMessage('Nama kampus wajib diisi.');
      return;
    }

    if (nim.isEmpty) {
      _showMessage('NIM wajib diisi.');
      return;
    }

    if (nim.length < 4) {
      _showMessage('NIM terlalu pendek.');
      return;
    }

    if (!_isOnlyNumber(nim)) {
      _showMessage('NIM hanya boleh berisi angka.');
      return;
    }

    if (jurusan.isEmpty) {
      _showMessage('Jurusan wajib diisi.');
      return;
    }

    if (!_agreeTerms) {
      _showMessage('Setujui syarat dan ketentuan terlebih dahulu.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await _authService.register(
      namaLengkap: nama,
      email: email,
      password: password,
      nim: nim,
      jurusan: jurusan,
      semester: _selectedSemester,
      kampus: kampus,
      noHp: noHp,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success'] == true) {
  _showMessage('Register berhasil. Silakan login.');

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginPage(),
    ),
    (route) => false,
  );
} else {
  _showMessage(result['message'] ?? 'Register gagal.');
}
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    );

    return emailRegex.hasMatch(email);
  }

  bool _isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^[0-9]{10,15}$');

    return phoneRegex.hasMatch(phone);
  }

  bool _isOnlyNumber(String value) {
    final numberRegex = RegExp(r'^[0-9]+$');

    return numberRegex.hasMatch(value);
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
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nimController.dispose();
    _jurusanController.dispose();
    _kampusController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),

              const SizedBox(height: 34),

              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111111),
                  letterSpacing: -0.8,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Join KampusMate and organize your student life.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),

              const SizedBox(height: 34),

              _buildSectionCard(
                children: [
                  _buildTextInput(
                    label: 'Nama Lengkap',
                    hint: 'Rengga Aditya Putra',
                    controller: _namaController,
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.name,
                  ),
                  _buildTextInput(
                    label: 'Email',
                    hint: 'rengga@gmail.com',
                    controller: _emailController,
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _buildTextInput(
                    label: 'Password',
                    hint: 'Minimal 6 karakter',
                    controller: _passwordController,
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  _buildTextInput(
                    label: 'Nomor HP',
                    hint: '08123456789',
                    controller: _noHpController,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              _buildSectionCard(
                children: [
                  _buildTextInput(
                    label: 'Nama Kampus',
                    hint: 'Universitas Dipa Makassar',
                    controller: _kampusController,
                    icon: Icons.account_balance_outlined,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildTextInput(
                          label: 'NIM',
                          hint: '232123',
                          controller: _nimController,
                          icon: Icons.badge_outlined,
                          keyboardType: TextInputType.number,
                          bottomMargin: 0,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSemesterDropdown(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _buildTextInput(
                    label: 'Jurusan',
                    hint: 'Teknik Informatika',
                    controller: _jurusanController,
                    icon: Icons.menu_book_outlined,
                    bottomMargin: 0,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: _agreeTerms,
                      activeColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _agreeTerms = value ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Dengan membuat akun, kamu menyetujui penggunaan data untuk kebutuhan aplikasi KampusMate.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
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
                      : const Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),

              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                      children: [
                        TextSpan(
                          text: 'Login',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
            Navigator.pop(context);
          },
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Login',
          style: TextStyle(
            fontSize: 15,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w500,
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
    bool obscureText = false,
    Widget? suffixIcon,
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
              obscureText: obscureText,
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
                suffixIcon: suffixIcon,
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

  Widget _buildSemesterDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Semester',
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
              value: _selectedSemester,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: List.generate(14, (index) {
                final semester = index + 1;
                return DropdownMenuItem<int>(
                  value: semester,
                  child: Text(
                    semester.toString(),
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                );
              }),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedSemester = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}