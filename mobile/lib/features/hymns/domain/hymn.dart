/// Immutable domain models for the mobile hymn library.
///
/// They are deliberately separate from the Drift rows and the Supabase maps so
/// the UI never depends on a storage detail.
library;

class HymnStage {
  const HymnStage({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.description,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String nameAr;
  final String? nameEn;
  final String? description;
  final int sortOrder;
  final bool isActive;

  String get displayName =>
      nameAr.trim().isEmpty ? (nameEn ?? '') : nameAr.trim();

  @override
  bool operator ==(Object other) =>
      other is HymnStage &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.nameEn == nameEn &&
      other.description == description &&
      other.sortOrder == sortOrder &&
      other.isActive == isActive;

  @override
  int get hashCode =>
      Object.hash(id, nameAr, nameEn, description, sortOrder, isActive);
}

class HymnOccasion {
  const HymnOccasion({
    required this.id,
    required this.name,
    required this.type,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String type;
  final int sortOrder;

  @override
  bool operator ==(Object other) =>
      other is HymnOccasion &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, name, type, sortOrder);
}

class Hymn {
  const Hymn({
    required this.id,
    required this.title,
    required this.stageId,
    this.occasionId,
    this.audioPath,
    required this.copticText,
    required this.transliteration,
    required this.arabicText,
    required this.sortOrder,
    required this.isPublished,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String stageId;
  final String? occasionId;
  final String? audioPath;
  final String copticText;
  final String transliteration;
  final String arabicText;
  final int sortOrder;
  final bool isPublished;
  final DateTime? updatedAt;

  bool get hasAudio => (audioPath ?? '').trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is Hymn &&
      other.id == id &&
      other.title == title &&
      other.stageId == stageId &&
      other.occasionId == occasionId &&
      other.audioPath == audioPath &&
      other.copticText == copticText &&
      other.transliteration == transliteration &&
      other.arabicText == arabicText &&
      other.sortOrder == sortOrder &&
      other.isPublished == isPublished &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    stageId,
    occasionId,
    audioPath,
    copticText,
    transliteration,
    arabicText,
    sortOrder,
    isPublished,
    updatedAt,
  );
}

/// One complete catalogue as shown by the library.
class HymnCatalog {
  const HymnCatalog({
    required this.stages,
    required this.occasions,
    required this.hymns,
    this.lastSyncedAt,
  });

  static const empty = HymnCatalog(stages: [], occasions: [], hymns: []);

  final List<HymnStage> stages;
  final List<HymnOccasion> occasions;
  final List<Hymn> hymns;
  final DateTime? lastSyncedAt;

  bool get isEmpty => stages.isEmpty && occasions.isEmpty && hymns.isEmpty;

  HymnStage? stageById(String? id) {
    if (id == null) {
      return null;
    }
    for (final stage in stages) {
      if (stage.id == id) {
        return stage;
      }
    }
    return null;
  }

  HymnOccasion? occasionById(String? id) {
    if (id == null) {
      return null;
    }
    for (final occasion in occasions) {
      if (occasion.id == id) {
        return occasion;
      }
    }
    return null;
  }

  Hymn? hymnById(String id) {
    for (final hymn in hymns) {
      if (hymn.id == id) {
        return hymn;
      }
    }
    return null;
  }
}

/// A catalogue payload returned by Supabase.
class RemoteHymnCatalog {
  const RemoteHymnCatalog({
    required this.stages,
    required this.occasions,
    required this.hymns,
  });

  final List<HymnStage> stages;
  final List<HymnOccasion> occasions;
  final List<Hymn> hymns;
}
