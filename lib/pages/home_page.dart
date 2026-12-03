import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../models/product.dart';
import '../services/cart.dart';
import '../services/db.dart';
import '../widgets/app_logo.dart';
import '../widgets/product_image.dart';
import 'admin/admin_page.dart';
import 'auth_page.dart';
import 'cart_page.dart';
import 'my_orders_page.dart';
import 'qr_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _category;
  String _q = '';
  bool _admin = false;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((_) async {
      final a = await Db.isAdmin();
      if (mounted) setState(() => _admin = a);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    return Scaffold(
      appBar: AppBar(
        title: const Row(mainAxisSize: MainAxisSize.min, children: [AppLogo(size: 32), SizedBox(width: 10), Text(storeName)]),
        actions: [
          IconButton(tooltip: 'طلباتي', icon: const Icon(Icons.receipt_long_outlined), onPressed: () => _go(loggedIn ? const MyOrdersPage() : const AuthPage())),
          IconButton(tooltip: 'باركود التطبيق', icon: const Icon(Icons.qr_code_2), onPressed: () => _go(const QrPage())),
          if (_admin) IconButton(tooltip: 'لوحة التحكم', icon: const Icon(Icons.dashboard_customize_outlined), onPressed: () => _go(const AdminPage())),
          IconButton(
            tooltip: loggedIn ? 'تسجيل الخروج' : 'تسجيل الدخول',
            icon: Icon(loggedIn ? Icons.logout : Icons.person_outline),
            onPressed: () => loggedIn ? FirebaseAuth.instance.signOut().then((_) => setState(() {})) : _go(const AuthPage()),
          ),
        ],
      ),
      floatingActionButton: cart.count == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _go(const CartPage()),
              icon: Badge(label: Text('${cart.count}'), child: const Icon(Icons.shopping_cart_outlined)),
              label: Text('${cart.total.toStringAsFixed(0)} ج.م'),
            ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _q = v.trim()),
            decoration: const InputDecoration(hintText: 'ابحث عن منتج...', prefixIcon: Icon(Icons.search), isDense: true),
          ),
        ),
        SizedBox(
          height: 48,
          child: StreamBuilder<List<String>>(
            stream: Db.categories(),
            builder: (_, s) => ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [_chip('الكل', null), for (final c in s.data ?? <String>[]) _chip(c, c)],
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Product>>(
            stream: Db.products(category: _category),
            builder: (_, s) {
              if (s.hasError) return Center(child: Text('تعذر تحميل المنتجات\n${s.error}', textAlign: TextAlign.center));
              if (!s.hasData) return const Center(child: CircularProgressIndicator());
              final list = s.data!.where((p) => _q.isEmpty || p.name.contains(_q)).toList();
              if (list.isEmpty) return const Center(child: Text('لا توجد منتجات'));
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220, childAspectRatio: .74, crossAxisSpacing: 12, mainAxisSpacing: 12),
                itemCount: list.length,
                itemBuilder: (_, i) => _card(list[i]),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String? value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: ChoiceChip(
          label: Text(label),
          selected: _category == value,
          showCheckmark: false,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          onSelected: (_) => setState(() => _category = value),
        ),
      );

  Widget _card(Product p) {
    final cart = context.watch<Cart>();
    final qty = cart.qtyOf(p.id);
    final out = p.stock <= 0;
    final price = p.price.toStringAsFixed(p.price % 1 == 0 ? 0 : 2);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            ProductImage(p.imageUrl, width: double.infinity),
            if (out)
              Container(
                color: Colors.white70,
                alignment: Alignment.center,
                child: const Text('نفدت الكمية', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text('$price ج.م', style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary))),
              if (!out && qty == 0)
                IconButton.filled(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.read<Cart>().add(p),
                  icon: const Icon(Icons.add),
                ),
              if (!out && qty > 0) ...[
                IconButton(visualDensity: VisualDensity.compact, onPressed: () => context.read<Cart>().remove(p), icon: const Icon(Icons.remove_circle_outline)),
                Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(visualDensity: VisualDensity.compact, onPressed: () => context.read<Cart>().add(p), icon: const Icon(Icons.add_circle)),
              ],
            ]),
          ]),
        ),
      ]),
    );
  }

  void _go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
}
