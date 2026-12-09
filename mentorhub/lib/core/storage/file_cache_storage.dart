import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CachedPayload {
  final String rawJson;
  final DateTime cachedAt;

  const CachedPayload({
    required this.rawJson,
    required this.cachedAt,
  });
}

class FileCacheStorage {
  final Future<Directory> Function() _directoryProvider;

  FileCacheStorage({Future<Directory> Function()? directoryProvider})
      : _directoryProvider = directoryProvider ?? getApplicationDocumentsDirectory;

  Future<File> _fileForKey(String key) async {
    final dir = await _directoryProvider();
    return File('${dir.path}/cache_$key.json');
  }

  Future<void> write(String key, String jsonString) async {
    final file = await _fileForKey(key);
    final envelope = jsonEncode({
      'cachedAt': DateTime.now().toIso8601String(),
      'payload': jsonString,
    });
    await file.writeAsString(envelope);
  }

  Future<CachedPayload?> read(String key) async {
    final file = await _fileForKey(key);
    if (!await file.exists()) {
      return null;
    }
    final content = await file.readAsString();
    final map = jsonDecode(content) as Map<String, dynamic>;
    final dateStr = map['cachedAt'] as String?;
    final payload = map['payload'] as String?;
    if (dateStr == null || payload == null) {
      return null;
    }
    final parsedDate = DateTime.tryParse(dateStr);
    if (parsedDate == null) {
      return null;
    }
    return CachedPayload(rawJson: payload, cachedAt: parsedDate);
  }

  Future<void> clear(String key) async {
    final file = await _fileForKey(key);
    if (await file.exists()) {
      await file.delete();
    }
  }
}