import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../services/db.dart';
import '../../widgets/product_image.dart';
import 'product_form.dart';
import 'orders_tab.dart';
import 'settings_tab.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: FutureBuilder<String>(
              future: Db.currentName(),
              builder: (_, s) => Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('لوحة التحكم'),
                if ((s.data ?? '').isNotEmpty)
                  Text('مسجل باسم: ${s.data}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
              ]),
            ),
            bottom: const TabBar(tabs: [Tab(text: 'المنتجات'), Tab(text: 'الأقسام'), Tab(text: 'الطلبات'), Tab(text: 'الإعدادات')]),
          ),
          body: const TabBarView(children: [_ProductsTab(), _CategoriesTab(), OrdersTab(), SettingsTab()]),
        ),
      );
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab();
  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductForm())),
          child: const Icon(Icons.add),
        ),
        body: StreamBuilder<List<Product>>(
          stream: Db.products(onlyActive: false),
          builder: (_, s) {
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            return ListView(children: [
              for (final p in s.data!)
                ListTile(
                  leading: SizedBox(width: 48, height: 48, child: ProductImage(p.imageUrl)),
                  title: Text(p.name),
                  subtitle: Text('${p.category} • ${p.price} ج.م • المخزون: ${p.stock}${p.active ? '' : ' • مخفي'}'),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductForm(product: p))),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => showDialog(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text('حذف ${p.name}؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
                          TextButton(onPressed: () { Db.deleteProduct(p.id); Navigator.pop(c); }, child: const Text('حذف')),
                        ],
                      ),
                    ),
                  ),
                ),
            ]);
          },
        ),
      );
}

class _CategoriesTab extends StatefulWidget {
  const _CategoriesTab();
  @override
  State<_CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<_CategoriesTab> {
  final _c = TextEditingController();
  bool _busy = false;

  void _msg(String t) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(t), duration: const Duration(seconds: 6)));

  Future<void> _save() async {
    final name = _c.text.trim();
    if (name.isEmpty) return _msg('اكتب اسم القسم الأول');
    setState(() => _busy = true);
    try {
      await Db.addCategory(name, DateTime.now().millisecondsSinceEpoch);
      _c.clear();
      _msg('تم حفظ القسم ✅');
    } catch (e) {
      _msg('فشل الحفظ: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          if (kDebugMode) FutureBuilder<String>(
            future: Db.whoAmI(),
            builder: (_, s) => Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SelectableText('تشخيص الحساب:\n${s.data ?? '...'}', style: const TextStyle(fontSize: 12)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _c,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(labelText: 'اسم قسم جديد', hintText: 'مثال: الألبان'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save),
              label: const Text('حفظ القسم'),
            ),
          ),
          const Divider(height: 32),
          Expanded(
            child: StreamBuilder<List<String>>(
              stream: Db.categories(),
              builder: (_, s) {
                final list = s.data ?? <String>[];
                if (list.isEmpty) return const Center(child: Text('لا توجد أقسام بعد'));
                return ListView(children: [
                  for (final c in list)
                    ListTile(
                      title: Text(c),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          try { await Db.deleteCategory(c); } catch (e) { _msg('فشل الحذف: $e'); }
                        },
                      ),
                    ),
                ]);
              },
            ),
          ),
        ]),
      );
}
