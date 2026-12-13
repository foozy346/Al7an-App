import 'download_storage_stub.dart'
    if (dart.library.io) 'download_storage_io.dart'
    as platform;

/// Platform-neutral file access for downloaded audio. The web build has no
/// writable documents directory, so downloads are only enabled where the
/// platform implementation reports support.
abstract class DownloadStorage {
  bool get isSupported;

  /// Creates the hymn folder under [rootPath] and returns the target path.
  Future<String> prepare(String rootPath, String fileName);

  Future<DownloadSink> open(String path);

  Future<int> length(String path);

  Future<void> delete(String path);
}

abstract class DownloadSink {
  void add(List<int> bytes);

  Future<void> flush();

  Future<void> close();
}

DownloadStorage createDownloadStorage() => platform.createDownloadStorage();
