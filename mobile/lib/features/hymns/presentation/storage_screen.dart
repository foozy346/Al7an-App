import 'package:al7an_app/features/hymns/data/hymn_download_manager.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Lists downloaded hymns, their sizes and the actions to retry or delete them.
class StorageScreen extends StatefulWidget {
  const StorageScreen({
    super.key,
    required this.manager,
    required this.repository,
  });

  final HymnDownloadManager manager;
  final HymnRepository repository;

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  HymnCatalog? _catalog;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    widget.manager.addListener(_onManagerChanged);
    _load();
  }

  @override
  void dispose() {
    widget.manager.removeListener(_onManagerChanged);
    super.dispose();
  }

  void _onManagerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      await widget.manager.initialize();
      final catalog = await widget.repository.readCache();
      if (!mounted) {
        return;
      }
      setState(() {
        _catalog = catalog;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final downloads = widget.manager.downloads;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.storageTitle),
            Text(
              l10n.storageSubtitle,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (downloads.isNotEmpty)
            IconButton(
              key: const Key('deleteAllDownloads'),
              onPressed: _deleteAll,
              tooltip: l10n.deleteAllDownloads,
              icon: const Icon(Icons.delete_sweep_rounded),
            ),
        ],
      ),
      body: _buildBody(l10n, theme, downloads),
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    ThemeData theme,
    List<HymnDownload> downloads,
  ) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(key: Key('storageLoading')),
      );
    }
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 50,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.storageLoadError,
                key: const Key('storageError'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: _load, child: Text(l10n.retry)),
            ],
          ),
        ),
      );
    }
    if (downloads.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.download_done_rounded,
                size: 54,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.55,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.storageEmptyTitle,
                key: const Key('storageEmpty'),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.storageEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sorted = [...downloads]..sort((a, b) => a.hymnId.compareTo(b.hymnId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        Container(
          key: const Key('storageTotalSize'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.45,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(
                Icons.sd_storage_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.storageUsed,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatBytes(widget.manager.completedBytes),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                l10n.totalCount(downloads.length),
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final download in sorted) ...[
          _DownloadRow(
            key: Key('storageDownload_${download.hymnId}'),
            download: download,
            hymn: _catalog?.hymnById(download.hymnId),
            onRetry: () => widget.manager.downloadHymn(
              _catalog!.hymnById(download.hymnId)!,
            ),
            onCancel: () => widget.manager.cancel(download.hymnId),
            onDelete: () => _deleteOne(download),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _deleteOne(HymnDownload download) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(l10n.deleteOneConfirm, l10n.delete);
    if (!confirmed) {
      return;
    }
    await widget.manager.deleteDownload(download.hymnId);
  }

  Future<void> _deleteAll() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(l10n.deleteAllConfirm, l10n.delete);
    if (!confirmed) {
      return;
    }
    await widget.manager.deleteAll();
  }

  Future<bool> _confirm(String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              key: const Key('cancelDelete'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('confirmDelete'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024;
    if (mb < 1024) {
      return '${mb.toStringAsFixed(1)} MB';
    }
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({
    super.key,
    required this.download,
    required this.hymn,
    required this.onRetry,
    required this.onCancel,
    required this.onDelete,
  });

  final HymnDownload download;
  final Hymn? hymn;
  final VoidCallback onRetry;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isActive = download.state.isActive;
    final isFailed = download.state == DownloadState.failed;
    final progress = download.progress;
    final bytes = download.fileSizeBytes > 0
        ? download.fileSizeBytes
        : download.receivedBytes;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF13253F) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF27405F) : const Color(0xFFE9DCCB),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      (isFailed
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary)
                          .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isFailed
                      ? Icons.error_outline_rounded
                      : isActive
                      ? Icons.downloading_rounded
                      : Icons.offline_pin_rounded,
                  size: 21,
                  color: isFailed
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hymn?.title ?? download.hymnId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _statusText(l10n, isActive, isFailed, progress),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isFailed
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _StorageScreenState._formatBytes(bytes),
                key: Key('storageSize_${download.hymnId}'),
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isActive)
                IconButton(
                  key: Key('storageCancel_${download.hymnId}'),
                  onPressed: onCancel,
                  tooltip: l10n.cancelDownload,
                  icon: const Icon(Icons.close_rounded, size: 19),
                )
              else if (isFailed && hymn != null)
                IconButton(
                  key: Key('storageRetry_${download.hymnId}'),
                  onPressed: onRetry,
                  tooltip: l10n.retryDownload,
                  icon: const Icon(Icons.refresh_rounded, size: 19),
                ),
              IconButton(
                key: Key('storageDelete_${download.hymnId}'),
                onPressed: onDelete,
                tooltip: l10n.deleteDownload,
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _statusText(
    AppLocalizations l10n,
    bool isActive,
    bool isFailed,
    double? progress,
  ) {
    if (isFailed) {
      return l10n.downloadFailed;
    }
    if (isActive) {
      return progress == null
          ? l10n.downloadingAction
          : '${l10n.downloadingAction} ${l10n.downloadProgress((progress * 100).round())}';
    }
    return l10n.downloadedBadge;
  }
}
