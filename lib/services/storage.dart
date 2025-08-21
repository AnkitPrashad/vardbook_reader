import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class Storage {
  static Future<Directory> appDocs() async => await getApplicationDocumentsDirectory();

  static Future<Directory> bookDir(String id) async {
    final base = await appDocs();
    final dir = Directory(p.join(base.path, 'books', id));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<File> bookFile(String id, {String ext = 'epub'}) async {
    final dir = await bookDir(id);
    return File(p.join(dir.path, 'book.$ext'));
  }
}
