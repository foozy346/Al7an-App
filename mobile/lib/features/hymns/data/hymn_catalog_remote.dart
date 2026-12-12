import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fetches the published catalogue that the signed-in library is allowed to
/// see. Drafts stay admin-only on the server.
abstract class HymnCatalogRemote {
  Future<RemoteHymnCatalog> fetchPublishedCatalog();
}

class SupabaseHymnCatalogRemote implements HymnCatalogRemote {
  SupabaseHymnCatalogRemote(this._client);

  final SupabaseClient _client;

  @override
  Future<RemoteHymnCatalog> fetchPublishedCatalog() async {
    final stageRows = await _client
        .from('stages')
        .select('id, name_ar, name_en, description, sort_order, is_active')
        .eq('is_active', true)
        .order('sort_order');
    final occasionRows = await _client
        .from('occasions')
        .select('id, name, type, sort_order')
        .order('sort_order');
    final hymnRows = await _client
        .from('hymns')
        .select(
          'id, title, stage_id, occasion_id, audio_path, coptic_text, '
          'transliteration, arabic_text, sort_order, is_published, updated_at',
        )
        .eq('is_published', true)
        .order('sort_order');

    final stages = [
      for (final row in stageRows)
        HymnStage(
          id: row['id'] as String,
          nameAr: (row['name_ar'] as String?) ?? '',
          nameEn: row['name_en'] as String?,
          description: row['description'] as String?,
          sortOrder: _int(row['sort_order']),
          isActive: (row['is_active'] as bool?) ?? true,
        ),
    ]..sort(_compareStages);

    final occasions = [
      for (final row in occasionRows)
        HymnOccasion(
          id: row['id'] as String,
          name: (row['name'] as String?) ?? '',
          type: (row['type'] as String?) ?? 'annual',
          sortOrder: _int(row['sort_order']),
        ),
    ]..sort(_compareOccasions);

    final hymns = [
      for (final row in hymnRows)
        Hymn(
          id: row['id'] as String,
          title: (row['title'] as String?) ?? '',
          stageId: row['stage_id'] as String,
          occasionId: row['occasion_id'] as String?,
          audioPath: row['audio_path'] as String?,
          copticText: (row['coptic_text'] as String?) ?? '',
          transliteration: (row['transliteration'] as String?) ?? '',
          arabicText: (row['arabic_text'] as String?) ?? '',
          sortOrder: _int(row['sort_order']),
          isPublished: (row['is_published'] as bool?) ?? true,
          updatedAt: DateTime.tryParse((row['updated_at'] as String?) ?? '')
              ?.toLocal(),
        ),
    ]..sort(_compareHymns);

    return RemoteHymnCatalog(
      stages: stages,
      occasions: occasions,
      hymns: hymns,
    );
  }

  static int _int(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value') ?? 0;
  }

  static int _compareStages(HymnStage a, HymnStage b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    return byOrder != 0 ? byOrder : a.displayName.compareTo(b.displayName);
  }

  static int _compareOccasions(HymnOccasion a, HymnOccasion b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
  }

  static int _compareHymns(Hymn a, Hymn b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    return byOrder != 0 ? byOrder : a.title.compareTo(b.title);
  }
}
