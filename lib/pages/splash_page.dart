import 'dart:async';
import 'package:flutter/material.dart';
import '../config.dart';
import '../widgets/app_logo.dart';
import 'admin/admin_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage(
      )));
    });
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF43A047), Color(0xFF1B5E20)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _c,
              child: ScaleTransition(
                scale: CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AppLogo(size: 110, onDark: true),
                  const SizedBox(height: 22),
                  const Text(storeName, style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text(storeTagline, style: TextStyle(color: Colors.white70, fontSize: 15)),
                  const SizedBox(height: 36),
                  const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
                ]),
              ),
            ),
          ),
        ),
      );
}
