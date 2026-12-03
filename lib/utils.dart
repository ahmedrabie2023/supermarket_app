import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const paymentLabels = {
  'cash': 'الدفع عند الاستلام',
  'vodafone': 'فودافون كاش',
  'instapay': 'إنستاباي',
  'bank': 'تحويل بنكي',
};

String shortId(String id) => id.length >= 5 ? id.substring(0, 5).toUpperCase() : id.toUpperCase();

String fmtDate(dynamic ts) {
  if (ts is! Timestamp) return '';
  final d = ts.toDate().toLocal();
  String t(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${t(d.month)}-${t(d.day)}  ${t(d.hour)}:${t(d.minute)}';
}

String fmtMoney(dynamic v) {
  final n = (v is num) ? v.toDouble() : 0.0;
  return n.toStringAsFixed(n % 1 == 0 ? 0 : 2);
}

// رقم موبايل مصري -> رابط واتساب
String waLink(String phone, String text) {
  var p = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (p.startsWith('0')) p = '20${p.substring(1)}';
  return 'https://wa.me/$p?text=${Uri.encodeComponent(text)}';
}

Color statusColor(String s) {
  switch (s) {
    case 'تم التسليم':
      return Colors.green;
    case 'ملغي':
      return Colors.red;
    case 'خرج للتوصيل':
      return Colors.blue;
    case 'قيد التجهيز':
      return Colors.orange;
    default:
      return Colors.grey;
  }
}
