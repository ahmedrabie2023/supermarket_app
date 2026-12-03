import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/db.dart';
import '../utils.dart';

class OrderDetailsPage extends StatelessWidget {
  final String orderId;
  final bool justPlaced;
  const OrderDetailsPage({super.key, required this.orderId, this.justPlaced = false});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('طلب #${shortId(orderId)}')),
        body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: Db.orderStream(orderId),
          builder: (_, s) {
            if (s.hasError) return Center(child: Text('${s.error}'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final o = s.data!.data();
            if (o == null) return const Center(child: Text('الطلب غير موجود'));
            final items = (o['items'] as List?) ?? [];
            final pm = (o['paymentMethod'] ?? 'cash').toString();
            final paid = o['paymentStatus'] == 'تم الدفع';
            final status = (o['status'] ?? 'جديد').toString();
            final loc = (o['locationUrl'] ?? '').toString();
            final notes = (o['notes'] ?? '').toString();
            return ListView(padding: const EdgeInsets.all(16), children: [
              if (justPlaced)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(14)),
                  child: const Text('تم استلام طلبك ✅ وهنتواصل معاك قريب', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              Row(children: [
                Chip(label: Text(status), backgroundColor: statusColor(status).withOpacity(.15)),
                const SizedBox(width: 8),
                Text(fmtDate(o['createdAt']), style: const TextStyle(color: Colors.grey)),
              ]),
              const SizedBox(height: 8),
              _card('المنتجات', [
                for (final it in items)
                  ListTile(
                    dense: true,
                    title: Text('${it['name']}'),
                    subtitle: Text('${it['qty']} × ${fmtMoney(it['price'])} ج.م'),
                    trailing: Text('${fmtMoney((it['price'] ?? 0) * (it['qty'] ?? 0))} ج.م'),
                  ),
                const Divider(),
                ListTile(dense: true, title: const Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold)), trailing: Text('${fmtMoney(o['total'])} ج.م', style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
              _card('التوصيل', [
                ListTile(dense: true, leading: const Icon(Icons.location_on_outlined), title: Text('${o['address'] ?? ''}')),
                ListTile(dense: true, leading: const Icon(Icons.phone_outlined), title: Text('${o['phone'] ?? ''}')),
                if (loc.isNotEmpty)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.map_outlined),
                    title: const Text('عرض الموقع على الخريطة'),
                    onTap: () => launchUrl(Uri.parse(loc), mode: LaunchMode.externalApplication),
                  ),
                if (notes.isNotEmpty) ListTile(dense: true, leading: const Icon(Icons.notes), title: Text(notes)),
              ]),
              _card('الدفع', [
                ListTile(dense: true, title: Text(paymentLabels[pm] ?? pm), trailing: Chip(label: Text(paid ? 'تم الدفع' : 'غير مدفوع'), backgroundColor: (paid ? Colors.green : Colors.orange).withOpacity(.15))),
              ]),
              if (pm != 'cash' && !paid) _PayInfo(method: pm, orderId: orderId, total: o['total']),
            ]);
          },
        ),
      );

  Widget _card(String title, List<Widget> children) => Card(
        elevation: 0,
        color: Colors.white,
        margin: const EdgeInsets.only(top: 10),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.fromLTRB(8, 4, 8, 4), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
            ...children,
          ]),
        ),
      );
}

class _PayInfo extends StatelessWidget {
  final String method, orderId;
  final dynamic total;
  const _PayInfo({required this.method, required this.orderId, required this.total});

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
        future: Db.paymentSettings(),
        builder: (_, s) {
          if (!s.hasData) return const SizedBox.shrink();
          final st = s.data!;
          final rows = <Widget>[];
          if (method == 'vodafone') rows.add(_copy(context, 'رقم فودافون كاش', st['vodafone']));
          if (method == 'instapay') rows.add(_copy(context, 'إنستاباي', st['instapay']));
          if (method == 'bank') {
            rows.add(_copy(context, 'البنك', st['bankName']));
            rows.add(_copy(context, 'اسم صاحب الحساب', st['bankHolder']));
            rows.add(_copy(context, 'رقم الحساب / IBAN', st['bankAccount']));
          }
          final wa = (st['whatsapp'] ?? '').toString();
          final note = (st['payNote'] ?? '').toString();
          return Card(
            elevation: 0,
            color: Colors.amber.shade50,
            margin: const EdgeInsets.only(top: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('حوّل ${fmtMoney(total)} ج.م على:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                ...rows,
                if (note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(note)),
                const SizedBox(height: 8),
                const Text('بعد التحويل ابعت صورة الإيصال عشان نأكد الدفع.'),
                if (wa.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: FilledButton.icon(
                      icon: const Icon(Icons.send),
                      label: const Text('إرسال الإيصال على واتساب'),
                      onPressed: () => launchUrl(
                        Uri.parse(waLink(wa, 'مرحباً، دي صورة تحويل طلب رقم #${shortId(orderId)} بمبلغ ${fmtMoney(total)} ج.م')),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  ),
              ]),
            ),
          );
        },
      );

  Widget _copy(BuildContext context, String label, dynamic value) {
    final v = (value ?? '').toString();
    if (v.isEmpty) return const SizedBox.shrink();
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      subtitle: SelectableText(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      trailing: IconButton(
        icon: const Icon(Icons.copy),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: v));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم النسخ')));
        },
      ),
    );
  }
}
