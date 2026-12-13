import 'download_storage.dart';

DownloadStorage createDownloadStorage() => const UnsupportedDownloadStorage();

/// Web has no app documents directory, so the download UI is hidden there.
class UnsupportedDownloadStorage implements DownloadStorage {
  const UnsupportedDownloadStorage();

  @override
  bool get isSupported => false;

  @override
  Future<String> prepare(String rootPath, String fileName) async =>
      throw UnsupportedError('Downloads are not available on this platform.');

  @override
  Future<DownloadSink> open(String path) async =>
      throw UnsupportedError('Downloads are not available on this platform.');

  @override
  Future<int> length(String path) async =>
      throw UnsupportedError('Downloads are not available on this platform.');

  @override
  Future<void> delete(String path) async {
    // Nothing was ever written on this platform.
  }
}
