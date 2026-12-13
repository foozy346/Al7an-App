import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/application/hymn_reader_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/presentation/widgets/hymn_player_card.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Distinguishes a tap in the library so the detail route does not need a
/// second database lookup for the common case.
class HymnDetailArgs {
  const HymnDetailArgs({
    required this.hymn,
    this.stageName = '',
    this.occasionName = '',
  });

  final Hymn hymn;
  final String stageName;
  final String occasionName;
}

class HymnDetailScreen extends StatefulWidget {
  const HymnDetailScreen({
    super.key,
    required this.hymn,
    required this.controller,
    this.audioController,
    this.stageName = '',
    this.occasionName = '',
  });

  final Hymn hymn;
  final HymnReaderController controller;
  final HymnAudioController? audioController;
  final String stageName;
  final String occasionName;

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
    widget.audioController?.loadHymn(widget.hymn);
  }

  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hymn = widget.hymn;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(hymn.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  l10n.readerTitle,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                _buildMetadata(context),
                if (widget.audioController != null)
                  HymnPlayerCard(
                    controller: widget.audioController!,
                    hymn: hymn,
                  ),
                _buildColumnToggles(context),
                _buildFontControls(context),
                const Divider(height: 1),
                Expanded(child: _buildReader(context)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetadata(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subtitle = [
      if (widget.stageName.isNotEmpty) widget.stageName,
      if (widget.occasionName.isNotEmpty) widget.occasionName,
    ].join(' • ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          if (subtitle.isNotEmpty)
            Expanded(
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            const Spacer(),
          _MetaBadge(
            icon: widget.hymn.hasAudio
                ? Icons.graphic_eq_rounded
                : Icons.music_off_rounded,
            label: widget.hymn.hasAudio ? l10n.hasAudio : l10n.noAudio,
            tone: widget.hymn.hasAudio
                ? AppPalette.navyBright
                : theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildColumnToggles(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _ColumnChip(
            key: const Key('toggleCoptic'),
            label: l10n.textCoptic,
            selected: widget.controller.isVisible(HymnTextColumn.coptic),
            onSelected: () =>
                widget.controller.toggleColumn(HymnTextColumn.coptic),
          ),
          _ColumnChip(
            key: const Key('toggleTransliteration'),
            label: l10n.textTransliteration,
            selected: widget.controller.isVisible(
              HymnTextColumn.transliteration,
            ),
            onSelected: () =>
                widget.controller.toggleColumn(HymnTextColumn.transliteration),
          ),
          _ColumnChip(
            key: const Key('toggleArabic'),
            label: l10n.textArabic,
            selected: widget.controller.isVisible(HymnTextColumn.arabic),
            onSelected: () =>
                widget.controller.toggleColumn(HymnTextColumn.arabic),
          ),
        ],
      ),
    );
  }

  Widget _buildFontControls(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final size = widget.controller.fontSize.toInt();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Icon(
            Icons.text_fields_rounded,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            l10n.fontSizeLabel,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            key: const Key('decreaseFont'),
            onPressed: widget.controller.decreaseFont,
            tooltip: l10n.decreaseFont,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$size',
              key: const Key('fontSizeValue'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            key: const Key('increaseFont'),
            onPressed: widget.controller.increaseFont,
            tooltip: l10n.increaseFont,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          IconButton(
            key: const Key('resetFont'),
            onPressed: widget.controller.resetFont,
            tooltip: l10n.resetFont,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildReader(BuildContext context) {
    final columns = widget.controller.visibleColumns;
    if (columns.isEmpty) {
      return _ReaderMessage(
        text: AppLocalizations.of(context).readerSelectColumns,
      );
    }

    final fontSize = widget.controller.fontSize;
    final panels = {
      for (final column in columns)
        column: _TextPanel(
          column: column,
          text: switch (column) {
            HymnTextColumn.coptic => widget.hymn.copticText,
            HymnTextColumn.transliteration => widget.hymn.transliteration,
            HymnTextColumn.arabic => widget.hymn.arabicText,
          },
          fontSize: fontSize,
        ),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 760 && columns.length > 1) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < columns.length; index++) ...[
                if (index > 0) const VerticalDivider(width: 1),
                Expanded(child: panels[columns[index]]!),
              ],
            ],
          );
        }

        if (columns.length == 1) {
          return panels[columns.first]!;
        }

        return DefaultTabController(
          length: columns.length,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  for (final column in columns)
                    Tab(text: _labelFor(context, column)),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [for (final column in columns) panels[column]!],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _labelFor(BuildContext context, HymnTextColumn column) {
    final l10n = AppLocalizations.of(context);
    switch (column) {
      case HymnTextColumn.coptic:
        return l10n.textCoptic;
      case HymnTextColumn.transliteration:
        return l10n.textTransliteration;
      case HymnTextColumn.arabic:
        return l10n.textArabic;
    }
  }
}

class _TextPanel extends StatelessWidget {
  const _TextPanel({
    required this.column,
    required this.text,
    required this.fontSize,
  });

  final HymnTextColumn column;
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isArabic = column == HymnTextColumn.arabic;
    final isCoptic = column == HymnTextColumn.coptic;
    final label = switch (column) {
      HymnTextColumn.coptic => l10n.textCoptic,
      HymnTextColumn.transliteration => l10n.textTransliteration,
      HymnTextColumn.arabic => l10n.textArabic,
    };
    final panelKey = switch (column) {
      HymnTextColumn.coptic => 'copticPanel',
      HymnTextColumn.transliteration => 'transliterationPanel',
      HymnTextColumn.arabic => 'arabicPanel',
    };
    final textKey = switch (column) {
      HymnTextColumn.coptic => 'copticText',
      HymnTextColumn.transliteration => 'transliterationText',
      HymnTextColumn.arabic => 'arabicText',
    };
    final trimmed = text.trim();

    return Container(
      key: Key(panelKey),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isArabic
                      ? AppPalette.gold
                      : isCoptic
                      ? AppPalette.navyBright
                      : theme.colorScheme.onSurfaceVariant,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SelectableText(
                trimmed.isEmpty ? l10n.textEmpty : trimmed,
                key: Key(textKey),
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontFamily: isCoptic ? 'NotoSansCoptic' : null,
                  color: theme.colorScheme.onSurface,
                  fontSize: fontSize,
                  height: isCoptic ? 2.1 : 1.9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColumnChip extends StatelessWidget {
  const _ColumnChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: tone),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: tone,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 14,
            height: 1.7,
          ),
        ),
      ),
    );
  }
}
