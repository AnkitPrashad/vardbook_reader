import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/manifest.dart';
import '../services/download_service.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _processing = false;

  Future<void> _handle(String value) async {
    if (_processing) return;
    setState(() => _processing = true);
    try {
      final mf = await fetchManifest(value);
      if (mf.format == 'htmlpkg') {
        await DownloadService.instance.enqueueHtmlPkg(
          id: mf.id,
          title: mf.title,
          author: mf.author,
          sourceUrl: value,
          downloadUrl: mf.downloadUrl,
        );
      } else {
        await DownloadService.instance.enqueueEpub(
          id: mf.id,
          title: mf.title,
          author: mf.author,
          sourceUrl: value,
          downloadUrl: mf.downloadUrl,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Book added to Library')));
        Navigator.pushReplacementNamed(context, '/library');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR')),
      body: Stack(
        children: [
          MobileScanner(
            controller: MobileScannerController(detectorType: DetectorType.barcode),
            onDetect: (capture) {
              final code = capture.barcodes.first.rawValue;
              if (code != null) _handle(code);
            },
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.qr_code_2, size: 96),
                SizedBox(height: 8),
                Text('Click to scan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (_processing)
            const Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: LinearProgressIndicator(),
              ),
            )
        ],
      ),
    );
  }
}
