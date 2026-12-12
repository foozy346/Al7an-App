/// Local download state for one hymn recording.
enum DownloadState {
  queued,
  downloading,
  completed,
  failed,
  canceled;

  static DownloadState fromDatabase(String? value) {
    for (final state in DownloadState.values) {
      if (state.name == value) {
        return state;
      }
    }
    return DownloadState.queued;
  }

  bool get isActive =>
      this == DownloadState.queued || this == DownloadState.downloading;

  bool get isComplete => this == DownloadState.completed;
}

class HymnDownload {
  const HymnDownload({
    required this.hymnId,
    this.audioPath,
    this.localPath,
    this.fileSizeBytes = 0,
    this.receivedBytes = 0,
    this.state = DownloadState.queued,
    this.errorMessage,
    this.updatedAt,
    this.completedAt,
  });

  final String hymnId;
  final String? audioPath;
  final String? localPath;
  final int fileSizeBytes;
  final int receivedBytes;
  final DownloadState state;
  final String? errorMessage;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  bool get isComplete =>
      state == DownloadState.completed && (localPath ?? '').isNotEmpty;

  double? get progress {
    if (state == DownloadState.completed) {
      return 1;
    }
    if (fileSizeBytes <= 0) {
      return null;
    }
    final ratio = receivedBytes / fileSizeBytes;
    return ratio.clamp(0.0, 1.0);
  }
}
