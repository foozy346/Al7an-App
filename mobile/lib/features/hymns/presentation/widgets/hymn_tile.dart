import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HymnTile extends StatelessWidget {
  const HymnTile({
    super.key,
    required this.hymn,
    required this.stageName,
    required this.occasionName,
    required this.download,
    required this.onTap,
    this.onDownload,
    this.onCancelDownload,
    this.onRetryDownload,
  });

  final Hymn hymn;
  final String stageName;
  final String occasionName;
  final HymnDownload? download;
  final VoidCallback onTap;
  final VoidCallback? onDownload;
  final VoidCallback? onCancelDownload;
  final VoidCallback? onRetryDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isComplete = download?.isComplete ?? false;
    final subtitle = [
      if (stageName.isNotEmpty) stageName,
      if (occasionName.isNotEmpty) occasionName,
    ].join(' • ');

    return Material(
      color: isDark ? AppPalette.nightCard : Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('hymnTile_${hymn.id}'),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? AppPalette.gold.withValues(alpha: 0.16)
                  : const Color(0xFFE9DCCB),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppPalette.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isComplete
                        ? Icons.offline_pin_rounded
                        : Icons.music_note_rounded,
                    color: isComplete ? AppPalette.success : AppPalette.gold,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hymn.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 15,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _Badge(
                            icon: hymn.hasAudio
                                ? Icons.graphic_eq_rounded
                                : Icons.music_off_rounded,
                            label: hymn.hasAudio ? l10n.hasAudio : l10n.noAudio,
                            tone: hymn.hasAudio
                                ? AppPalette.navyBright
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          if (isComplete)
                            _Badge(
                              icon: Icons.download_done_rounded,
                              label: l10n.downloadedBadge,
                              tone: AppPalette.success,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _DownloadAction(
                  hymn: hymn,
                  download: download,
                  onDownload: onDownload,
                  onCancelDownload: onCancelDownload,
                  onRetryDownload: onRetryDownload,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DownloadAction extends StatelessWidget {
  const _DownloadAction({
    required this.hymn,
    required this.download,
    this.onDownload,
    this.onCancelDownload,
    this.onRetryDownload,
  });

  final Hymn hymn;
  final HymnDownload? download;
  final VoidCallback? onDownload;
  final VoidCallback? onCancelDownload;
  final VoidCallback? onRetryDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final value = download;
    final key = Key('hymnDownload_${hymn.id}');

    if (value != null && value.state.isActive) {
      final progress = value.progress;
      return SizedBox(
        width: 42,
        height: 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              key: key,
              value: progress,
              strokeWidth: 3,
              color: AppPalette.gold,
            ),
            IconButton(
              key: Key('cancelDownload_${hymn.id}'),
              onPressed: onCancelDownload,
              tooltip: l10n.cancelDownload,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.close_rounded, size: 16),
            ),
          ],
        ),
      );
    }

    if (value != null && value.state == DownloadState.failed) {
      return IconButton(
        key: key,
        onPressed: onRetryDownload,
        tooltip: l10n.retryDownload,
        icon: Icon(
          Icons.refresh_rounded,
          color: theme.colorScheme.error,
          size: 22,
        ),
      );
    }

    if (value != null && value.isComplete) {
      return IconButton(
        key: key,
        onPressed: onDownload,
        tooltip: l10n.downloadedAction,
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppPalette.success,
          size: 23,
        ),
      );
    }

    if (!hymn.hasAudio) {
      return Icon(
        Icons.music_off_rounded,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
        size: 21,
      );
    }

    return IconButton(
      key: key,
      onPressed: onDownload,
      tooltip: l10n.downloadAction,
      icon: Icon(
        Icons.download_rounded,
        color: theme.colorScheme.primary,
        size: 22,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.tone});

  final IconData icon;
  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: tone),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: tone,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
