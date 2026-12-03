import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class Db {
  static final _f = FirebaseFirestore.instance;

  // ---------- الأقسام ----------
  static Stream<List<String>> categories() => _f
      .collection('categories').orderBy('order').snapshots()
      .map((s) => s.docs.map((d) => d['name'] as String).toList());

  static Future<void> addCategory(String name, int order) =>
      _f.collection('categories').add({'name': name, 'order': order});

  static Future<void> deleteCategory(String name) async {
    final q = await _f.collection('categories').where('name', isEqualTo: name).get();
    for (final d in q.docs) {
      await d.reference.delete();
    }
  }

  // ---------- المنتجات ----------
  static Stream<List<Product>> products({String? category, bool onlyActive = true}) {
    Query<Map<String, dynamic>> q = _f.collection('products');
    if (onlyActive) q = q.where('active', isEqualTo: true);
    if (category != null) q = q.where('category', isEqualTo: category);
    return q.snapshots().map((s) => s.docs.map(Product.fromDoc).toList());
  }

  static Future<void> saveProduct(Product p, {bool isNew = false}) async {
    final col = _f.collection('products');
    final ref = isNew ? col.doc() : col.doc(p.id);
    await ref.set(p.toMap(), SetOptions(merge: true));
  }

  static Future<void> deleteProduct(String id) => _f.collection('products').doc(id).delete();

  // الصور بتتخزن مضغوطة جوه Firestore (مجاني، من غير Storage)
  static Future<String> uploadImage(Uint8List bytes, String name) async {
    if (bytes.length > 600 * 1024) throw Exception('الصورة كبيرة، اختار صورة أصغر');
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  // ---------- المستخدم ----------
  static Future<String> whoAmI() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return 'مش مسجل دخول';
    try {
      final d = await _f.collection('users').doc(u.uid).get();
      if (!d.exists) return 'UID: ${u.uid}\nمستند users بالـ UID ده مش موجود ❌';
      return 'UID: ${u.uid}\nrole = "${d.data()?['role']}" ${d.data()?['role'] == 'admin' ? '✅' : '❌ لازم تبقى admin'}';
    } catch (e) {
      return 'UID: ${u.uid}\nخطأ في قراءة users: $e';
    }
  }

  static Future<String> currentName() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return '';
    try {
      final d = await _f.collection('users').doc(u.uid).get();
      final n = (d.data()?['name'] ?? '').toString();
      return n.isNotEmpty ? n : (u.email ?? '');
    } catch (_) {
      return u.email ?? '';
    }
  }

  static Future<Map<String, dynamic>> myProfile() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return {};
    final d = await _f.collection('users').doc(u.uid).get();
    return d.data() ?? {};
  }

  static Future<bool> isAdmin() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return false;
    final d = await _f.collection('users').doc(u.uid).get();
    return d.data()?['role'] == 'admin';
  }

  static Future<void> createUserDoc(User u, String name, String phone) =>
      _f.collection('users').doc(u.uid).set({'name': name, 'phone': phone, 'role': 'customer'});

  // ---------- الطلبات ----------
  // كل القراءات الأول وبعدين الكتابات (شرط Firestore في الـ transaction)
  static Future<String> placeOrder(Map<String, dynamic> order) {
    return _f.runTransaction<String>((tx) async {
      final items = order['items'] as List;
      final refs = [for (final it in items) _f.collection('products').doc(it['id'])];
      final snaps = [for (final r in refs) await tx.get(r)];
      for (var i = 0; i < items.length; i++) {
        final stock = (((snaps[i].data()?['stock']) ?? 0) as num).toInt();
        if (stock < items[i]['qty']) throw Exception('الكمية غير متاحة: ${items[i]['name']}');
      }
      for (var i = 0; i < items.length; i++) {
        final stock = (((snaps[i].data()?['stock']) ?? 0) as num).toInt();
        tx.update(refs[i], {'stock': stock - (items[i]['qty'] as int)});
      }
      final orderRef = _f.collection('orders').doc();
      tx.set(orderRef, order);
      return orderRef.id;
    });
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> orders() =>
      _f.collection('orders').orderBy('createdAt', descending: true).snapshots();

  // طلبات العميل الحالي (الترتيب بيتم في التطبيق عشان مانحتاجش index)
  static Stream<QuerySnapshot<Map<String, dynamic>>> myOrders() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '-';
    return _f.collection('orders').where('uid', isEqualTo: uid).snapshots();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> orderStream(String id) =>
      _f.collection('orders').doc(id).snapshots();

  // ---------- إعدادات الدفع ----------
  static Future<Map<String, dynamic>> paymentSettings() async {
    final d = await _f.collection('settings').doc('payment').get();
    return d.data() ?? {};
  }

  static Future<void> savePaymentSettings(Map<String, dynamic> m) =>
      _f.collection('settings').doc('payment').set(m, SetOptions(merge: true));
}
