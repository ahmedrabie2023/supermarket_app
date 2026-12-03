import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config.dart';
import '../widgets/app_logo.dart';

class QrPage extends StatelessWidget {
  const QrPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حمّل التطبيق')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.shade200)),
                child: Column(children: [
                  const AppLogo(size: 56),
                  const SizedBox(height: 8),
                  const Text(storeName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  QrImageView(data: appDownloadUrl, size: 230),
                  const SizedBox(height: 8),
                  const Text('امسح الباركود لتحميل التطبيق'),
                ]),
              ),
              const SizedBox(height: 12),
              SelectableText(appDownloadUrl, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('مسح باركود'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ScanPage())),
              ),
            ]),
          ),
        ),
      );
}

class _ScanPage extends StatelessWidget {
  const _ScanPage();
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('امسح الباركود')),
        body: MobileScanner(onDetect: (cap) async {
          final v = cap.barcodes.firstOrNull?.rawValue;
          if (v == null) return;
          final nav = Navigator.of(context);
          nav.pop();
          final uri = Uri.tryParse(v);
          if (uri != null && uri.hasScheme) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else if (context.mounted) {
            showDialog(context: context, builder: (_) => AlertDialog(content: Text(v)));
          }
        }),
      );
}
