import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import 'dashboard_screen.dart';
import 'register_screen.dart';

/// หน้าที่ 2: LOGIN — เข้าสู่ระบบ
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _loading = false;
  String? _msg;
  bool _msgIsError = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _msg = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final result = await ApiService.instance.login(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
      setState(() {
        _msg = 'เข้าสู่ระบบสำเร็จ!';
        _msgIsError = false;
      });
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DashboardScreen(user: result.user)),
      );
    } on ApiException catch (e) {
      setState(() {
        _msg = e.message;
        _msgIsError = true;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.of(context).size.width < 400;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        titleSpacing: 12,
        title: BrandLogo(
          compact: isNarrow,
          onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const RegisterScreen()),
            ),
            child: const Text('สมัครสมาชิก'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.fromLTRB(32, 36, 32, 30),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(4),
                border: const Border(left: BorderSide(color: AppColors.brass, width: 6)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 30, offset: const Offset(0, 10)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'ยินดีต้อนรับกลับ',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, letterSpacing: 2, color: AppColors.brass),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'เข้าสู่ระบบ',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.greenDeep),
                    ),
                    const SizedBox(height: 6),
                    const Text('เข้าใช้งานเล่มบัญชีของคุณ', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                    const SizedBox(height: 24),
                    FormMessage(text: _msg, isError: _msgIsError),
                    const Text('อีเมล', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'you@example.com'),
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 18),
                    const Text('รหัสผ่าน', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'รหัสผ่านของคุณ'),
                      validator: (v) => Validators.notEmpty(v, 'กรุณากรอกรหัสผ่าน'),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleLogin,
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('เข้าสู่ระบบ'),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text('ยังไม่มีบัญชี? ', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            ),
                            child: const Text(
                              'สมัครสมาชิก',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.greenDeep),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
