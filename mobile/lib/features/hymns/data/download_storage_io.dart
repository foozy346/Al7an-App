import 'dart:io';

import 'download_storage.dart';

DownloadStorage createDownloadStorage() => const IoDownloadStorage();

class IoDownloadStorage implements DownloadStorage {
  const IoDownloadStorage();

  @override
  bool get isSupported => true;

  @override
  Future<String> prepare(String rootPath, String fileName) async {
    final separator = Platform.pathSeparator;
    final folder = Directory('$rootPath${separator}hymns');
    await folder.create(recursive: true);
    return '${folder.path}$separator$fileName';
  }

  @override
  Future<DownloadSink> open(String path) async =>
      IoDownloadSink(File(path).openWrite());

  @override
  Future<int> length(String path) => File(path).length();

  @override
  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}

class IoDownloadSink implements DownloadSink {
  IoDownloadSink(this._sink);

  final IOSink _sink;

  @override
  void add(List<int> bytes) => _sink.add(bytes);

  @override
  Future<void> flush() => _sink.flush();

  @override
  Future<void> close() => _sink.close();
}
