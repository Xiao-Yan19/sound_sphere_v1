
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../data/music_repository.dart';
import '../data/models/music_track.dart';
import '../data/models/music_artist.dart';

// ------------------------------------------
// MUSIC REPOSITORY
// ------------------------------------------

final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MusicRepository(apiClient.dio);
});

// ------------------------------------------
// TRENDING TRACKS
// ------------------------------------------

final trendingTracksProvider = FutureProvider<List<MusicTrack>>((ref) async {
  final repository = ref.watch(musicRepositoryProvider);
  return repository.getTrendingTracks();
});

// ------------------------------------------
// POPULAR TRACKS
// ------------------------------------------

final popularTracksProvider = FutureProvider<List<MusicTrack>>((ref) async {
  final repository = ref.watch(musicRepositoryProvider);
  return repository.getPopularTracks();
});

// ------------------------------------------
// POPULAR ARTISTS
// ------------------------------------------

final popularArtistsProvider = FutureProvider<List<MusicArtist>>((ref) async {
  final repository = ref.watch(musicRepositoryProvider);
  return repository.getPopularArtists();
});

// ------------------------------------------
// MUSIC SEARCH
// ------------------------------------------

final musicSearchProvider =
    FutureProvider.family<List<MusicTrack>, String>((ref, query) async {
  final repository = ref.watch(musicRepositoryProvider);
  return repository.searchTracks(query);
});

// ------------------------------------------
// MOOD TRACKS
// ------------------------------------------

final moodTracksProvider =
    FutureProvider.family<List<MusicTrack>, String>((ref, mood) async {
  final repository = ref.watch(musicRepositoryProvider);

  const moodSlugs = <String, String>{
    'Relax': 'relax',
    'Romance': 'romance',
    'Workout': 'workout',
    'Feel Good': 'feel-good',
    'Sleep': 'sleep',
  };

  final slug = moodSlugs[mood] ?? mood.toLowerCase();

  return repository.getTracksByMood(slug);
});
