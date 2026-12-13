import 'dart:async';

import 'package:al7an_app/features/hymns/audio/default_hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/data/download_storage.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Minimal streaming HTTP abstraction so downloads can be tested without a
/// network. Production uses [HttpDownloadClient].
abstract class DownloadHttpClient {
  Future<DownloadHttpResponse> get(Uri uri);
  void close();
}

class DownloadHttpResponse {
  const DownloadHttpResponse({
    required this.statusCode,
    required this.body,
    this.contentLength,
  });

  final int statusCode;
  final int? contentLength;
  final Stream<List<int>> body;
}

class HttpDownloadClient implements DownloadHttpClient {
  HttpDownloadClient([http.Client? client]) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<DownloadHttpResponse> get(Uri uri) async {
    final request = http.Request('GET', uri);
    final response = await _client.send(request);
    return DownloadHttpResponse(
      statusCode: response.statusCode,
      contentLength: response.contentLength,
      body: response.stream,
    );
  }

  @override
  void close() => _client.close();
}

typedef DownloadHttpClientFactory = DownloadHttpClient Function();
typedef DocumentsDirectoryProvider = Future<String> Function();
typedef DownloadClock = DateTime Function();

class DownloadCanceledException implements Exception {
  const DownloadCanceledException();
}

class DownloadFailure implements Exception {
  const DownloadFailure(this.message);
  final String message;

  @override
  String toString() => 'DownloadFailure: $message';
}

/// Downloads hymn audio into the app documents directory and tracks progress in
/// Drift. Playback then prefers the local file, so it keeps working when the
/// online signed URL expires.
class HymnDownloadManager extends ChangeNotifier {
  HymnDownloadManager({
    required this.repository,
    required this.fetchSignedUrl,
    required this.documentsDirectory,
    DownloadHttpClientFactory? clientFactory,
    DownloadClock? clock,
    DownloadStorage? storage,
  }) : _clientFactory = clientFactory ?? HttpDownloadClient.new,
       _clock = clock ?? DateTime.now,
       _storage = storage ?? createDownloadStorage();

  static const _progressPersistBytes = 256 * 1024;

  final HymnRepository repository;
  final SignedUrlFetcher fetchSignedUrl;
  final DocumentsDirectoryProvider documentsDirectory;
  final DownloadHttpClientFactory _clientFactory;
  final DownloadClock _clock;
  final DownloadStorage _storage;

  final Map<String, HymnDownload> _downloads = {};
  final Map<String, DownloadHttpClient> _activeClients = {};
  final Set<String> _canceled = {};
  bool _initialized = false;

  List<HymnDownload> get downloads => List.unmodifiable(_downloads.values);

  HymnDownload? downloadFor(String hymnId) => _downloads[hymnId];

  bool isDownloading(String hymnId) =>
      _downloads[hymnId]?.state.isActive ?? false;

