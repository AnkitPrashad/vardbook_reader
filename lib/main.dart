import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/scan_page.dart';
import 'pages/library_page.dart';
import 'pages/reader_page.dart';
import 'services/db.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDb.instance.init();
  runApp(const VardbookApp());
}

class VardbookApp extends StatelessWidget {
  const VardbookApp({super.key});

  static const Color primary = Color(0xFFED1C24); // from logo

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vardbook Reader',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomePage(),
        '/scan': (_) => const ScanPage(),
        '/library': (_) => const LibraryPage(),
        '/reader': (ctx) => const ReaderPage(),
      },
    );
  }
}
