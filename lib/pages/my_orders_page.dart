import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/db.dart';
import '../utils.dart';
import 'auth_page.dart';
import 'order_details_page.dart';

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('طلباتي')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthPage())),
            child: const Text('سجّل دخول لعرض طلباتك'),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('طلباتي')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: Db.myOrders(),
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final docs = s.data!.docs.toList();
          int ms(dynamic t) => t is Timestamp ? t.millisecondsSinceEpoch : DateTime.now().millisecondsSinceEpoch;
          docs.sort((a, b) => ms(b.data()['createdAt']).compareTo(ms(a.data()['createdAt'])));
          if (docs.isEmpty) return const Center(child: Text('لسه معملتش أي طلب'));
          return ListView(padding: const EdgeInsets.all(12), children: [
            for (final d in docs) _tile(context, d),
          ]);
        },
      ),
    );
  }

  Widget _tile(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final o = d.data();
    final status = (o['status'] ?? 'جديد').toString();
    final count = ((o['items'] as List?) ?? []).length;
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsPage(orderId: d.id))),
        title: Text('طلب #${shortId(d.id)} • ${fmtMoney(o['total'])} ج.م', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${fmtDate(o['createdAt'])}\n$count منتج • ${paymentLabels[o['paymentMethod']] ?? 'الدفع عند الاستلام'}'),
        isThreeLine: true,
        trailing: Chip(label: Text(status), backgroundColor: statusColor(status).withOpacity(.15)),
      ),
    );
  }
}
