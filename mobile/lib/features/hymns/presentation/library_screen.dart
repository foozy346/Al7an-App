import 'dart:async';

import 'package:al7an_app/features/hymns/application/library_controller.dart';
import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/presentation/widgets/connectivity_badge.dart';
import 'package:al7an_app/features/hymns/presentation/widgets/hymn_tile.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.controller,
    required this.connectivity,
    this.onOpenHymn,
    this.onOpenStorage,
  });

  final LibraryController controller;
  final ConnectivityService connectivity;
  final ValueChanged<Hymn>? onOpenHymn;
  final VoidCallback? onOpenStorage;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.search);
    widget.controller.initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.libraryTitle),
                Text(
                  l10n.librarySubtitle,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.controller.downloadManager != null) ...[
                PopupMenuButton<_BulkDownload>(
                  key: const Key('downloadMenu'),
                  tooltip: l10n.downloadAll,
                  icon: const Icon(Icons.download_for_offline_rounded),
                  onSelected: (value) => _startBulkDownload(context, value),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _BulkDownload.visible,
                      child: Text(l10n.downloadAll),
                    ),
                    if (widget.controller.stageId != null)
                      PopupMenuItem(
                        value: _BulkDownload.stage,
                        child: Text(l10n.downloadStage),
                      ),
                    if (widget.controller.occasionId != null)
                      PopupMenuItem(
                        value: _BulkDownload.occasion,
                        child: Text(l10n.downloadOccasion),
                      ),
                  ],
                ),
              ],
              IconButton(
                key: const Key('openStorageButton'),
                onPressed: widget.onOpenStorage,
                tooltip: l10n.storageTitle,
                icon: const Icon(Icons.download_done_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildStatus(context)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildSearch(context)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildFilters(context)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  sliver: SliverToBoxAdapter(child: _buildCount(context)),
                ),
                ..._buildContent(context),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatus(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final syncedAt = widget.controller.lastSyncedAt;
    final time = syncedAt == null
        ? null
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(syncedAt.toLocal()));

    return Row(
      children: [
        ConnectivityBadge(service: widget.connectivity, compact: true),
        if (time != null) ...[
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.lastSynced(time),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ),
        ] else
          const Spacer(),
        if (widget.controller.isRefreshing)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }

  Widget _buildSearch(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('hymnSearchField'),
      controller: _searchController,
      onChanged: widget.controller.setSearch,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: l10n.searchHymnsHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: widget.controller.search.isEmpty
            ? null
            : IconButton(
                key: const Key('clearSearchButton'),
                onPressed: () {
                  _searchController.clear();
                  widget.controller.setSearch('');
                },
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = widget.controller;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _FilterDropdown(
                key: const Key('stageFilter'),
                label: l10n.filterStage,
                value: controller.stageId,
                allLabel: l10n.filterAll,
                items: [
                  for (final stage in controller.stages)
                    DropdownMenuItem(
                      value: stage.id,
                      child: Text(
                        stage.displayName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: controller.selectStage,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FilterDropdown(
                key: const Key('occasionFilter'),
                label: l10n.filterOccasion,
                value: controller.occasionId,
                allLabel: l10n.filterAll,
                items: [
                  for (final occasion in controller.occasions)
                    DropdownMenuItem(
                      value: occasion.id,
                      child: Text(
                        occasion.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: controller.selectOccasion,
              ),
            ),
          ],
        ),
        if (controller.hasActiveFilters)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('clearFiltersButton'),
              onPressed: () {
                _searchController.clear();
                controller.clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
              label: Text(l10n.clearFilters),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCount(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Text(
      l10n.hymnCount(widget.controller.visibleHymns.length),
      key: const Key('libraryCount'),
      style: TextStyle(
        color: theme.colorScheme.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  void _startBulkDownload(BuildContext context, _BulkDownload kind) {
    final l10n = AppLocalizations.of(context);
    final controller = widget.controller;
    final stageId = controller.stageId;
    final occasionId = controller.occasionId;

    final target = switch (kind) {
      _BulkDownload.visible => controller.visibleHymns,
      _BulkDownload.stage =>
        controller.catalog.hymns
            .where((hymn) => hymn.stageId == stageId)
            .toList(),
      _BulkDownload.occasion =>
        controller.catalog.hymns
            .where((hymn) => hymn.occasionId == occasionId)
            .toList(),
    };
    final downloadable = target.where((hymn) => hymn.hasAudio).toList();

    final messenger = ScaffoldMessenger.of(context);
    if (downloadable.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.downloadNoHymns)));
      return;
    }

    final future = switch (kind) {
      _BulkDownload.visible => controller.downloadMany(downloadable),
      _BulkDownload.stage => controller.downloadStage(stageId!),
      _BulkDownload.occasion => controller.downloadOccasion(occasionId!),
    };
    unawaited(future);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.downloadAllStarted(downloadable.length))),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    final controller = widget.controller;
    final l10n = AppLocalizations.of(context);

    if (controller.isLoading && controller.catalog.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(key: Key('libraryLoading')),
          ),
        ),
      ];
    }

    if (controller.catalog.isEmpty && controller.lastRefreshFailed) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _MessageState(
            key: const Key('libraryError'),
            icon: Icons.cloud_off_rounded,
            title: l10n.libraryLoadError,
            actionLabel: l10n.retry,
            onAction: controller.refresh,
          ),
        ),
      ];
    }

    if (controller.catalog.hymns.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _MessageState(
            key: const Key('libraryEmpty'),
            icon: Icons.library_music_outlined,
            title: l10n.libraryEmptyTitle,
            body: l10n.libraryEmptyBody,
          ),
        ),
      ];
    }

    final hymns = controller.visibleHymns;
    if (hymns.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _MessageState(
            key: const Key('libraryNoResults'),
            icon: Icons.search_off_rounded,
            title: l10n.libraryNoResultsTitle,
            body: l10n.libraryNoResultsBody,
            actionLabel: l10n.clearFilters,
            onAction: () {
              _searchController.clear();
              controller.clearFilters();
            },
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverList.separated(
          itemCount: hymns.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final hymn = hymns[index];
            return HymnTile(
              hymn: hymn,
              stageName: controller.stageNameFor(hymn.stageId),
              occasionName: controller.occasionNameFor(hymn.occasionId),
              download: controller.downloadFor(hymn.id),
              onTap: () => widget.onOpenHymn?.call(hymn),
              onDownload: hymn.hasAudio
                  ? () => unawaited(controller.downloadHymn(hymn))
                  : null,
              onCancelDownload: () =>
                  unawaited(controller.cancelDownload(hymn.id)),
              onRetryDownload: () => unawaited(controller.downloadHymn(hymn)),
            );
          },
        ),
      ),
    ];
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.allLabel,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final String allLabel;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          isExpanded: true,
          hint: Text(label),
          borderRadius: BorderRadius.circular(14),
          items: [
            DropdownMenuItem<String?>(value: null, child: Text(allLabel)),
            ...items,
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 52,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

enum _BulkDownload { visible, stage, occasion }
