import 'dart:async';

import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/features/hymns/data/hymn_download_manager.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:flutter/foundation.dart';

/// Drives the hymn library: cache first, then a background refresh.
class LibraryController extends ChangeNotifier {
  LibraryController({
    required this.repository,
    required this.connectivity,
    this.downloadManager,
  }) {
    _onlineSubscription = connectivity.onlineChanges.listen(_onConnectivity);
    if (downloadManager != null) {
      _downloadSubscription = _onDownloadsChanged;
      downloadManager!.addListener(_onDownloadsChanged);
    }
  }

  final HymnRepository repository;
  final ConnectivityService connectivity;
  final HymnDownloadManager? downloadManager;
  StreamSubscription<bool>? _onlineSubscription;
  void Function()? _downloadSubscription;

  HymnCatalog _catalog = HymnCatalog.empty;
  Map<String, HymnDownload> _downloads = const {};
  bool _isInitialized = false;
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isOnline = true;
  bool _lastRefreshFailed = false;
  String _search = '';
  String? _stageId;
  String? _occasionId;

  HymnCatalog get catalog => _catalog;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isOnline => _isOnline;
  bool get lastRefreshFailed => _lastRefreshFailed;
  String get search => _search;
  String? get stageId => _stageId;
  String? get occasionId => _occasionId;
  DateTime? get lastSyncedAt => _catalog.lastSyncedAt;

  List<HymnStage> get stages => _catalog.stages;
  List<HymnOccasion> get occasions => _catalog.occasions;

  bool get hasActiveFilters =>
      _stageId != null || _occasionId != null || _search.trim().isNotEmpty;

  List<Hymn> get visibleHymns {
    final needle = _normalize(_search);
    final hymns = _catalog.hymns.where((hymn) {
      if (_stageId != null && hymn.stageId != _stageId) {
        return false;
      }
      if (_occasionId != null && (hymn.occasionId ?? '') != _occasionId) {
        return false;
      }
      if (needle.isNotEmpty && !_normalize(hymn.title).contains(needle)) {
        return false;
      }
      return true;
    }).toList();

    hymns.sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      return byOrder != 0 ? byOrder : a.title.compareTo(b.title);
    });
    return hymns;
  }

  HymnDownload? downloadFor(String hymnId) => _downloads[hymnId];

  String stageNameFor(String? stageId) {
    final stage = _catalog.stageById(stageId);
    if (stage == null) {
      return '';
    }
    return stage.displayName;
  }

  String occasionNameFor(String? occasionId) {
    final occasion = _catalog.occasionById(occasionId);
    return occasion?.name ?? '';
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    _isInitialized = true;
    _isOnline = await connectivity.isOnline();
    await _readCache();
    await downloadManager?.initialize();
    _applyDownloadSnapshot();
    if (_isOnline) {
      await refresh();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> refresh() async {
    if (_isRefreshing) {
      return false;
    }
    _isRefreshing = true;
    _lastRefreshFailed = false;
    notifyListeners();

    var succeeded = false;
    try {
      _catalog = await repository.refresh();
      _downloads = await repository.downloadsByHymn();
      succeeded = true;
    } catch (_) {
      _lastRefreshFailed = true;
    } finally {
      _isRefreshing = false;
      _isLoading = false;
      notifyListeners();
    }
    return succeeded;
  }

  Future<void> reloadDownloads() async {
    final manager = downloadManager;
    if (manager != null) {
      await manager.initialize();
      _applyDownloadSnapshot();
      return;
    }
    _downloads = await repository.downloadsByHymn();
    notifyListeners();
  }

  Future<bool> downloadHymn(Hymn hymn) async {
    final succeeded = await downloadManager?.downloadHymn(hymn) ?? false;
    if (downloadManager != null) {
      _applyDownloadSnapshot();
    }
    return succeeded;
  }

  Future<int> downloadMany(Iterable<Hymn> hymns) async {
    final manager = downloadManager;
    if (manager == null) {
      return 0;
    }
    final succeeded = await manager.downloadMany(hymns);
    _applyDownloadSnapshot();
    return succeeded;
  }

  Future<int> downloadVisible() => downloadMany(visibleHymns);

  Future<int> downloadStage(String stageId) =>
      downloadMany(_catalog.hymns.where((hymn) => hymn.stageId == stageId));

  Future<int> downloadOccasion(String occasionId) => downloadMany(
    _catalog.hymns.where((hymn) => hymn.occasionId == occasionId),
  );

  Future<void> cancelDownload(String hymnId) async {
    await downloadManager?.cancel(hymnId);
    _applyDownloadSnapshot();
  }

  void _onDownloadsChanged() {
    _applyDownloadSnapshot();
    notifyListeners();
  }

  void _applyDownloadSnapshot() {
    final manager = downloadManager;
    if (manager != null) {
      _downloads = {for (final item in manager.downloads) item.hymnId: item};
    }
  }

  void setSearch(String value) {
    if (_search == value) {
      return;
    }
    _search = value;
    notifyListeners();
  }

  void selectStage(String? stageId) {
    if (_stageId == stageId) {
      return;
    }
    _stageId = stageId;
    notifyListeners();
  }

  void selectOccasion(String? occasionId) {
    if (_occasionId == occasionId) {
      return;
    }
    _occasionId = occasionId;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) {
      return;
    }
    _search = '';
    _stageId = null;
    _occasionId = null;
    notifyListeners();
  }

  Future<void> _readCache() async {
    try {
      _catalog = await repository.readCache();
      _downloads = await repository.downloadsByHymn();
    } catch (_) {
      _catalog = HymnCatalog.empty;
    }
  }

  void _onConnectivity(bool online) {
    if (_isOnline == online) {
      return;
    }
    _isOnline = online;
    notifyListeners();
    if (online && _isInitialized) {
      refresh();
    }
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  @override
  void dispose() {
    _onlineSubscription?.cancel();
    if (downloadManager != null && _downloadSubscription != null) {
      downloadManager!.removeListener(_downloadSubscription!);
    }
    super.dispose();
  }
}