  int get completedBytes => _downloads.values
      .where((download) => download.isComplete)
      .fold(0, (total, download) => total + download.fileSizeBytes);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    final rows = await repository.readDownloads();
    _downloads.addEntries([for (final row in rows) MapEntry(row.hymnId, row)]);
    notifyListeners();
  }

  /// Downloads one hymn. Returns true on success. Existing completed downloads
  /// are kept, and concurrent calls for the same hymn are ignored.
  Future<bool> downloadHymn(Hymn hymn) async {
    await initialize();
    if (!_storage.isSupported ||
        !hymn.hasAudio ||
        _activeClients.containsKey(hymn.id)) {
      return false;
    }

    final existing = _downloads[hymn.id];
    if (existing?.isComplete == true) {
      return true;
    }

    _canceled.remove(hymn.id);
    final client = _clientFactory();
    _activeClients[hymn.id] = client;

    final audioPath = hymn.audioPath!.trim();
    String? target;
    DownloadSink? sink;
    var received = 0;
    var lastPersisted = 0;

    try {
      final signed = await fetchSignedUrl(audioPath);
      if (_canceled.contains(hymn.id)) {
        throw const DownloadCanceledException();
      }
      final response = await client.get(Uri.parse(signed));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DownloadFailure('HTTP ${response.statusCode}');
      }

      final rootPath = await documentsDirectory();
      target = await _storage.prepare(rootPath, _fileName(hymn, audioPath));
      sink = await _storage.open(target);

      final total = response.contentLength ?? 0;
      var current = HymnDownload(
        hymnId: hymn.id,
        audioPath: audioPath,
        localPath: target,
        fileSizeBytes: total,
        receivedBytes: 0,
        state: DownloadState.downloading,
        updatedAt: _clock(),
      );
      await _persist(current);

      await for (final chunk in response.body) {
        if (_canceled.contains(hymn.id)) {
          throw const DownloadCanceledException();
        }
        sink.add(chunk);
        received += chunk.length;
        current = _copy(
          current,
          receivedBytes: received,
          fileSizeBytes: total > 0 ? total : received,
        );
        _downloads[hymn.id] = current;
        notifyListeners();

        if (received - lastPersisted >= _progressPersistBytes) {
          lastPersisted = received;
          await _persist(current);
        }
      }

      if (_canceled.contains(hymn.id)) {
        throw const DownloadCanceledException();
      }
      await sink.flush();
      await sink.close();
      sink = null;

      final size = await _storage.length(target);
      if (size <= 0) {
        throw const DownloadFailure('empty file');
      }

      await _persist(
        HymnDownload(
          hymnId: hymn.id,
          audioPath: audioPath,
          localPath: target,
          fileSizeBytes: size,
          receivedBytes: size,
          state: DownloadState.completed,
          updatedAt: _clock(),
          completedAt: _clock(),
        ),
      );
      return true;
    } catch (error) {
      await sink?.close();
      if (target != null) {
        try {
          await _storage.delete(target);
        } catch (_) {
          // Best-effort cleanup of the partial file.
        }
      }

      if (error is DownloadCanceledException || _canceled.contains(hymn.id)) {
        await _removeRow(hymn.id);
        return false;
      }

      await _persist(
        HymnDownload(
          hymnId: hymn.id,
          audioPath: audioPath,
          fileSizeBytes: received,
          receivedBytes: received,
          state: DownloadState.failed,
          errorMessage: '$error',
          updatedAt: _clock(),
        ),
      );
      return false;
    } finally {
      client.close();
      _activeClients.remove(hymn.id);
      _canceled.remove(hymn.id);
    }
  }

  /// Downloads every hymn in [hymns] sequentially. Returns the number that
  /// completed successfully in this run.
  Future<int> downloadMany(Iterable<Hymn> hymns) async {
    await initialize();
    var succeeded = 0;
    for (final hymn in hymns) {
      if (!hymn.hasAudio || _downloads[hymn.id]?.isComplete == true) {
        continue;
      }
      if (await downloadHymn(hymn)) {
        succeeded++;
      }
    }
    return succeeded;
  }

  Future<void> cancel(String hymnId) async {
    if (!_activeClients.containsKey(hymnId)) {
      return;
    }
    _canceled.add(hymnId);
    _activeClients[hymnId]?.close();
  }

  Future<void> deleteDownload(String hymnId) async {
    if (_activeClients.containsKey(hymnId)) {
      await cancel(hymnId);
      // Let the in-flight task observe the cancellation and clean itself up.
      await Future<void>.delayed(Duration.zero);
    }
    final path = await repository.removeDownload(hymnId);
    _downloads.remove(hymnId);
    if (path != null && path.trim().isNotEmpty) {
      await _deleteFile(path);
    }
    notifyListeners();
  }

  Future<void> deleteAll() async {
    final ids = _downloads.keys.toList();
    for (final id in ids) {
      await deleteDownload(id);
    }
  }

  Future<void> _persist(HymnDownload download) async {
    _downloads[download.hymnId] = download;
    await repository.saveDownload(download);
    notifyListeners();
  }

  Future<void> _removeRow(String hymnId) async {
    await repository.removeDownload(hymnId);
    _downloads.remove(hymnId);
    notifyListeners();
  }

  Future<void> _deleteFile(String path) async {
    try {
      await _storage.delete(path);
    } catch (_) {
      // A missing file is already the desired state.
    }
  }

  static HymnDownload _copy(
    HymnDownload download, {
    required int receivedBytes,
    required int fileSizeBytes,
  }) {
    return HymnDownload(
      hymnId: download.hymnId,
      audioPath: download.audioPath,
      localPath: download.localPath,
      fileSizeBytes: fileSizeBytes,
      receivedBytes: receivedBytes,
      state: download.state,
      errorMessage: download.errorMessage,
      updatedAt: download.updatedAt,
      completedAt: download.completedAt,
    );
  }

  static String _fileName(Hymn hymn, String audioPath) {
    final dot = audioPath.lastIndexOf('.');
    final extension = dot == -1 ? 'mp3' : audioPath.substring(dot + 1);
    final safeId = hymn.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '$safeId.$extension';
  }

  @override
  void dispose() {
    for (final client in _activeClients.values) {
      client.close();
    }
    _activeClients.clear();
    super.dispose();
  }
}
