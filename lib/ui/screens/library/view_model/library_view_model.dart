import 'package:flutter/material.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../states/player_state.dart';
import '../../../../model/songs/song.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final PlayerState playerState;
  AsyncValue<List<Song>> _songState = AsyncLoading();

  LibraryViewModel({required this.songRepository, required this.playerState}) {
    playerState.addListener(notifyListeners);

    // init
    _init();
  }

  AsyncValue<List<Song>> get songState => _songState;

  List<Song> get songs => _songState.value ?? [];

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() async {
    _songState = AsyncLoading();
    notifyListeners();
    // 1 - Fetch songs
    try {
      final songs = await songRepository.fetchSongs();
      _songState = AsyncValue.data(songs);
    } catch (e,stackTrace) {
      _songState = AsyncValue.error(e, stackTrace);
    }
    
    // 2 - notify listeners
    notifyListeners();
  }

  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);
  void stop(Song song) => playerState.stop();
}
