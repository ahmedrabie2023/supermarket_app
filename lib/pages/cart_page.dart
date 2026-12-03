import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:provider/provider.dart';
import '../services/cart.dart';
import '../services/db.dart';
import '../utils.dart';
import 'auth_page.dart';
import 'order_details_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  String? _locationUrl;
  String _payment = 'cash';
  bool _busy = false, _locating = false;
  Map<String, dynamic> _settings = {};

  @override
  void initState() {
    super.initState();
    Db.paymentSettings().then((s) {
      if (mounted) setState(() => _settings = s);
    }).catchError((_) {});
    Db.myProfile().then((p) {
      if (mounted && _phone.text.isEmpty) _phone.text = (p['phone'] ?? '').toString();
    }).catchError((_) {});
  }

  void _snack(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  List<MapEntry<String, String>> get _methods {
    bool has(String k) => (_settings[k] ?? '').toString().trim().isNotEmpty;
    return [
      MapEntry('cash', paymentLabels['cash']!),
      if (has('vodafone')) MapEntry('vodafone', paymentLabels['vodafone']!),
      if (has('instapay')) MapEntry('instapay', paymentLabels['instapay']!),
      if (has('bankAccount')) MapEntry('bank', paymentLabels['bank']!),
    ];
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw 'شغّل خدمة الموقع (GPS) من الموبايل';
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw 'لازم تسمح للتطبيق بالوصول للموقع';
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      if (mounted) setState(() => _locationUrl = 'https://www.google.com/maps?q=${pos.latitude},${pos.longitude}');
    } catch (e) {
      _snack('تعذر تحديد الموقع: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _order(Cart cart) async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage()));
      return;
    }
    if (_address.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      _snack('اكتب العنوان ورقم الموبايل');
      return;
    }
    setState(() => _busy = true);
    try {
      final profile = await Db.myProfile();
      final id = await Db.placeOrder({
        'uid': u.uid,
        'name': (profile['name'] ?? u.email ?? '').toString(),
        'address': _address.text.trim(),
        'phone': _phone.text.trim(),
        'locationUrl': _locationUrl ?? '',
        'notes': _notes.text.trim(),
        'paymentMethod': _payment,
        'paymentStatus': 'غير مدفوع',
        'total': cart.total,
        'status': 'جديد',
        'createdAt': FieldValue.serverTimestamp(),
        'items': [for (final i in cart.items) {'id': i.p.id, 'name': i.p.name, 'price': i.p.price, 'qty': i.qty}],
      });
      cart.clear();
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => OrderDetailsPage(orderId: id, justPlaced: true)));
    } catch (e) {
      _snack('$e');
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final title = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('السلة')),
      body: cart.items.isEmpty
          ? const Center(child: Text('السلة فاضية'))
          : ListView(padding: const EdgeInsets.all(14), children: [
              for (final i in cart.items)
                Card(
                  elevation: 0,
                  color: Colors.white,
                  child: ListTile(
                    title: Text(i.p.name),
                    subtitle: Text('${fmtMoney(i.p.price * i.qty)} ج.م'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => cart.remove(i.p)),
                      Text('${i.qty}'),
                      IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => cart.add(i.p)),
                    ]),
                  ),
                ),
              const SizedBox(height: 14),
              Text('بيانات التوصيل', style: title),
              const SizedBox(height: 8),
              TextField(controller: _address, maxLines: 2, decoration: const InputDecoration(labelText: 'العنوان بالتفصيل')),
              const SizedBox(height: 10),
              TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الموبايل')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _locating ? null : _locate,
                icon: _locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(_locationUrl == null ? Icons.my_location : Icons.check_circle, color: _locationUrl == null ? null : Colors.green),
                label: Text(_locationUrl == null ? 'حدد موقعي الحالي على الخريطة' : 'تم تحديد موقعك ✅ (اضغط للتحديث)'),
              ),
              const SizedBox(height: 10),
              TextField(controller: _notes, decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
              const SizedBox(height: 18),
              Text('طريقة الدفع', style: title),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final m in _methods)
                  ChoiceChip(label: Text(m.value), selected: _payment == m.key, onSelected: (_) => setState(() => _payment = m.key)),
              ]),
              if (_payment != 'cash')
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('هتظهرلك بيانات التحويل بعد تأكيد الطلب.', style: TextStyle(color: Colors.grey)),
                ),
              const Divider(height: 32),
              Text('الإجمالي: ${fmtMoney(cart.total)} ج.م', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : () => _order(cart),
                child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('تأكيد الطلب'),
              ),
            ]),
    );
  }
}
