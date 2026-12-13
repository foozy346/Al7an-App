import 'package:al7an_app/features/hymns/data/hymn_catalog_remote.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';

class FakeHymnCatalogRemote implements HymnCatalogRemote {
  RemoteHymnCatalog? payload;
  Object? error;
  int calls = 0;

  @override
  Future<RemoteHymnCatalog> fetchPublishedCatalog() async {
    calls++;
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    final value = payload;
    if (value == null) {
      throw StateError('FakeHymnCatalogRemote.payload was not set');
    }
    return value;
  }
}

HymnStage stage(
  String id, {
  String? nameAr,
  int sortOrder = 1,
  bool isActive = true,
}) => HymnStage(
  id: id,
  nameAr: nameAr ?? 'مرحلة $id',
  nameEn: 'Stage $id',
  sortOrder: sortOrder,
  isActive: isActive,
);

HymnOccasion occasion(String id, {String? name, int sortOrder = 1}) =>
    HymnOccasion(
      id: id,
      name: name ?? 'مناسبة $id',
      type: 'feast',
      sortOrder: sortOrder,
    );

Hymn hymn(
  String id, {
  String? title,
  String stageId = 'stage-1',
  String? occasionId,
  String? audioPath,
  bool isPublished = true,
  int sortOrder = 1,
}) => Hymn(
  id: id,
  title: title ?? 'لحن $id',
  stageId: stageId,
  occasionId: occasionId,
  audioPath: audioPath,
  copticText: 'Ϯϣⲙⲟⲩ',
  transliteration: 'Ti-shmou',
  arabicText: 'المجد لله',
  sortOrder: sortOrder,
  isPublished: isPublished,
  updatedAt: DateTime.utc(2026, 12, 12),
);

RemoteHymnCatalog catalog({
  List<HymnStage>? stages,
  List<HymnOccasion>? occasions,
  List<Hymn>? hymns,
}) => RemoteHymnCatalog(
  stages: stages ?? [stage('stage-1')],
  occasions: occasions ?? [occasion('occasion-1')],
  hymns: hymns ?? [hymn('hymn-1', occasionId: 'occasion-1')],
);
