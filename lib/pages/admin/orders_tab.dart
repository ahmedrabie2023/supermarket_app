import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/db.dart';
import '../../utils.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});
  static const statuses = ['جديد', 'قيد التجهيز', 'خرج للتوصيل', 'تم التسليم', 'ملغي'];
  static const payStatuses = ['غير مدفوع', 'تم الدفع'];

  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: Db.orders(),
        builder: (_, s) {
          if (s.hasError) return Center(child: Text('${s.error}'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          if (s.data!.docs.isEmpty) return const Center(child: Text('لا توجد طلبات'));
          return ListView(padding: const EdgeInsets.all(8), children: [
            for (final d in s.data!.docs) _order(context, d),
          ]);
        },
      );

  Widget _order(BuildContext context, QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final o = d.data();
    final status = (o['status'] ?? 'جديد').toString();
    final pm = (o['paymentMethod'] ?? 'cash').toString();
    final ps = (o['paymentStatus'] ?? 'غير مدفوع').toString();
    final loc = (o['locationUrl'] ?? '').toString();
    final name = (o['name'] ?? '').toString();
    return  Card(
      child: ExpansionTile(
        title: Text('#${shortId(d.id)} • ${fmtMoney(o['total'])} ج.م${name.isEmpty ? '' : ' • $name'}'),
        subtitle: Text('$status • ${paymentLabels[pm] ?? pm} ($ps)\n${fmtDate(o['createdAt'])}'),
        children: [
          for (final i in (o['items'] as List? ?? [])) ListTile(dense: true, title: Text('${i['name']} × ${i['qty']}')),
          ListTile(dense: true, leading: const Icon(Icons.location_on_outlined), title: Text('${o['address'] ?? ''}')),
          ListTile(
            dense: true,
            leading: const Icon(Icons.phone_outlined),
            title: Text('${o['phone'] ?? ''}'),
            onTap: () => launchUrl(Uri.parse('tel:${o['phone']}')),
          ),
          if (loc.isNotEmpty)
            ListTile(
              dense: true,
              leading: const Icon(Icons.map_outlined),
              title: const Text('فتح موقع العميل على الخريطة'),
              onTap: () => launchUrl(Uri.parse(loc), mode: LaunchMode.externalApplication),
            ),
          if ((o['notes'] ?? '').toString().isNotEmpty)
            ListTile(dense: true, leading: const Icon(Icons.notes), title: Text('${o['notes']}')),
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('حالة الطلب')),
          Wrap(spacing: 6, children: [
            for (final st in statuses)
              ChoiceChip(label: Text(st), selected: status == st, onSelected: (_) => d.reference.update({'status': st})),
          ]),
          const Padding(padding: EdgeInsets.only(top: 10), child: Text('حالة الدفع')),
          Wrap(spacing: 6, children: [
            for (final st in payStatuses)
              ChoiceChip(label: Text(st), selected: ps == st, onSelected: (_) => d.reference.update({'paymentStatus': st})),
          ]),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
