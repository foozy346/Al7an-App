import 'dart:async';
import 'dart:io';

import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_download_manager.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;
  late Directory documents;
  late List<FakeDownloadClient> clients;
  late HymnDownloadManager manager;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
    documents = await Directory.systemTemp.createTemp('al7an_downloads_');
    clients = [];
    manager = HymnDownloadManager(
      repository: repository,
      fetchSignedUrl: (path) async =>
          'https://example.test/storage/$path?token=abc',
      documentsDirectory: () async => documents.path,
      clientFactory: () {
        final client = FakeDownloadClient();
        clients.add(client);
        return client;
      },
    );
  });

  tearDown(() async {
    manager.dispose();
    await database.close();
    try {
      if (await documents.exists()) {
        await documents.delete(recursive: true);
      }
    } catch (_) {
      // Windows may briefly hold a handle; the temp folder is disposable.
    }
  });

  test('a successful download writes the file and a completed row', () async {
    final future = manager.downloadHymn(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );
    await Future<void>.delayed(Duration.zero);
    clients.single.respond();
    clients.single.emit([1, 2, 3, 4]);
    clients.single.emit([5, 6, 7, 8]);
    await clients.single.finish();

    expect(await future, isTrue);

    final download = manager.downloadFor('hymn-1')!;
    expect(download.state, DownloadState.completed);
    expect(download.fileSizeBytes, 8);
    expect(download.receivedBytes, 8);
    expect(download.localPath, isNotNull);
    final saved = File(download.localPath!);
    expect(await saved.exists(), isTrue);
    expect(await saved.length(), 8);
    expect(
      (await repository.downloadFor('hymn-1'))?.state,
      DownloadState.completed,
    );
  });

  test(
    'a non-2xx response stores a failed row and deletes partial data',
    () async {
      final future = manager.downloadHymn(
        hymn('hymn-1', audioPath: 'seed/1.wav'),
      );
      await Future<void>.delayed(Duration.zero);
      clients.single.statusCode = 503;
      clients.single.respond();
      clients.single.finish();

      expect(await future, isFalse);
      final download = manager.downloadFor('hymn-1')!;
      expect(download.state, DownloadState.failed);
      expect(download.errorMessage, contains('503'));
      expect(download.localPath, isNull);
      expect(await documents.exists(), isTrue);
      expect(
        await documents.list(recursive: true).where((e) => e is File).isEmpty,
        isTrue,
      );
    },
  );

  test('a retry after a failure can complete', () async {
    final first = manager.downloadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    await Future<void>.delayed(Duration.zero);
    clients[0].statusCode = 500;
    clients[0].respond();
    clients[0].finish();
    expect(await first, isFalse);
    expect(manager.downloadFor('hymn-1')!.state, DownloadState.failed);

    final second = manager.downloadHymn(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );
    await Future<void>.delayed(Duration.zero);
    clients[1].respond();
    clients[1].emit([9, 9, 9]);
    await clients[1].finish();

    expect(await second, isTrue);
    expect(manager.downloadFor('hymn-1')!.state, DownloadState.completed);
  });

  test('cancelling removes the row and the partial file', () async {
    final future = manager.downloadHymn(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );
    await Future<void>.delayed(Duration.zero);
    clients.single.respond();
    clients.single.emit([1, 2, 3]);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(manager.downloadFor('hymn-1')?.state, DownloadState.downloading);
    final partial = manager.downloadFor('hymn-1')!.localPath!;

    await manager.cancel('hymn-1');

    expect(await future, isFalse);
    expect(manager.downloadFor('hymn-1'), isNull);
    expect(await repository.downloadFor('hymn-1'), isNull);
    expect(await File(partial).exists(), isFalse);
  });

  test('deleting a completed download removes the row and the file', () async {
    final future = manager.downloadHymn(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );
    await Future<void>.delayed(Duration.zero);
    clients.single.respond();
    clients.single.emit([1, 2, 3, 4]);
    await clients.single.finish();
    expect(await future, isTrue);
    final path = manager.downloadFor('hymn-1')!.localPath!;
    expect(await File(path).exists(), isTrue);

    await manager.deleteDownload('hymn-1');

    expect(manager.downloadFor('hymn-1'), isNull);
    expect(await repository.downloadFor('hymn-1'), isNull);
    expect(await File(path).exists(), isFalse);
  });

  test('deleteAll removes every download', () async {
    for (final id in ['hymn-1', 'hymn-2']) {
      await repository.saveDownload(
        HymnDownload(
          hymnId: id,
          localPath: '${documents.path}/$id.wav',
          fileSizeBytes: 1024,
          receivedBytes: 1024,
          state: DownloadState.completed,
        ),
      );
    }

    await manager.initialize();
    expect(manager.downloads, hasLength(2));

    await manager.deleteAll();

    expect(manager.downloads, isEmpty);
    expect(await repository.readDownloads(), isEmpty);
  });

  test('downloadMany skips complete and silent hymns', () async {
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        localPath: '/docs/1.wav',
        fileSizeBytes: 10,
        receivedBytes: 10,
        state: DownloadState.completed,
      ),
    );

    final future = manager.downloadMany([
      hymn('hymn-1', audioPath: 'seed/1.wav'),
      hymn('hymn-2'),
      hymn('hymn-3', audioPath: 'seed/3.wav'),
    ]);
    await Future<void>.delayed(Duration.zero);
    clients.single.respond();
    clients.single.emit([1, 2]);
    await clients.single.finish();

    expect(await future, 1);
    expect(clients, hasLength(1));
    expect(manager.downloadFor('hymn-3')!.state, DownloadState.completed);
  });
}

class FakeDownloadClient implements DownloadHttpClient {
  FakeDownloadClient({this.contentLength, this.statusCode = 200});

  final _controller = StreamController<List<int>>();
  final _responded = Completer<void>();
  int? contentLength;
  int statusCode;
  bool closed = false;
  Uri? requestedUri;

  @override
  Future<DownloadHttpResponse> get(Uri uri) async {
    requestedUri = uri;
    await _responded.future;
    return DownloadHttpResponse(
      statusCode: statusCode,
      contentLength: contentLength,
      body: _controller.stream,
    );
  }

  /// Lets the request complete once the test has configured the response.
  void respond() {
    if (!_responded.isCompleted) {
      _responded.complete();
    }
  }

  void emit(List<int> bytes) {
    if (!_controller.isClosed) {
      _controller.add(bytes);
    }
  }

  Future<void> finish() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  @override
  void close() {
    closed = true;
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
