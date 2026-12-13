import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:flutter/foundation.dart';

enum HymnTextColumn { coptic, transliteration, arabic }

/// Persists the reader's font size and column visibility on the device.
class HymnReaderController extends ChangeNotifier {
  HymnReaderController({required this.repository, double defaultFontSize = 20})
    : _fontSize = defaultFontSize;

  static const double minFontSize = 14;
  static const double maxFontSize = 36;
  static const double fontSizeStep = 2;
  static const double defaultFontSize = 20;

  static const fontKey = 'reader.font_size';
  static const _copticKey = 'reader.show_coptic';
  static const _transliterationKey = 'reader.show_transliteration';
  static const _arabicKey = 'reader.show_arabic';

  final HymnRepository repository;

  double _fontSize;
  bool _showCoptic = true;
  bool _showTransliteration = true;
  bool _showArabic = true;
  bool _isLoaded = false;

  double get fontSize => _fontSize;
  bool get isLoaded => _isLoaded;

  bool isVisible(HymnTextColumn column) {
    switch (column) {
      case HymnTextColumn.coptic:
        return _showCoptic;
      case HymnTextColumn.transliteration:
        return _showTransliteration;
      case HymnTextColumn.arabic:
        return _showArabic;
    }
  }

  List<HymnTextColumn> get visibleColumns => [
    for (final column in HymnTextColumn.values)
      if (isVisible(column)) column,
  ];

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }
    _isLoaded = true;

    try {
      final rawFont = await repository.readSetting(fontKey);
      final parsed = double.tryParse(rawFont ?? '');
      if (parsed != null) {
        _fontSize = parsed.clamp(minFontSize, maxFontSize);
      }
      _showCoptic = await _readFlag(_copticKey, fallback: true);
      _showTransliteration = await _readFlag(
        _transliterationKey,
        fallback: true,
      );
      _showArabic = await _readFlag(_arabicKey, fallback: true);
    } catch (_) {
      // Keep the defaults when the local store is unavailable.
    }
    notifyListeners();
  }

  Future<void> setFontSize(double value) async {
    final next = value.clamp(minFontSize, maxFontSize).toDouble();
    if (next == _fontSize) {
      return;
    }
    _fontSize = next;
    notifyListeners();
    await _persist(fontKey, _formatSize(next));
  }

  Future<void> increaseFont() => setFontSize(_fontSize + fontSizeStep);

  Future<void> decreaseFont() => setFontSize(_fontSize - fontSizeStep);

  Future<void> resetFont() => setFontSize(defaultFontSize);

  Future<void> toggleColumn(HymnTextColumn column) async {
    switch (column) {
      case HymnTextColumn.coptic:
        _showCoptic = !_showCoptic;
        await _persist(_copticKey, _showCoptic);
      case HymnTextColumn.transliteration:
        _showTransliteration = !_showTransliteration;
        await _persist(_transliterationKey, _showTransliteration);
      case HymnTextColumn.arabic:
        _showArabic = !_showArabic;
        await _persist(_arabicKey, _showArabic);
    }
    notifyListeners();
  }

  Future<bool> _readFlag(String key, {required bool fallback}) async {
    final raw = await repository.readSetting(key);
    if (raw == null) {
      return fallback;
    }
    return raw == 'true';
  }

  Future<void> _persist(String key, Object value) async {
    try {
      await repository.writeSetting(key, '$value');
    } catch (_) {
      // The UI already reflects the new value; persistence is best-effort.
    }
  }

  static String _formatSize(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }
}
