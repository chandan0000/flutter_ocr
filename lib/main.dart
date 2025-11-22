

import 'package:flutter/material.dart';
import 'package:flutter_ocr/home_page.dart';

void main() {
  runApp(const PdfExtractorApp());
}

class PdfExtractorApp extends StatelessWidget {
  const PdfExtractorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Extractor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
