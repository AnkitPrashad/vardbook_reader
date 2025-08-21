enum BookFormat { epub, htmlpkg }

String _fmtToStr(BookFormat f) => f == BookFormat.htmlpkg ? 'htmlpkg' : 'epub';
BookFormat _strToFmt(String? s) => (s?.toLowerCase() == 'htmlpkg') ? BookFormat.htmlpkg : BookFormat.epub;

class Book {
  final String id;
  final String title;
  final String author;
  final BookFormat format;
  final String sourceUrl;
  final String filePath;
  final int? sizeBytes;
  final String? checksum;
  final String status;
  final int addedAt;
  final int? lastOpenedAt;
  final String? progressCfi;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.format,
    required this.sourceUrl,
    required this.filePath,
    required this.status,
    required this.addedAt,
    this.sizeBytes,
    this.checksum,
    this.lastOpenedAt,
    this.progressCfi,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'format': _fmtToStr(format),
        'source_url': sourceUrl,
        'file_path': filePath,
        'size_bytes': sizeBytes,
        'checksum_sha256': checksum,
        'status': status,
        'added_at': addedAt,
        'last_opened_at': lastOpenedAt,
        'progress_cfi': progressCfi,
        'version': 1,
      };

  static Book fromMap(Map<String, Object?> m) => Book(
        id: m['id'] as String,
        title: (m['title'] as String?) ?? '',
        author: (m['author'] as String?) ?? '',
        format: _strToFmt(m['format'] as String?),
        sourceUrl: m['source_url'] as String,
        filePath: m['file_path'] as String,
        sizeBytes: m['size_bytes'] as int?,
        checksum: m['checksum_sha256'] as String?,
        status: m['status'] as String,
        addedAt: m['added_at'] as int,
        lastOpenedAt: m['last_opened_at'] as int?,
        progressCfi: m['progress_cfi'] as String?,
      );
}
