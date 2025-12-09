import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart'; // 📌 이 파일이 lib/models/ 안에 꼭 있어야 합니다!

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _isLoginMode = true;
  bool _isLoading = false;
  String _errorMessage = '';

  final AuthService _authService = AuthService();

  void _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (_isLoginMode) {
        // [로그인]
        await _authService.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        // [회원가입]
        if (_nameController.text.isEmpty) {
          throw Exception('이름을 입력해주세요.');
        }

        // ⚠️ UserMode 에러가 계속 나면, 이 부분 확인이 필요합니다.
        // 일단 형 코드 구조상 UserMode.normal을 쓰는 게 맞습니다.
        await _authService.signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _nameController.text.trim(),
          UserMode.normal, // 📌 여기서 에러 나면 models 폴더 확인!
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _googleLogin() async {
    setState(() => _isLoading = true);
    try {
      // ⚠️ [수정됨] 괄호 안을 완전히 비웠습니다! (에러 원인 제거)
      await _authService.signInWithGoogle();
    } catch (e) {
      setState(() {
        _errorMessage = "구글 로그인 실패: ${e.toString()}";
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF121212);
    const primaryColor = Color(0xFF81C784);
    const textColor = Colors.white;
    const inputFillColor = Color(0xFF1E1E1E);

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'DayZip',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'RoundFont',
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '당신의 하루를 꼬박꼬박 기록하세요',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 40),
              if (_errorMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.redAccent),
                  ),
                  child: Text(
                    _errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              if (!_isLoginMode)
                _buildTextField(
                  controller: _nameController,
                  hint: '이름 (닉네임)',
                  icon: Icons.person,
                  fillColor: inputFillColor,
                  textColor: textColor,
                ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _emailController,
                hint: '이메일',
                icon: Icons.email,
                inputType: TextInputType.emailAddress,
                fillColor: inputFillColor,
                textColor: textColor,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _passwordController,
                hint: '비밀번호 (6자리 이상)',
                icon: Icons.lock,
                isPassword: true,
                fillColor: inputFillColor,
                textColor: textColor,
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : Text(
                          _isLoginMode ? '로그인' : '회원가입 완료',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _googleLogin,
                icon: const Icon(Icons.g_mobiledata, size: 30),
                label: const Text('Google로 계속하기'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.grey),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLoginMode ? '계정이 없으신가요? ' : '이미 계정이 있으신가요? ',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLoginMode = !_isLoginMode;
                        _errorMessage = '';
                      });
                    },
                    child: Text(
                      _isLoginMode ? '회원가입' : '로그인',
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color fillColor,
    required Color textColor,
    bool isPassword = false,
    TextInputType inputType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: inputType,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF81C784), width: 1.5),
        ),
      ),
    );
  }
}
