import 'package:al7an_app/features/hymns/application/hymn_reader_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/presentation/hymn_detail_screen.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves a hymn by id so a deep link or a cold restart can still open the
/// reader. The common library tap passes [initialArgs] to skip the lookup.
class HymnDetailLoader extends StatefulWidget {
  const HymnDetailLoader({
    super.key,
    required this.hymnId,
    required this.repository,
    this.audioController,
    this.initialArgs,
  });

  final String hymnId;
  final HymnRepository repository;
  final HymnAudioController? audioController;
  final HymnDetailArgs? initialArgs;

  @override
  State<HymnDetailLoader> createState() => _HymnDetailLoaderState();
}

class _HymnDetailLoaderState extends State<HymnDetailLoader> {
  late Future<HymnDetailArgs?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<HymnDetailArgs?> _load() async {
    final initial = widget.initialArgs;
    if (initial != null) {
      return initial;
    }

    var catalog = await widget.repository.readCache();
    var hymn = catalog.hymnById(widget.hymnId);
    if (hymn == null) {
      try {
        catalog = await widget.repository.refresh();
        hymn = catalog.hymnById(widget.hymnId);
      } catch (_) {
        // Offline with no cached row: report not found below.
      }
    }
    if (hymn == null) {
      return null;
    }
    return HymnDetailArgs(
      hymn: hymn,
      stageName: catalog.stageById(hymn.stageId)?.displayName ?? '',
      occasionName: catalog.occasionById(hymn.occasionId)?.name ?? '',
    );
  }

  void _retry() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HymnDetailArgs?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(key: Key('hymnDetailLoading')),
            ),
          );
        }

        final args = snapshot.data;
        if (args == null) {
          return _NotFound(onRetry: _retry);
        }

        return HymnDetailScreen(
          hymn: args.hymn,
          controller: HymnReaderController(repository: widget.repository),
          audioController: widget.audioController,
          stageName: args.stageName,
          occasionName: args.occasionName,
        );
      },
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.readerTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.music_off_rounded,
                size: 52,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.hymnNotFound,
                key: const Key('hymnNotFound'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
            ],
          ),
        ),
      ),
    );
  }
}
