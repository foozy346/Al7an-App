import 'package:al7an_app/features/hymns/application/hymn_reader_controller.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('font size defaults, clamps and persists across controllers', () async {
    final controller = HymnReaderController(repository: repository);
    await controller.load();
    expect(controller.fontSize, HymnReaderController.defaultFontSize);

    await controller.increaseFont();
    expect(controller.fontSize, 22);
    expect(await repository.readSetting(HymnReaderController.fontKey), '22');

    final restored = HymnReaderController(repository: repository);
    await restored.load();
    expect(restored.fontSize, 22);

    await restored.setFontSize(4);
    expect(restored.fontSize, HymnReaderController.minFontSize);

    await restored.setFontSize(999);
    expect(restored.fontSize, HymnReaderController.maxFontSize);

    await restored.resetFont();
    expect(restored.fontSize, HymnReaderController.defaultFontSize);
    expect(
      await repository.readSetting(HymnReaderController.fontKey),
      '${HymnReaderController.defaultFontSize.toInt()}',
    );
  });

  test('column visibility toggles and persists', () async {
    final controller = HymnReaderController(repository: repository);
    await controller.load();
    expect(controller.visibleColumns, HymnTextColumn.values);

    await controller.toggleColumn(HymnTextColumn.coptic);
    await controller.toggleColumn(HymnTextColumn.arabic);
    expect(controller.isVisible(HymnTextColumn.coptic), isFalse);
    expect(controller.isVisible(HymnTextColumn.transliteration), isTrue);
    expect(controller.isVisible(HymnTextColumn.arabic), isFalse);
    expect(controller.visibleColumns, [HymnTextColumn.transliteration]);

    final restored = HymnReaderController(repository: repository);
    await restored.load();
    expect(restored.isVisible(HymnTextColumn.coptic), isFalse);
    expect(restored.isVisible(HymnTextColumn.transliteration), isTrue);
    expect(restored.isVisible(HymnTextColumn.arabic), isFalse);
  });
}
