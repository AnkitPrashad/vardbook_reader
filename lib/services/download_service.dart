import 'dart:convert';
import 'package:dio/dio.dart';

class Manifest {
  final String id;
  final String format;
  final String title;
  final String author;
  final String downloadUrl;
  Manifest({
    required this.id,
    required this.format,
    required this.title,
    required this.author,
    required this.downloadUrl,
  });
}

Uri manifestFor(String scannedUrl) {
  final u = Uri.parse(scannedUrl);
  if (u.host == 'vardbook.b-cdn.net') {
    final segs = List.of(u.pathSegments);
    if (segs.isNotEmpty && segs.last == 'index.html') segs[segs.length - 1] = 'manifest.json';
    else segs.add('manifest.json');
    return Uri.parse('${u.scheme}://${u.host}/${segs.join('/')}');
  }
  if (u.host == 'online.fliphtml5.com' && u.pathSegments.length >= 2) {
    final pub = u.pathSegments[0];
    final book = u.pathSegments[1];
    return Uri.parse('https://vardbook.b-cdn.net/fliphtml5/$pub/$book/manifest.json');
  }
  throw UnsupportedError('Domain not allowed');
}

Future<Manifest> fetchManifest(String scannedUrl) async {
  final uri = manifestFor(scannedUrl);
  final dio = Dio();
  final res = await dio.getUri(uri);
  final m = Map<String, dynamic>.from(res.data);
  return Manifest(
    id: m['id'],
    format: m['format'],
    title: m['title'],
    author: m['author'],
    downloadUrl: m['download_url'],
  );
}
