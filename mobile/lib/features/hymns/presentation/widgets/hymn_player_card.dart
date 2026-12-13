import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Compact player used at the top of the hymn reader.
class HymnPlayerCard extends StatelessWidget {
  const HymnPlayerCard({
    super.key,
    required this.controller,
    required this.hymn,
  });

  final HymnAudioController controller;
  final Hymn hymn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          key: const Key('hymnPlayerCard'),
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.45,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.audioRecording,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (controller.isLoading)
                    const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        key: Key('playerLoading'),
                        strokeWidth: 2,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (controller.audioUnavailable)
                _Message(text: l10n.audioNoRecording)
              else if (controller.hasError)
                _Error(
                  message: l10n.audioFailed,
                  onRetry: () => controller.loadHymn(hymn),
                )
              else
                _Controls(controller: controller, l10n: l10n),
            ],
          ),
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.controller, required this.l10n});

  final HymnAudioController controller;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxMillis = controller.duration.inMilliseconds > 0
        ? controller.duration.inMilliseconds.toDouble()
        : 1.0;
    final positionMillis = controller.position.inMilliseconds
        .clamp(0, maxMillis.toInt())
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.filled(
              key: const Key('playerPlayPause'),
              onPressed: controller.isPrepared
                  ? controller.togglePlay
                  : () => controller.loadHymn(controller.hymn!, autoplay: true),
              tooltip: controller.isPlaying ? l10n.pause : l10n.play,
              icon: Icon(
                controller.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Slider(
                key: const Key('playerSeek'),
                value: positionMillis,
                max: maxMillis,
                onChanged: controller.isPrepared
                    ? (value) =>
                          controller.seek(Duration(milliseconds: value.round()))
                    : null,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Text(
                _format(controller.position),
                key: const Key('playerPosition'),
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              Text(
                _format(controller.duration),
                key: const Key('playerDuration'),
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _Label(text: l10n.playbackSpeed),
        Wrap(
          spacing: 6,
          children: [
            for (final speed in HymnAudioController.supportedSpeeds)
              ChoiceChip(
                key: Key('speed_${_speedKey(speed)}'),
                label: Text(_speedLabel(speed)),
                selected: controller.speed == speed,
                onSelected: (_) => controller.setSpeed(speed),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 8),
        _Label(text: l10n.loopMode),
        Wrap(
          spacing: 6,
          children: [
            for (final mode in HymnLoopMode.values)
              ChoiceChip(
                key: Key('loop_${mode.name}'),
                label: Text(_loopLabel(l10n, mode)),
                selected: controller.loopMode == mode,
                onSelected: (_) => controller.setLoopMode(mode),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        if (controller.loopMode == HymnLoopMode.segment ||
            controller.isSegmentEditing) ...[
          const SizedBox(height: 10),
          _SegmentEditor(controller: controller, l10n: l10n),
        ],
      ],
    );
  }

  static String _format(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static String _speedLabel(double value) {
    final text = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
    return '${text}x';
  }

  static String _speedKey(double value) =>
      value.toString().replaceAll('.', '_');

  static String _loopLabel(AppLocalizations l10n, HymnLoopMode mode) {
    return switch (mode) {
      HymnLoopMode.off => l10n.loopOff,
      HymnLoopMode.whole => l10n.loopWhole,
      HymnLoopMode.segment => l10n.loopSegment,
    };
  }
}

class _SegmentEditor extends StatelessWidget {
  const _SegmentEditor({required this.controller, required this.l10n});

  final HymnAudioController controller;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = controller.segmentDraftStart;
    final end = controller.segmentDraftEnd;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('markSegmentStart'),
                onPressed: () =>
                    controller.setSegmentDraftStart(controller.position),
                icon: const Icon(Icons.vertical_align_bottom_rounded, size: 15),
                label: Text(
                  '${l10n.segmentStart}: ${start == null ? '--' : _Controls._format(start)}',
                  style: const TextStyle(fontSize: 10.5),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('markSegmentEnd'),
                onPressed: () =>
                    controller.setSegmentDraftEnd(controller.position),
                icon: const Icon(Icons.vertical_align_top_rounded, size: 15),
                label: Text(
                  '${l10n.segmentEnd}: ${end == null ? '--' : _Controls._format(end)}',
                  style: const TextStyle(fontSize: 10.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                key: const Key('applySegment'),
                onPressed: start != null && end != null
                    ? () => controller.applySegment()
                    : null,
                child: Text(l10n.applySegment),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('clearSegment'),
              onPressed: controller.clearSegment,
              tooltip: l10n.clearSegment,
              icon: const Icon(Icons.layers_clear_rounded, size: 19),
            ),
          ],
        ),
        if (controller.segmentInvalid) ...[
          const SizedBox(height: 4),
          Text(
            l10n.invalidSegment,
            key: const Key('segmentInvalid'),
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 11.5,
        height: 1.5,
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 17,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 6),
        Expanded(child: _Message(text: message)),
        TextButton(
          key: const Key('retryAudioButton'),
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).retry),
        ),
      ],
    );
  }
}
