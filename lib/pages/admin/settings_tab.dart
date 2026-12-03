import 'package:flutter/material.dart';
import '../../services/db.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});
  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  static const _fields = {
    'whatsapp': 'رقم واتساب المحل (لاستقبال إيصالات التحويل)',
    'vodafone': 'رقم فودافون كاش',
    'instapay': 'عنوان إنستاباي (أو رقم)',
    'bankName': 'اسم البنك',
    'bankHolder': 'اسم صاحب الحساب',
    'bankAccount': 'رقم الحساب / IBAN',
    'payNote': 'ملاحظة تظهر للعميل (اختياري)',
  };
  final _c = {for (final k in _fields.keys) k: TextEditingController()};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Db.paymentSettings().then((s) {
      for (final k in _fields.keys) {
        _c[k]!.text = (s[k] ?? '').toString();
      }
      if (mounted) setState(() {});
    }).catchError((_) {});
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await Db.savePaymentSettings({for (final k in _fields.keys) k: _c[k]!.text.trim()});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات ✅')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الحفظ: $e'), duration: const Duration(seconds: 8)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('وسائل الدفع الإلكتروني', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        const Text('الوسيلة اللي تسيبها فاضية مش هتظهر للعميل. الدفع عند الاستلام متاح دايماً.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 12),
        for (final e in _fields.entries) ...[
          TextField(controller: _c[e.key], decoration: InputDecoration(labelText: e.value)),
          const SizedBox(height: 10),
        ],
        FilledButton.icon(onPressed: _busy ? null : _save, icon: const Icon(Icons.save), label: const Text('حفظ الإعدادات')),
      ]);
}
