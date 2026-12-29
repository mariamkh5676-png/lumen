import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;

  static const _errors = {
    'errLogin': 'الإيميل أو كلمة السر غلط',
    'errEmail': 'الإيميل مش مكتوب صح',
    'errEmailUsed': 'الإيميل ده متسجل قبل كده',
    'errPassword': 'كلمة السر ضعيفة',
    'errNetwork': 'اتأكدي من النت',
    'errTooMany': 'محاولات كتير، استني شوية',
    'errUnknown': 'حصلت مشكلة، جربي تاني',
  };

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      if (_isRegister) {
        await authService.register(_name.text, _email.text, _password.text);
      } else {
        await authService.login(_email.text, _password.text);
      }
    } on AuthFailure catch (e) {
      _show(messenger, _errors[e.messageKey] ?? e.messageKey);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_email.text.contains('@')) {
      _show(messenger, 'اكتبي الإيميل الأول');
      return;
    }
    try {
      await authService.sendResetLink(_email.text);
      _show(messenger, 'لو الإيميل متسجل، هيوصلك لينك');
    } on AuthFailure catch (e) {
      _show(messenger, _errors[e.messageKey] ?? e.messageKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text('Lumen', style: TextStyle(fontSize: 36)),
                    const SizedBox(height: 24),
                    if (_isRegister)
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'الاسم'),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'اكتبي الاسم' : null,
                      ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'الإيميل'),
                      validator: (v) =>
                          v!.contains('@') ? null : 'اكتبي إيميل صح',
                    ),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration:
                          const InputDecoration(labelText: 'كلمة السر'),
                      validator: (v) =>
                          v!.length >= 6 ? null : '6 حروف على الأقل',
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: Text(_isRegister ? 'إنشاء حساب' : 'دخول'),
                    ),
                    if (!_isRegister)
                      TextButton(
                        onPressed: _resetPassword,
                        child: const Text('نسيت كلمة السر؟'),
                      ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _isRegister = !_isRegister),
                      child: Text(_isRegister ? 'عندي حساب' : 'حساب جديد'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}