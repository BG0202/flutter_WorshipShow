import 'package:flutter_test/flutter_test.dart';
import 'package:worship_show_project/models/block.dart';
import 'package:worship_show_project/models/song.dart';
import 'package:worship_show_project/models/song_section.dart';
import 'package:worship_show_project/controllers/workspace_controller.dart';

void main() {
  test('complete repeated sections retain canonical slide content', () {
    final a = Block(title: '1', content: 'A');
    final b = Block(title: '2', content: 'B');
    final c = Block(title: '3', content: 'C');
    final song = Song(title: 'Song', blocks: [a,b,c]).withSectionArrangement([
      SongSection(id: 'verse', title: 'Куплет 1', slideIds: [a.id,b.id]),
      SongSection(id: 'chorus', title: 'Припев', slideIds: [c.id]),
    ], ['verse','verse','chorus']);
    final restored = Song.fromJson(song.toJson());
    expect(restored.arrangedBlocks.map((b) => b.content), ['A','B','A','B','C']);
    expect(restored.blocks.length, 3);
    final edited = a.copy()..content = 'Edited';
    final updated = restored.copyWith(blocks: [edited,b,c]);
    expect(updated.arrangedBlocks.map((b) => b.content), ['Edited','B','Edited','B','C']);
    expect(updated.copyWith(blocks: [c]).arrangedBlocks.map((b) => b.content), ['C']);
  });

  test('reject invalid section membership', () {
    final a = Block(title: '1', content: 'A');
    final b = Block(title: '2', content: 'B');
    final song = Song(title: 'Song', blocks: [a,b]);
    expect(() => song.withSectionArrangement([
      SongSection(id: 'verse', title: 'Verse', slideIds: [a.id]),
    ], ['verse']), throwsFormatException);
  });

  test('selection and screen switches do not alter live output', () {
    final a = Block(title: '1', content: 'A');
    final b = Block(title: '2', content: 'B');
    final song = Song(title: 'Song', blocks: [a,b], arrangement: [a.id,b.id,a.id]);
    final controller = WorkspaceController();
    addTearDown(controller.dispose);
    controller.selectSong(song);
    controller.publish(song, 0);
    controller.selectSlide(b.id);
    controller.openScreen(WorkspaceScreen.editor);
    controller.selectEditingOutput(PresentationOutput.musicians);
    controller.setOutputEnabled(PresentationOutput.mainHall, true);
    expect(controller.selectedSlideId, b.id);
    expect(controller.liveBlock!.content, 'A');
    expect(controller.nextBlock!.content, 'B');
    expect(controller.outputEnabled(PresentationOutput.mainHall), isTrue);
    expect(controller.outputEnabled(PresentationOutput.musicians), isFalse);
    controller.selectSong(song.copyWith(blocks: [a.copy()..content = 'Changed', b]));
    expect(controller.liveBlock!.content, 'A');
    expect(controller.advance(1), isTrue);
    expect(controller.liveBlock!.content, 'B');
    expect(controller.advance(1), isTrue);
    expect(controller.liveBlock!.content, 'A');
    expect(controller.advance(1), isFalse);
    controller.stop();
    expect(controller.liveBlock, isNull);
  });
}
