import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../models/book.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  InAppWebViewController? _controller;
  late Book book;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    book = ModalRoute.of(context)!.settings.arguments as Book;
  }

  @override
  Widget build(BuildContext context) {
    final isHtml = book.format == BookFormat.htmlpkg;

    return Scaffold(
      appBar: AppBar(title: Text(book.title.isEmpty ? 'Reader' : book.title)),
      body: isHtml
          ? InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri(Uri.file(File(book.filePath).path).toString()),
              ),
              initialSettings: InAppWebViewSettings(
                allowFileAccessFromFileURLs: true,
                allowUniversalAccessFromFileURLs: true,
              ),
            )
          : InAppWebView(
              initialFile: 'assets/epub_reader/index.html',
              initialSettings: InAppWebViewSettings(
                allowFileAccessFromFileURLs: true,
                allowUniversalAccessFromFileURLs: true,
              ),
              onWebViewCreated: (c) async {
                _controller = c;
              },
              onLoadStop: (c, url) async {
                final fileUrl = Uri.file(File(book.filePath).path).toString();
                await c.evaluateJavascript(
                  source: "window.openEpub && window.openEpub('${fileUrl.replaceAll("'", "\\'")}')",
                );
              },
            ),
    );
  }
}
