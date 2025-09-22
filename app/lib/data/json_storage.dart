import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

class JsonStorage {
  static Future<File> _ensureLocalCopy(String assetPath, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    if (!await file.exists()) {
      final raw = await rootBundle.loadString(assetPath);
      await file.create(recursive: true);
      await file.writeAsString(raw);
    }
    return file;
  }

  static Future<List<dynamic>> readList(String assetPath, String fileName) async {
    final file = await _ensureLocalCopy(assetPath, fileName);
    final content = await file.readAsString();
    return jsonDecode(content) as List<dynamic>;
  }

  static Future<void> writeList(String fileName, List<dynamic> data) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonEncode(data));
  }
}


