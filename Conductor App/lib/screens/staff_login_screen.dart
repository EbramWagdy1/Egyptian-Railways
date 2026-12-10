import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/api_service.dart';

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final _employeeCodeController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  static const _bgColor = Color(0xFFF3F5F9);
  static const _primaryRed = Color(0xFFD92D2D);
  static const _navy = Color(0xFF0B1F4B);
  static const _iconCircle = Color(0xFFE3ECF8);
  static const _hintColor = Color(0xFF9AA3B2);

  @override
  void dispose() {
    _employeeCodeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    final code = _employeeCodeController.text.trim();
    final password = _passwordController.text;

    if (code.isEmpty || password.isEmpty) {
      _showMessage('من فضلك اكتب كود الموظف والرقم السري');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final token = await ApiService.login(
        employeeCode: code,
        password: password,
      );
      ApiService.setToken(token);

      if (!ApiService.isConductor) {
        ApiService.clearToken();
        if (!mounted) return;
        _showMessage('التطبيق ده مخصص لمفتشي القطارات (الكمسري) فقط');
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.conductorHome);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 48),
                      const Center(
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: _iconCircle,
                          child: Icon(
                            Icons.credit_card_rounded,
                            color: _primaryRed,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'دخول الموظفين',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _buildField(
                        label: 'كود الموظف',
                        controller: _employeeCodeController,
                        hint: 'COND001',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 20),
                      _buildField(
                        label: 'الرقم السري',
                        controller: _passwordController,
                        hint: '••••••',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _primaryRed.withValues(alpha: 0.7),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'تسجيل الدخول',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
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

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF5B6475)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(fontSize: 14, color: _navy),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _hintColor, fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: Icon(icon, color: const Color(0xFF6B7385), size: 20),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: _border(),
            enabledBorder: _border(),
            focusedBorder: _border(color: _primaryRed),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border({Color color = const Color(0xFFE1E5EC)}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );
  }
}
