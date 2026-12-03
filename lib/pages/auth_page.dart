import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/db.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _email = TextEditingController(), _pass = TextEditingController(),
      _name = TextEditingController(), _phone = TextEditingController();
  bool _register = false, _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (_register) {
        final cred = await auth.createUserWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
        await Db.createUserDoc(cred.user!, _name.text.trim(), _phone.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(email: _email.text.trim(), password: _pass.text);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'حصل خطأ')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final m = ScaffoldMessenger.of(context);
    if (_email.text.trim().isEmpty) {
      m.showSnackBar(const SnackBar(content: Text('اكتب الإيميل الأول')));
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _email.text.trim());
      m.showSnackBar(const SnackBar(content: Text('تم إرسال رابط تغيير كلمة المرور على الإيميل')));
    } on FirebaseAuthException catch (e) {
      m.showSnackBar(SnackBar(content: Text(e.message ?? 'حصل خطأ')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_register ? 'حساب جديد' : 'تسجيل الدخول')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          if (_register) ...[
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الموبايل')),
          ],
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
          TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : _submit, child: Text(_register ? 'إنشاء حساب' : 'دخول')),
          if (!_register) TextButton(onPressed: _reset, child: const Text('نسيت كلمة المرور؟')),
          TextButton(onPressed: () => setState(() => _register = !_register),
              child: Text(_register ? 'عندي حساب' : 'مستخدم جديد؟ سجّل')),
        ]),
      );
}
