import 'package:flutter/foundation.dart';

import '../models/movie.dart';

class WatchlistService extends ChangeNotifier {
  final Set<String> _favoriteIds = {};
  final Set<String> _watchedIds = {};
  final Map<String, String> _notes = {};

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  Set<String> get watchedIds => Set.unmodifiable(_watchedIds);

  bool isFavorite(String movieId) => _favoriteIds.contains(movieId);
  bool isWatched(String movieId) => _watchedIds.contains(movieId);
  String noteFor(String movieId) => _notes[movieId] ?? '';

  /// Toggles favorite status and returns true if the movie was added.
  bool toggleFavorite(Movie movie) {
    final added = _favoriteIds.add(movie.id);
    if (!added) {
      _favoriteIds.remove(movie.id);
    }
    notifyListeners();
    return added;
  }

  /// Toggles watched status and returns true if marked as watched.
  bool toggleWatched(Movie movie) {
    final watched = _watchedIds.add(movie.id);
    if (!watched) {
      _watchedIds.remove(movie.id);
    }
    notifyListeners();
    return watched;
  }

  void setNote(String movieId, String note) {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _notes.remove(movieId);
    } else {
      _notes[movieId] = trimmed;
    }
    notifyListeners();
  }
}
