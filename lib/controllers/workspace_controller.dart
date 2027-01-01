import 'package:flutter/foundation.dart';
import '../models/block.dart';
import '../models/song.dart';

enum WorkspaceScreen { main, editor }
enum WorkspaceModule { songs, bible }
enum PresentationOutput { mainHall, secondScreen, musicians }

/// Local session state for the two workspaces. Selection never changes the
/// live output; publishing is an explicit operator action. No network claims.
class WorkspaceController extends ChangeNotifier {
  WorkspaceScreen _screen = WorkspaceScreen.main;
  WorkspaceModule _module = WorkspaceModule.songs;
  PresentationOutput _editingOutput = PresentationOutput.mainHall;
  Song? _selectedSong;
  String? _selectedSlideId;
  Song? _liveSong;
  int? _liveIndex;
  final Set<PresentationOutput> _enabledOutputs = {};

  WorkspaceScreen get screen => _screen;
  WorkspaceModule get module => _module;
  PresentationOutput get editingOutput => _editingOutput;
  Song? get selectedSong => _selectedSong;
  String? get selectedSlideId => _selectedSlideId;
  int? get liveIndex => _liveIndex;
  Block? get liveBlock => _liveIndex == null ? null : _liveSong!.arrangedBlocks[_liveIndex!].copy();
  Block? get nextBlock {
    final index = _liveIndex;
    final song = _liveSong;
    if (index == null || song == null || index + 1 >= song.arrangement.length) return null;
    return song.arrangedBlocks[index + 1].copy();
  }

  bool outputEnabled(PresentationOutput output) => _enabledOutputs.contains(output);

  void setOutputEnabled(PresentationOutput output, bool enabled) {
    if (enabled ? _enabledOutputs.add(output) : _enabledOutputs.remove(output)) notifyListeners();
  }

  void selectModule(WorkspaceModule module) {
    if (_module == module) return;
    _module = module;
    notifyListeners();
  }

  void openScreen(WorkspaceScreen screen) {
    if (_screen == screen) return;
    _screen = screen;
    notifyListeners();
  }

  void selectEditingOutput(PresentationOutput output) {
    if (_editingOutput == output) return;
    _editingOutput = output;
    notifyListeners();
  }

  void selectSong(Song song) {
    final same = _selectedSong?.id == song.id;
    _selectedSong = song;
    if (!same || !song.blocks.any((b) => b.id == _selectedSlideId)) {
      _selectedSlideId = song.blocks.isEmpty ? null : song.blocks.first.id;
    }
    notifyListeners();
  }

  void selectSlide(String id) {
    if (_selectedSong?.blocks.any((b) => b.id == id) != true) {
      throw ArgumentError.value(id, 'id', 'Unknown selected slide');
    }
    _selectedSlideId = id;
    notifyListeners();
  }

  /// Snapshot the song so subsequent editor changes do not unexpectedly alter
  /// the projected slide. Index identifies an occurrence, not just a slide ID.
  void publish(Song song, int occurrence) {
    RangeError.checkValidIndex(occurrence, song.arrangement);
    _liveSong = song.copyWith();
    _liveIndex = occurrence;
    notifyListeners();
  }

  bool advance(int delta) {
    final current = _liveIndex;
    final song = _liveSong;
    if (current == null || song == null) return false;
    final next = current + delta;
    if (next < 0 || next >= song.arrangement.length) return false;
    _liveIndex = next;
    notifyListeners();
    return true;
  }

  void stop() {
    _liveSong = null;
    _liveIndex = null;
    notifyListeners();
  }
}
