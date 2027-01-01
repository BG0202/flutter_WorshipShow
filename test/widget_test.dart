import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:worship_show_project/widgets/main_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:worship_show_project/models/block.dart';
import 'package:worship_show_project/models/song.dart';
import 'package:worship_show_project/storage/song_storage.dart';
import 'package:worship_show_project/widgets/song_editor.dart';

void main() {
  test('legacy text and identity survive migration and rename', () {
    final song = Song.fromJson({'title': 'Praise', 'slides': ['Verse', 'Chorus']},
        legacyId: 'legacy_test');
    expect(song.slides, ['Verse', 'Chorus']);
    expect(song.copyWith(title: 'Renamed').id, song.id);
  });

  test('round trip preserves lyrics, chords and presentation', () {
    final original = Song(title: 'Praise', musicalKey: 'D', blocks: [
      Block(title: 'Verse', content: 'Lyrics', chords: 'D G A',
        texts: ['Lyrics', 'Decoration'],
        textPositions: const [Offset(30, 40), Offset(80, 90)],
        textColor: Colors.red, backgroundColor: Colors.black),
    ]);
    final restored = Song.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.musicalKey, 'D');
    expect(restored.blocks.single.toJson(), original.blocks.single.toJson());
    final copy = restored.copyWith();
    copy.blocks.single.content = 'Changed';
    expect(restored.blocks.single.content, 'Lyrics');
  });

  test('resolution changes scale positions', () {
    final block = Block(title: 'V', content: 'Lyrics',
        textPositions: const [Offset(200, 100)]);
    block.resize(960, 540, '960×540');
    expect(block.textPositions.single, const Offset(100, 50));
  });

  test('same-title songs do not overwrite each other; rename preserves id', () async {
    final dir = await Directory.systemTemp.createTemp('worship_test_');
    addTearDown(() => dir.delete(recursive: true));
    final storage = SongStorage(folderPath: dir.path);
    final a = Song(title: 'Same');
    final b = Song(title: 'Same');
    await Future.wait([storage.saveSong(a), storage.saveSong(b)]);
    expect((await storage.loadSongs()).length, 2);
    await storage.saveSong(a.copyWith(title: 'Renamed'));
    expect((await storage.loadSongs()).map((s) => s.id), containsAll([a.id, b.id]));
    await storage.deleteSong(a.id);
    expect((await storage.loadSongs()).single.id, b.id);
  });

  test('legacy JSON migrates once and corrupt JSON is retained', () async {
    final dir = await Directory.systemTemp.createTemp('worship_legacy_');
    addTearDown(() => dir.delete(recursive: true));
    final legacy = File(dir.path + '/old.json');
    await legacy.writeAsString('{"title":"Old","slides":["Verse"]}');
    final corrupt = File(dir.path + '/broken.json');
    await corrupt.writeAsString('not JSON');
    final storage = SongStorage(folderPath: dir.path);
    final first = (await storage.loadSongs()).single;
    expect(first.slides, ['Verse']);
    expect((await storage.loadSongs()).single.id, first.id);
    expect(await legacy.exists(), isFalse);
    expect(await corrupt.exists(), isTrue);
  });

  testWidgets('editor loads saved sections instead of hard-coded sample slides', (tester) async {
    final song = Song(title: 'Existing', blocks: [
      Block(title: 'Saved section', content: 'Saved lyrics')
    ]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body:
        SongEditor(song: song, onSongChanged: (_) async {}))));
    expect(find.text('Saved section'), findsOneWidget);
    expect(find.text('Saved lyrics'), findsOneWidget);
    expect(find.text('Текст первого блока'), findsNothing);
  });

  testWidgets('secondary click opens custom song menu', (tester) async {
    final song = Song(title: 'Right-click song');
    await tester.pumpWidget(MaterialApp(
      home: MainScreen(storage: _MenuTestStorage(song)),
    ));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Right-click song').first),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Переименовать'), findsOneWidget);
    expect(find.text('Удалить'), findsOneWidget);
  });

  testWidgets('secondary click opens custom slide menu', (tester) async {
    final song = Song(title: 'Song', blocks: [
      Block(title: 'Right-click slide', content: 'Lyrics'),
    ]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body:
        SongEditor(song: song, onSongChanged: (_) async {}))));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Right-click slide')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Форматировать слайд'), findsOneWidget);
    expect(find.text('Переименовать'), findsOneWidget);
  });

  test('arrangement repeats references, not lyrics, and survives JSON', () {
    final verse = Block(title: 'Verse 1', content: 'Verse lyrics');
    final chorus = Block(title: 'Chorus', content: 'Chorus lyrics');
    final song = Song(title: 'Song', blocks: [verse, chorus],
        arrangement: [verse.id, verse.id, chorus.id, verse.id]);
    final restored = Song.fromJson(song.toJson());
    expect(restored.blocks.length, 2);
    expect(restored.arrangedBlocks.map((b) => b.id),
        [verse.id, verse.id, chorus.id, verse.id]);
    final edited = verse.copy()..content = 'Updated';
    final updated = restored.copyWith(blocks: [edited, chorus]);
    expect(updated.arrangedBlocks.map((b) => b.content),
        ['Updated', 'Updated', 'Chorus lyrics', 'Updated']);
    expect(updated.copyWith(blocks: [chorus]).arrangement, [chorus.id]);
  });

  test('legacy slide IDs are stable and default arrangement follows slide order', () {
    final json = {'id': 'old', 'title': 'Old', 'slides': ['V', 'C']};
    final first = Song.fromJson(json);
    final second = Song.fromJson(json);
    expect(first.arrangement, second.arrangement);
    expect(first.copyWith(blocks: first.blocks.reversed.toList()).arrangedBlocks
        .map((b) => b.content), ['C', 'V']);
  });

}

class _MenuTestStorage extends SongStorage {
  final Song song;
  _MenuTestStorage(this.song);
  @override
  Future<List<Song>> loadSongs() async => [song];

}
