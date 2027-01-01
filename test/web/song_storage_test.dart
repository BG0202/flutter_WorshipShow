@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:worship_show_project/models/block.dart';
import 'package:worship_show_project/models/song.dart';
import 'package:worship_show_project/storage/song_storage.dart';

void main() {
  test('browser repository persists edits and isolates duplicate titles', () async {
    final namespace = Song.newId();
    final storage = SongStorage(folderPath: namespace);
    final first = Song(title: 'Same', blocks: [
      Block(title: 'Verse', content: 'Lyrics', chords: 'C G'),
    ]);
    final second = Song(title: 'Same');
    addTearDown(() async {
      await storage.deleteSong(first.id);
      await storage.deleteSong(second.id);
    });
    await storage.saveSong(first);
    await storage.saveSong(second);
    final reopened = SongStorage(folderPath: namespace);
    expect((await reopened.loadSongs()).length, 2);
    await reopened.saveSong(first.copyWith(title: 'Updated'));
    final saved = (await storage.loadSongs()).singleWhere((s) => s.id == first.id);
    expect(saved.title, 'Updated');
    expect(saved.blocks.single.chords, 'C G');
    await reopened.deleteSong(first.id);
    expect((await storage.loadSongs()).single.id, second.id);
  });
}
