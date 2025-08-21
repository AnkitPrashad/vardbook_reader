import 'package:flutter/material.dart';
import '../services/db.dart';
import '../models/book.dart';
import '../services/storage.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late Future<List<Book>> _booksFuture;

  Future<List<Book>> _load() async {
    final db = AppDb.instance.db;
    final rows = await db.query('books', orderBy: 'last_opened_at DESC NULLS LAST, added_at DESC');
    return rows.map(Book.fromMap).toList();
  }

  @override
  void initState() {
    super.initState();
    _booksFuture = _load();
  }

  Future<void> _refresh() async {
    setState(() => _booksFuture = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Library')),
      body: FutureBuilder<List<Book>>(
        future: _booksFuture,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final books = snap.data!;
          if (books.isEmpty) {
            return const Center(child: Text('No books yet. Scan a QR to add.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: books.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final b = books[i];
                return ListTile(
                  title: Text(b.title.isEmpty ? b.id : b.title),
                  subtitle: Text(b.author.isEmpty ? b.format.name : b.author),
                  trailing: b.status == 'ready' ? const Icon(Icons.check_circle_outline) : const SizedBox.shrink(),
                  onTap: b.status == 'ready'
                      ? () => Navigator.pushNamed(context, '/reader', arguments: b)
                      : null,
                  onLongPress: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Remove book?'),
                        content: Text('Delete \"${b.title}\" from device?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      final db = AppDb.instance.db;
                      final dir = await Storage.bookDir(b.id);
                      if (await dir.exists()) await dir.delete(recursive: true);
                      await db.delete('books', where: 'id = ?', whereArgs: [b.id]);
                      await _refresh();
                    }
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/scan'),
        child: const Icon(Icons.qr_code_scanner),
      ),
    );
  }
}
